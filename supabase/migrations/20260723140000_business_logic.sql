-- =============================================================================
-- Cleanzy — Phase 4 business logic (SQL RPC core)
-- Migration: business_logic
-- =============================================================================
-- Server-authoritative business operations, called by the TypeScript Edge
-- Functions in supabase/functions/*. All money is computed here — client totals
-- are never trusted or accepted as input.
--
-- Design:
--   * Each public RPC is SECURITY DEFINER (bypasses RLS) and performs its own
--     authorization using auth.uid() + the JWT role helpers (public.app_role,
--     is_admin, is_staff, is_super_admin, is_service_role from the security
--     migration). Edge Functions forward the caller's JWT, so auth.uid() and
--     the role claim reflect the real user inside these functions.
--   * Multi-table writes happen inside a single function call = one transaction,
--     so they are atomic. Expected validation failures return early (before any
--     write) as a typed result; unexpected errors abort and roll back.
--   * Return convention (jsonb):
--       success -> {"ok": true,  "data": <payload>}
--       failure -> {"ok": false, "error": {"code": <code>, "message": <text>}}
--     error codes: unauthenticated | forbidden | not_found | validation | conflict
-- =============================================================================


-- =============================================================================
-- 0. Order-number sequence + shared helpers
-- =============================================================================

-- Human-readable order numbers continue after the seed data (…-1007).
create sequence if not exists public.order_number_seq start with 1008;

-- Typed error envelope.
create or replace function public._err(p_code text, p_message text)
returns jsonb language sql immutable as $$
  select jsonb_build_object('ok', false, 'error', jsonb_build_object('code', p_code, 'message', p_message));
$$;

-- Server-side subtotal for a cart (bag + special items), priced from the live
-- catalog. Unknown/inactive entries contribute nothing here; create_order does
-- the strict validation. Used by validate_promo so promos are checked against a
-- server-computed subtotal, never a client-supplied one.
create or replace function public._cart_subtotal(p_bag_slug text, p_special_items jsonb)
returns numeric
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_sub   numeric := 0;
  v_el    jsonb;
  v_price numeric;
  v_qty   integer;
begin
  if p_bag_slug is not null then
    select price into v_price from bag_options where slug = p_bag_slug and is_active;
    if found then v_sub := v_sub + v_price; end if;
  end if;

  for v_el in select * from jsonb_array_elements(coalesce(p_special_items, '[]'::jsonb)) loop
    v_qty := coalesce((v_el->>'quantity')::int, 0);
    if v_qty <= 0 then continue; end if;
    select price into v_price from special_items where slug = (v_el->>'slug') and is_active;
    if found then v_sub := v_sub + (v_price * v_qty); end if;
  end loop;

  return v_sub;
end;
$$;

-- Core promo evaluation against a known subtotal + user. Read-only.
create or replace function public._validate_promo_amount(p_code text, p_subtotal numeric, p_user uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  p          public.promo_codes%rowtype;
  v_discount numeric := 0;
  v_uses     integer;
  v_user_uses integer;
begin
  if p_code is null or length(trim(p_code)) = 0 then
    return jsonb_build_object('ok', true, 'valid', false, 'discount_amount', 0, 'message', 'No promo code provided');
  end if;

  select * into p from public.promo_codes where lower(code) = lower(trim(p_code));
  if not found or not p.is_active then
    return jsonb_build_object('ok', true, 'valid', false, 'discount_amount', 0, 'message', 'This promo code is invalid or has expired.');
  end if;
  if p.valid_from is not null and now() < p.valid_from then
    return jsonb_build_object('ok', true, 'valid', false, 'discount_amount', 0, 'message', 'This promo code is not active yet.');
  end if;
  if p.valid_to is not null and now() > p.valid_to then
    return jsonb_build_object('ok', true, 'valid', false, 'discount_amount', 0, 'message', 'This promo code has expired.');
  end if;
  if p.min_order_value is not null and p_subtotal < p.min_order_value then
    return jsonb_build_object('ok', true, 'valid', false, 'discount_amount', 0,
      'message', 'A minimum order of ' || p.min_order_value || ' is required for this code.');
  end if;

  if p.usage_limit is not null then
    select count(*) into v_uses from public.orders where promo_code_id = p.id;
    if v_uses >= p.usage_limit then
      return jsonb_build_object('ok', true, 'valid', false, 'discount_amount', 0, 'message', 'This promo code has reached its usage limit.');
    end if;
  end if;
  if p.per_user_limit is not null and p_user is not null then
    select count(*) into v_user_uses from public.orders where promo_code_id = p.id and user_id = p_user;
    if v_user_uses >= p.per_user_limit then
      return jsonb_build_object('ok', true, 'valid', false, 'discount_amount', 0, 'message', 'You have already used this promo code.');
    end if;
  end if;

  if p.discount_type = 'flat' then
    v_discount := p.discount_value;
  else
    v_discount := round(p_subtotal * (p.discount_value / 100.0), 2);
  end if;
  if v_discount > p_subtotal then v_discount := p_subtotal; end if;  -- never exceed subtotal

  return jsonb_build_object(
    'ok', true, 'valid', true,
    'promo_id', p.id,
    'discount_type', p.discount_type,
    'discount_value', p.discount_value,
    'discount_amount', v_discount,
    'message', 'Promo code applied.'
  );
end;
$$;


-- =============================================================================
-- 1. validate_promo  (public RPC — computes subtotal server-side)
-- =============================================================================
create or replace function public.validate_promo(
  p_code          text,
  p_bag_slug      text  default null,
  p_special_items jsonb default '[]'::jsonb
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_user uuid := auth.uid();
  v_sub  numeric;
begin
  if v_user is null then
    return public._err('unauthenticated', 'Sign in required.');
  end if;
  v_sub := public._cart_subtotal(p_bag_slug, p_special_items);
  return public._validate_promo_amount(p_code, v_sub, v_user) || jsonb_build_object('subtotal', v_sub);
end;
$$;


-- =============================================================================
-- 2. create_order
--    Validates customer + addresses, prices the cart from the catalog, applies
--    shipping/tax from app_settings, validates the promo, generates an order
--    number, and atomically writes order + items + first status event +
--    notification + activity log. Client totals are ignored entirely.
-- =============================================================================
create or replace function public.create_order(
  p_pickup_address_id   uuid,
  p_delivery_address_id uuid,
  p_service_slug        text,
  p_bag_slug            text,
  p_special_items       jsonb,
  p_pickup_date         date,
  p_pickup_period       text,
  p_delivery_date       date,
  p_delivery_period     text,
  p_promo_code          text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user       uuid := auth.uid();
  v_profile    public.profiles%rowtype;
  v_service    public.services%rowtype;
  v_bag        public.bag_options%rowtype;
  v_si         public.special_items%rowtype;
  v_subtotal   numeric := 0;
  v_shipping   numeric;
  v_tax_rate   numeric;
  v_currency   text;
  v_tax        numeric;
  v_total      numeric;
  v_discount   numeric := 0;
  v_promo_id   uuid := null;
  v_promo      jsonb;
  v_lines      jsonb := '[]'::jsonb;
  v_el         jsonb;
  v_qty        integer;
  v_order_id   uuid;
  v_order_no   text;
  v_now        timestamptz := now();
begin
  -- ---- auth & customer ----
  if v_user is null then
    return public._err('unauthenticated', 'Sign in required.');
  end if;
  select * into v_profile from public.profiles where id = v_user;
  if not found or not v_profile.is_active then
    return public._err('forbidden', 'Your account is not active.');
  end if;

  -- ---- addresses (must belong to the customer, not deleted) ----
  perform 1 from public.addresses where id = p_pickup_address_id and user_id = v_user and deleted_at is null;
  if not found then return public._err('validation', 'Invalid pickup address.'); end if;
  perform 1 from public.addresses where id = p_delivery_address_id and user_id = v_user and deleted_at is null;
  if not found then return public._err('validation', 'Invalid delivery address.'); end if;

  -- ---- schedule ----
  if p_pickup_period not in ('morning','afternoon') or p_delivery_period not in ('morning','afternoon') then
    return public._err('validation', 'Invalid schedule period.');
  end if;
  if p_pickup_date < current_date then
    return public._err('validation', 'Pickup date cannot be in the past.');
  end if;
  if p_delivery_date <= p_pickup_date then
    return public._err('validation', 'Delivery must be at least one day after pickup.');
  end if;

  -- ---- catalog: service + bag ----
  select * into v_service from public.services where slug = p_service_slug and is_active;
  if not found then return public._err('validation', 'Selected service is unavailable.'); end if;
  select * into v_bag from public.bag_options where slug = p_bag_slug and is_active;
  if not found then return public._err('validation', 'Selected bag is unavailable.'); end if;

  v_subtotal := v_bag.price;
  v_lines := v_lines
    || jsonb_build_array(jsonb_build_object('kind','service','slug',v_service.slug,'label',v_service.title,'unit_price',0,'quantity',1,'line_total',0))
    || jsonb_build_array(jsonb_build_object('kind','bag','slug',v_bag.slug,'label',v_bag.title || ' — ' || v_service.title,'unit_price',v_bag.price,'quantity',1,'line_total',v_bag.price));

  -- ---- special items ----
  for v_el in select * from jsonb_array_elements(coalesce(p_special_items, '[]'::jsonb)) loop
    v_qty := coalesce((v_el->>'quantity')::int, 0);
    if v_qty <= 0 then continue; end if;
    select * into v_si from public.special_items where slug = (v_el->>'slug') and is_active;
    if not found then
      return public._err('validation', 'Unknown special item: ' || coalesce(v_el->>'slug', '?'));
    end if;
    v_subtotal := v_subtotal + (v_si.price * v_qty);
    v_lines := v_lines || jsonb_build_array(jsonb_build_object(
      'kind','special_item','slug',v_si.slug,'label',v_si.name,'unit_price',v_si.price,'quantity',v_qty,'line_total',v_si.price * v_qty));
  end loop;

  -- ---- pricing config (server-owned) ----
  select (value #>> '{}')::numeric into v_shipping from public.app_settings where key = 'shipping_fee';
  select (value #>> '{}')::numeric into v_tax_rate from public.app_settings where key = 'tax_rate';
  select (value #>> '{}')          into v_currency from public.app_settings where key = 'currency';
  v_shipping := coalesce(v_shipping, 0);
  v_tax_rate := coalesce(v_tax_rate, 0);
  v_currency := coalesce(v_currency, 'EGP');

  -- ---- promo (optional) ----
  if p_promo_code is not null and length(trim(p_promo_code)) > 0 then
    v_promo := public._validate_promo_amount(p_promo_code, v_subtotal, v_user);
    if (v_promo->>'valid')::boolean is not true then
      return public._err('validation', coalesce(v_promo->>'message', 'Invalid promo code.'));
    end if;
    v_discount := (v_promo->>'discount_amount')::numeric;
    v_promo_id := (v_promo->>'promo_id')::uuid;
  end if;

  -- ---- totals (authoritative) ----
  v_tax   := round((v_subtotal + v_shipping) * v_tax_rate, 2);
  v_total := v_subtotal + v_shipping + v_tax - v_discount;

  -- ---- persist (atomic) ----
  v_order_no := 'CLZ-' || nextval('public.order_number_seq');

  insert into public.orders(
    order_number, user_id, status, pickup_address_id, delivery_address_id,
    pickup_date, pickup_period, delivery_date, delivery_period,
    subtotal, shipping_fee, tax_amount, promo_code_id, discount_amount, total, currency,
    carrier_label, created_at
  ) values (
    v_order_no, v_user, 'pending', p_pickup_address_id, p_delivery_address_id,
    p_pickup_date, p_pickup_period::slot_period, p_delivery_date, p_delivery_period::slot_period,
    v_subtotal, v_shipping, v_tax, v_promo_id, v_discount, v_total, v_currency,
    'Cleanzy Express', v_now
  ) returning id into v_order_id;

  for v_el in select * from jsonb_array_elements(v_lines) loop
    insert into public.order_items(order_id, kind, catalog_slug, label, unit_price, quantity, line_total)
    values (
      v_order_id, (v_el->>'kind')::order_item_kind, v_el->>'slug', v_el->>'label',
      (v_el->>'unit_price')::numeric, (v_el->>'quantity')::int, (v_el->>'line_total')::numeric
    );
  end loop;

  insert into public.order_status_events(order_id, status, note, created_by, created_at)
  values (v_order_id, 'pending', 'Order placed', v_user, v_now);

  insert into public.notifications(user_id, type_key, title, description, target_type, target_id, created_at)
  values (v_user, 'delivery', 'Order placed', 'Your order ' || v_order_no || ' has been placed.', 'order', v_order_id, v_now);

  insert into public.activity_logs(actor_id, actor_role, action, entity_type, entity_id, metadata, created_at)
  values (v_user, v_profile.role, 'order.created', 'order', v_order_id,
          jsonb_build_object('order_number', v_order_no, 'total', v_total), v_now);

  return jsonb_build_object('ok', true, 'data', jsonb_build_object(
    'order', (select to_jsonb(o) from public.orders o where o.id = v_order_id),
    'items', (select jsonb_agg(to_jsonb(i) order by i.created_at) from public.order_items i where i.order_id = v_order_id)
  ));
end;
$$;


-- =============================================================================
-- 3. assign_employee  (admin only)
-- =============================================================================
create or replace function public.assign_employee(p_order_id uuid, p_employee_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_actor uuid := auth.uid();
  v_emp   public.profiles%rowtype;
begin
  if v_actor is null then return public._err('unauthenticated', 'Sign in required.'); end if;
  if not (public.is_admin() or public.is_service_role()) then
    return public._err('forbidden', 'Only admins can assign orders.');
  end if;

  perform 1 from public.orders where id = p_order_id;
  if not found then return public._err('not_found', 'Order not found.'); end if;

  select * into v_emp from public.profiles where id = p_employee_id;
  if not found or v_emp.role not in ('employee','admin','super_admin') then
    return public._err('validation', 'Assignee must be an employee.');
  end if;

  update public.orders set assigned_employee_id = p_employee_id where id = p_order_id;

  insert into public.activity_logs(actor_id, actor_role, action, entity_type, entity_id, metadata)
  values (v_actor, public.app_role(), 'order.assigned', 'order', p_order_id, jsonb_build_object('employee_id', p_employee_id));

  return jsonb_build_object('ok', true, 'data', (select to_jsonb(o) from public.orders o where o.id = p_order_id));
end;
$$;


-- =============================================================================
-- 4. update_order_status  (admin or the assigned employee)
--    Writes status + status event + customer notification + activity log.
-- =============================================================================
create or replace function public.update_order_status(p_order_id uuid, p_status text, p_note text default null)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_actor     uuid := auth.uid();
  v_ord       public.orders%rowtype;
  v_new       order_status;
  v_completed timestamptz;
  v_msg       text;
  v_type      text;
begin
  if v_actor is null then return public._err('unauthenticated', 'Sign in required.'); end if;

  select * into v_ord from public.orders where id = p_order_id;
  if not found then return public._err('not_found', 'Order not found.'); end if;

  if not (public.is_admin()
          or public.is_service_role()
          or (public.is_staff() and v_ord.assigned_employee_id = v_actor)) then
    return public._err('forbidden', 'You are not permitted to update this order.');
  end if;

  if p_status not in ('pending','confirmed','pickup_scheduled','picked_up','in_progress','out_for_delivery','delivered','cancelled') then
    return public._err('validation', 'Unknown order status.');
  end if;
  v_new := p_status::order_status;

  if v_ord.status in ('delivered','cancelled') then
    return public._err('conflict', 'This order is already finalized.');
  end if;
  if v_new = v_ord.status then
    return public._err('validation', 'Order is already in this status.');
  end if;

  v_completed := case when v_new = 'delivered' then now() else v_ord.completed_at end;

  update public.orders set status = v_new, completed_at = v_completed where id = p_order_id;

  insert into public.order_status_events(order_id, status, note, created_by)
  values (p_order_id, v_new, coalesce(p_note, initcap(replace(v_new::text, '_', ' '))), v_actor);

  v_msg := case v_new
    when 'confirmed'        then 'Your order ' || v_ord.order_number || ' has been confirmed.'
    when 'pickup_scheduled' then 'Pickup scheduled for order ' || v_ord.order_number || '.'
    when 'picked_up'        then 'We have picked up your laundry.'
    when 'in_progress'      then 'Your laundry is now being cleaned.'
    when 'out_for_delivery' then 'Your laundry is on the way.'
    when 'delivered'        then 'Your order ' || v_ord.order_number || ' has been delivered. Rate your experience!'
    when 'cancelled'        then 'Your order ' || v_ord.order_number || ' has been cancelled.'
    else 'Your order status has been updated.'
  end;
  v_type := case when v_new = 'delivered' then 'delivered' when v_new = 'cancelled' then 'offer' else 'delivery' end;

  insert into public.notifications(user_id, type_key, title, description, target_type, target_id)
  values (v_ord.user_id, v_type, 'Order ' || v_ord.order_number || ' update', v_msg, 'order', p_order_id);

  insert into public.activity_logs(actor_id, actor_role, action, entity_type, entity_id, metadata)
  values (v_actor, public.app_role(), 'order.status_changed', 'order', p_order_id,
          jsonb_build_object('from', v_ord.status, 'to', v_new));

  return jsonb_build_object('ok', true, 'data', (select to_jsonb(o) from public.orders o where o.id = p_order_id));
end;
$$;


-- =============================================================================
-- 5. complete_order  (delegates to update_order_status -> 'delivered')
-- =============================================================================
create or replace function public.complete_order(p_order_id uuid, p_note text default null)
returns jsonb
language sql
security definer
set search_path = public, pg_temp
as $$
  select public.update_order_status(p_order_id, 'delivered', coalesce(p_note, 'Order delivered'));
$$;


-- =============================================================================
-- 6. submit_order_rating  (order's customer; delivered orders only)
-- =============================================================================
create or replace function public.submit_order_rating(p_order_id uuid, p_stars integer, p_comment text default null)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user uuid := auth.uid();
  v_ord  public.orders%rowtype;
begin
  if v_user is null then return public._err('unauthenticated', 'Sign in required.'); end if;
  if p_stars is null or p_stars < 1 or p_stars > 5 then
    return public._err('validation', 'Rating must be between 1 and 5.');
  end if;

  select * into v_ord from public.orders where id = p_order_id;
  if not found then return public._err('not_found', 'Order not found.'); end if;
  if v_ord.user_id <> v_user then return public._err('forbidden', 'You can only rate your own orders.'); end if;
  if v_ord.status <> 'delivered' then return public._err('conflict', 'Only delivered orders can be rated.'); end if;

  insert into public.order_ratings(order_id, user_id, stars, comment)
  values (p_order_id, v_user, p_stars, p_comment)
  on conflict (order_id) do update set stars = excluded.stars, comment = excluded.comment;

  return jsonb_build_object('ok', true, 'data', (select to_jsonb(r) from public.order_ratings r where r.order_id = p_order_id));
end;
$$;


-- =============================================================================
-- 7. send_notification  (admin / service_role). Single user, or broadcast to
--    all active customers when p_user_id is null.
-- =============================================================================
create or replace function public.send_notification(
  p_user_id     uuid,
  p_type_key    text,
  p_title       text,
  p_description text,
  p_target_type text default 'none',
  p_target_id   uuid default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_actor uuid := auth.uid();
  v_count integer := 0;
begin
  if not (public.is_admin() or public.is_service_role()) then
    return public._err('forbidden', 'Only admins can send notifications.');
  end if;
  if p_target_type not in ('order','promo','banner','none') then
    return public._err('validation', 'Invalid target_type.');
  end if;
  if coalesce(p_title, '') = '' or coalesce(p_description, '') = '' then
    return public._err('validation', 'Title and description are required.');
  end if;

  if p_user_id is not null then
    insert into public.notifications(user_id, type_key, title, description, target_type, target_id)
    values (p_user_id, coalesce(p_type_key, 'offer'), p_title, p_description, p_target_type::notification_target_type, p_target_id);
    v_count := 1;
  else
    insert into public.notifications(user_id, type_key, title, description, target_type, target_id)
    select id, coalesce(p_type_key, 'offer'), p_title, p_description, p_target_type::notification_target_type, p_target_id
    from public.profiles where role = 'customer' and is_active;
    get diagnostics v_count = row_count;
  end if;

  insert into public.activity_logs(actor_id, actor_role, action, entity_type, entity_id, metadata)
  values (v_actor, public.app_role(), 'notification.sent',
          case when p_user_id is null then 'broadcast' else 'user' end, p_user_id,
          jsonb_build_object('recipients', v_count, 'title', p_title));

  return jsonb_build_object('ok', true, 'data', jsonb_build_object('recipients', v_count));
end;
$$;


-- =============================================================================
-- 8. update_app_settings  (admin; sensitive keys require super_admin)
-- =============================================================================
create or replace function public.update_app_settings(p_key text, p_value jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_actor     uuid := auth.uid();
  v_sensitive boolean;
begin
  if v_actor is null then return public._err('unauthenticated', 'Sign in required.'); end if;
  if coalesce(p_key, '') = '' then return public._err('validation', 'Setting key is required.'); end if;

  v_sensitive := p_key in ('tax_rate', 'currency');
  if v_sensitive then
    if not public.is_super_admin() then
      return public._err('forbidden', 'Only super_admin can change this setting.');
    end if;
  else
    if not public.is_admin() then
      return public._err('forbidden', 'Only admins can change settings.');
    end if;
  end if;

  insert into public.app_settings(key, value, updated_by, updated_at)
  values (p_key, p_value, v_actor, now())
  on conflict (key) do update set value = excluded.value, updated_by = v_actor, updated_at = now();

  insert into public.activity_logs(actor_id, actor_role, action, entity_type, entity_id, metadata)
  values (v_actor, public.app_role(), 'app_settings.updated', 'app_settings', null,
          jsonb_build_object('key', p_key, 'value', p_value));

  return jsonb_build_object('ok', true, 'data', (select to_jsonb(s) from public.app_settings s where s.key = p_key));
end;
$$;


-- =============================================================================
-- 9. GRANTS  (internal helpers stay private; public RPCs callable by users)
-- =============================================================================
revoke execute on function public._err(text, text)                              from public;
revoke execute on function public._cart_subtotal(text, jsonb)                   from public;
revoke execute on function public._validate_promo_amount(text, numeric, uuid)   from public;

revoke execute on function public.validate_promo(text, text, jsonb)                                              from public;
revoke execute on function public.create_order(uuid, uuid, text, text, jsonb, date, text, date, text, text)      from public;
revoke execute on function public.assign_employee(uuid, uuid)                                                    from public;
revoke execute on function public.update_order_status(uuid, text, text)                                          from public;
revoke execute on function public.complete_order(uuid, text)                                                     from public;
revoke execute on function public.submit_order_rating(uuid, integer, text)                                       from public;
revoke execute on function public.send_notification(uuid, text, text, text, text, uuid)                          from public;
revoke execute on function public.update_app_settings(text, jsonb)                                               from public;

grant execute on function public.validate_promo(text, text, jsonb)                                              to authenticated, service_role;
grant execute on function public.create_order(uuid, uuid, text, text, jsonb, date, text, date, text, text)      to authenticated, service_role;
grant execute on function public.assign_employee(uuid, uuid)                                                    to authenticated, service_role;
grant execute on function public.update_order_status(uuid, text, text)                                          to authenticated, service_role;
grant execute on function public.complete_order(uuid, text)                                                     to authenticated, service_role;
grant execute on function public.submit_order_rating(uuid, integer, text)                                       to authenticated, service_role;
grant execute on function public.send_notification(uuid, text, text, text, text, uuid)                          to authenticated, service_role;
grant execute on function public.update_app_settings(text, jsonb)                                               to authenticated, service_role;

-- =============================================================================
-- End of business_logic
-- =============================================================================
