-- =============================================================================
-- Cleanzy — Phase 2 authentication & security layer
-- Migration: auth_security
-- =============================================================================
-- Scope of THIS migration (per approved plan):
--   * Helper SQL functions: app_role(), is_admin(), is_staff(), is_super_admin()
--   * handle_new_user() trigger -> creates a profile per new auth.users row
--   * JWT role integration via Supabase Auth app_metadata (role synced to
--     auth.users.raw_app_meta_data, so it flows into the JWT app_metadata claim)
--   * Role-change guard (only super_admin may promote/demote admin roles)
--   * Employee order-update guard (employees may only change status fields)
--   * updated_at maintenance trigger on every timestamped table
--   * RLS enabled + policies for every table
--   * Storage object policies for buckets: avatars, banners, service-icons
--
-- Intentionally NOT in this migration:
--   * Edge Functions / RPCs (promo validation & order creation stay server-side
--     via service_role, which bypasses RLS — never exposed through RLS here)
--   * Seed data
--   * Storage BUCKET creation (policies reference bucket ids; the buckets are
--     provisioned separately. Policies are inert until the buckets exist.)
--   * Flutter code
--
-- Security model:
--   * Role lives in profiles.role AND is mirrored into the JWT app_metadata.role
--     claim. Helper functions read the JWT only (no table access) so RLS never
--     recurses on profiles.
--   * customer  -> own data only
--   * employee  -> own data + orders ASSIGNED to them (status updates only)
--   * admin      -> full access
--   * super_admin -> full access + sole authority over admin/super_admin roles
--   * service_role (Edge Functions) bypasses RLS for trusted server-side work.
-- =============================================================================


-- =============================================================================
-- 1. ROLE HELPER FUNCTIONS  (JWT-only: no table reads => no RLS recursion)
-- =============================================================================

-- The current user's application role, read from the JWT app_metadata claim.
-- Returns null for anon or when no role claim is present (treated as no
-- privilege by the predicates below).
create or replace function public.app_role()
returns user_role
language sql
stable
as $$
  select nullif(auth.jwt() -> 'app_metadata' ->> 'role', '')::user_role;
$$;

-- True when the JWT indicates the service_role key (trusted server context).
create or replace function public.is_service_role()
returns boolean
language sql
stable
as $$
  select coalesce(auth.jwt() ->> 'role', '') = 'service_role';
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
as $$
  select public.app_role() in ('admin', 'super_admin');
$$;

create or replace function public.is_staff()
returns boolean
language sql
stable
as $$
  select public.app_role() in ('employee', 'admin', 'super_admin');
$$;

create or replace function public.is_super_admin()
returns boolean
language sql
stable
as $$
  select public.app_role() = 'super_admin';
$$;


-- =============================================================================
-- 2. updated_at MAINTENANCE
-- =============================================================================

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create or replace trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

create or replace trigger trg_app_settings_updated_at
  before update on public.app_settings
  for each row execute function public.set_updated_at();

create or replace trigger trg_service_categories_updated_at
  before update on public.service_categories
  for each row execute function public.set_updated_at();

create or replace trigger trg_services_updated_at
  before update on public.services
  for each row execute function public.set_updated_at();

create or replace trigger trg_bag_options_updated_at
  before update on public.bag_options
  for each row execute function public.set_updated_at();

create or replace trigger trg_special_items_updated_at
  before update on public.special_items
  for each row execute function public.set_updated_at();

create or replace trigger trg_addresses_updated_at
  before update on public.addresses
  for each row execute function public.set_updated_at();

create or replace trigger trg_promo_codes_updated_at
  before update on public.promo_codes
  for each row execute function public.set_updated_at();

create or replace trigger trg_orders_updated_at
  before update on public.orders
  for each row execute function public.set_updated_at();

create or replace trigger trg_order_ratings_updated_at
  before update on public.order_ratings
  for each row execute function public.set_updated_at();

create or replace trigger trg_banners_updated_at
  before update on public.banners
  for each row execute function public.set_updated_at();


-- =============================================================================
-- 3. NEW-USER PROVISIONING + JWT ROLE INTEGRATION
-- =============================================================================

-- Creates a profile row for every new auth.users record and seeds the role
-- into app_metadata so it is carried in the JWT. Runs as SECURITY DEFINER so
-- it can write to public.profiles and auth.users regardless of RLS.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role user_role := coalesce(
    nullif(new.raw_app_meta_data ->> 'role', '')::user_role,
    'customer'
  );
begin
  insert into public.profiles (id, role, full_name, email, phone)
  values (
    new.id,
    v_role,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name'),
    new.email,
    new.phone
  );

  -- Ensure role is present in app_metadata so it flows into the JWT claim.
  update auth.users
     set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb)
                             || jsonb_build_object('role', v_role::text)
   where id = new.id;

  return new;
end;
$$;

create or replace trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Keeps the JWT app_metadata.role claim in sync whenever profiles.role changes
-- (e.g. an admin promotion). Takes effect on the user's next token refresh.
create or replace function public.sync_role_to_auth()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.role is distinct from old.role then
    update auth.users
       set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb)
                               || jsonb_build_object('role', new.role::text)
     where id = new.id;
  end if;
  return new;
end;
$$;

create or replace trigger trg_profiles_sync_role
  after update of role on public.profiles
  for each row execute function public.sync_role_to_auth();


-- =============================================================================
-- 4. ROLE-CHANGE AUTHORITY  (only super_admin manages admin/super_admin roles)
-- =============================================================================

create or replace function public.enforce_profile_role_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_actor user_role := public.app_role();
begin
  -- Trusted server-side contexts (service_role / definer scripts) are exempt.
  if public.is_service_role() then
    return new;
  end if;

  if new.role is distinct from old.role then
    -- Any role change requires an admin-level actor.
    if v_actor is null or v_actor not in ('admin', 'super_admin') then
      raise exception 'Insufficient privilege to change user role';
    end if;

    -- Granting or revoking admin / super_admin is reserved for super_admin.
    if (old.role in ('admin', 'super_admin') or new.role in ('admin', 'super_admin'))
       and v_actor <> 'super_admin' then
      raise exception 'Only super_admin can promote or demote admin roles';
    end if;
  end if;

  return new;
end;
$$;

create or replace trigger trg_profiles_enforce_role_change
  before update on public.profiles
  for each row execute function public.enforce_profile_role_change();


-- =============================================================================
-- 5. EMPLOYEE ORDER-UPDATE GUARD  (employees may change status fields only)
-- =============================================================================

create or replace function public.enforce_order_update_scope()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_actor user_role := public.app_role();
begin
  -- Trusted server contexts and admins may change any field.
  if public.is_service_role() or v_actor in ('admin', 'super_admin') then
    return new;
  end if;

  if v_actor = 'employee' then
    -- Employees may only advance status / ETA / completion. Every other
    -- business or financial field must be unchanged.
    if new.user_id             is distinct from old.user_id
       or new.order_number     is distinct from old.order_number
       or new.pickup_address_id   is distinct from old.pickup_address_id
       or new.delivery_address_id is distinct from old.delivery_address_id
       or new.pickup_date       is distinct from old.pickup_date
       or new.pickup_period     is distinct from old.pickup_period
       or new.delivery_date     is distinct from old.delivery_date
       or new.delivery_period   is distinct from old.delivery_period
       or new.subtotal          is distinct from old.subtotal
       or new.shipping_fee      is distinct from old.shipping_fee
       or new.tax_amount        is distinct from old.tax_amount
       or new.promo_code_id     is distinct from old.promo_code_id
       or new.discount_amount   is distinct from old.discount_amount
       or new.total             is distinct from old.total
       or new.currency          is distinct from old.currency
       or new.assigned_employee_id is distinct from old.assigned_employee_id
    then
      raise exception 'Employees may only update order status fields';
    end if;
  end if;

  return new;
end;
$$;

create or replace trigger trg_orders_enforce_update_scope
  before update on public.orders
  for each row execute function public.enforce_order_update_scope();


-- =============================================================================
-- 6. ENABLE ROW LEVEL SECURITY ON EVERY TABLE
-- =============================================================================

alter table public.profiles            enable row level security;
alter table public.app_settings        enable row level security;
alter table public.service_categories  enable row level security;
alter table public.services            enable row level security;
alter table public.bag_options         enable row level security;
alter table public.special_items       enable row level security;
alter table public.addresses           enable row level security;
alter table public.promo_codes         enable row level security;
alter table public.orders              enable row level security;
alter table public.order_items         enable row level security;
alter table public.order_status_events enable row level security;
alter table public.order_ratings       enable row level security;
alter table public.notifications       enable row level security;
alter table public.banners             enable row level security;
alter table public.device_tokens       enable row level security;
alter table public.activity_logs       enable row level security;


-- =============================================================================
-- 7. RLS POLICIES
-- =============================================================================

-- ---------------------------------------------------------------------------
-- 7.1 profiles
--   own row (read/update); admin full; employee may read customers on their
--   assigned orders. Role changes are governed by the trigger in §4.
-- ---------------------------------------------------------------------------
create policy profiles_select on public.profiles
  for select to authenticated
  using (
    id = auth.uid()
    or public.is_admin()
    or (
      public.is_staff()
      and exists (
        select 1 from public.orders o
        where o.assigned_employee_id = auth.uid()
          and o.user_id = profiles.id
      )
    )
  );

create policy profiles_insert on public.profiles
  for insert to authenticated
  with check (id = auth.uid() or public.is_admin());

create policy profiles_update on public.profiles
  for update to authenticated
  using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());

-- ---------------------------------------------------------------------------
-- 7.2 app_settings
--   read-only global config for any authenticated user (non-sensitive:
--   tax_rate, shipping_fee, currency); writes admin-only. Authoritative
--   pricing is still computed server-side (order-quote Edge Function later).
-- ---------------------------------------------------------------------------
create policy app_settings_select on public.app_settings
  for select to authenticated
  using (true);

create policy app_settings_insert on public.app_settings
  for insert to authenticated
  with check (public.is_admin());

create policy app_settings_update on public.app_settings
  for update to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy app_settings_delete on public.app_settings
  for delete to authenticated
  using (public.is_admin());

-- ---------------------------------------------------------------------------
-- 7.3 catalog: service_categories / services / bag_options / special_items
--   read active (any authenticated) or all (admin); write admin-only.
-- ---------------------------------------------------------------------------
create policy service_categories_select on public.service_categories
  for select to authenticated using (is_active or public.is_admin());
create policy service_categories_insert on public.service_categories
  for insert to authenticated with check (public.is_admin());
create policy service_categories_update on public.service_categories
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy service_categories_delete on public.service_categories
  for delete to authenticated using (public.is_admin());

create policy services_select on public.services
  for select to authenticated using (is_active or public.is_admin());
create policy services_insert on public.services
  for insert to authenticated with check (public.is_admin());
create policy services_update on public.services
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy services_delete on public.services
  for delete to authenticated using (public.is_admin());

create policy bag_options_select on public.bag_options
  for select to authenticated using (is_active or public.is_admin());
create policy bag_options_insert on public.bag_options
  for insert to authenticated with check (public.is_admin());
create policy bag_options_update on public.bag_options
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy bag_options_delete on public.bag_options
  for delete to authenticated using (public.is_admin());

create policy special_items_select on public.special_items
  for select to authenticated using (is_active or public.is_admin());
create policy special_items_insert on public.special_items
  for insert to authenticated with check (public.is_admin());
create policy special_items_update on public.special_items
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy special_items_delete on public.special_items
  for delete to authenticated using (public.is_admin());

-- ---------------------------------------------------------------------------
-- 7.4 addresses
--   owner full CRUD; admin read; employee read addresses on assigned orders.
-- ---------------------------------------------------------------------------
create policy addresses_select on public.addresses
  for select to authenticated
  using (
    user_id = auth.uid()
    or public.is_admin()
    or (
      public.is_staff()
      and exists (
        select 1 from public.orders o
        where o.assigned_employee_id = auth.uid()
          and (o.pickup_address_id = addresses.id or o.delivery_address_id = addresses.id)
      )
    )
  );

create policy addresses_insert on public.addresses
  for insert to authenticated
  with check (user_id = auth.uid() or public.is_admin());

create policy addresses_update on public.addresses
  for update to authenticated
  using (user_id = auth.uid() or public.is_admin())
  with check (user_id = auth.uid() or public.is_admin());

create policy addresses_delete on public.addresses
  for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- ---------------------------------------------------------------------------
-- 7.5 promo_codes
--   admin-only. Customers NEVER read promo codes directly — validation runs
--   server-side (Edge Function via service_role, which bypasses RLS).
-- ---------------------------------------------------------------------------
create policy promo_codes_select on public.promo_codes
  for select to authenticated using (public.is_admin());
create policy promo_codes_insert on public.promo_codes
  for insert to authenticated with check (public.is_admin());
create policy promo_codes_update on public.promo_codes
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy promo_codes_delete on public.promo_codes
  for delete to authenticated using (public.is_admin());

-- ---------------------------------------------------------------------------
-- 7.6 orders
--   customer: read own (no insert — order creation is server-side only).
--   employee: read + update ASSIGNED orders (status fields only, per §5 guard).
--   admin: full.
-- ---------------------------------------------------------------------------
create policy orders_select on public.orders
  for select to authenticated
  using (
    user_id = auth.uid()
    or assigned_employee_id = auth.uid()
    or public.is_admin()
  );

-- No customer INSERT policy: orders are created by the server (service_role
-- bypasses RLS). Admins may create manually.
create policy orders_insert on public.orders
  for insert to authenticated
  with check (public.is_admin());

create policy orders_update on public.orders
  for update to authenticated
  using (assigned_employee_id = auth.uid() or public.is_admin())
  with check (assigned_employee_id = auth.uid() or public.is_admin());

create policy orders_delete on public.orders
  for delete to authenticated
  using (public.is_admin());

-- ---------------------------------------------------------------------------
-- 7.7 order_items
--   readable if the parent order is visible; writes admin-only (creation is
--   server-side via the order-creation Edge Function).
-- ---------------------------------------------------------------------------
create policy order_items_select on public.order_items
  for select to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.orders o
      where o.id = order_items.order_id
        and (o.user_id = auth.uid() or o.assigned_employee_id = auth.uid())
    )
  );

create policy order_items_insert on public.order_items
  for insert to authenticated with check (public.is_admin());
create policy order_items_update on public.order_items
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy order_items_delete on public.order_items
  for delete to authenticated using (public.is_admin());

-- ---------------------------------------------------------------------------
-- 7.8 order_status_events  (append-only timeline)
--   read if parent order is visible; insert by admin or the ASSIGNED employee
--   (recording themselves as author). No update/delete (immutable history).
-- ---------------------------------------------------------------------------
create policy order_status_events_select on public.order_status_events
  for select to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.orders o
      where o.id = order_status_events.order_id
        and (o.user_id = auth.uid() or o.assigned_employee_id = auth.uid())
    )
  );

create policy order_status_events_insert on public.order_status_events
  for insert to authenticated
  with check (
    (created_by = auth.uid())
    and (
      public.is_admin()
      or (
        public.is_staff()
        and exists (
          select 1 from public.orders o
          where o.id = order_status_events.order_id
            and o.assigned_employee_id = auth.uid()
        )
      )
    )
  );

-- ---------------------------------------------------------------------------
-- 7.9 order_ratings
--   owner: create/read/update own; employee: read for assigned orders;
--   admin: read all + delete (moderation).
-- ---------------------------------------------------------------------------
create policy order_ratings_select on public.order_ratings
  for select to authenticated
  using (
    user_id = auth.uid()
    or public.is_admin()
    or (
      public.is_staff()
      and exists (
        select 1 from public.orders o
        where o.id = order_ratings.order_id
          and o.assigned_employee_id = auth.uid()
      )
    )
  );

create policy order_ratings_insert on public.order_ratings
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.orders o
      where o.id = order_ratings.order_id
        and o.user_id = auth.uid()
    )
  );

create policy order_ratings_update on public.order_ratings
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy order_ratings_delete on public.order_ratings
  for delete to authenticated
  using (public.is_admin());

-- ---------------------------------------------------------------------------
-- 7.10 notifications
--   owner: read + mark read + delete own; admin: read all + send (insert).
--   (System sends also go through service_role, which bypasses RLS.)
-- ---------------------------------------------------------------------------
create policy notifications_select on public.notifications
  for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

create policy notifications_insert on public.notifications
  for insert to authenticated
  with check (public.is_admin());

create policy notifications_update on public.notifications
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy notifications_delete on public.notifications
  for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- ---------------------------------------------------------------------------
-- 7.11 banners
--   read active + within schedule window (any authenticated); admin full CRUD.
-- ---------------------------------------------------------------------------
create policy banners_select on public.banners
  for select to authenticated
  using (
    public.is_admin()
    or (
      is_active
      and (starts_at is null or starts_at <= now())
      and (ends_at is null or ends_at >= now())
    )
  );

create policy banners_insert on public.banners
  for insert to authenticated with check (public.is_admin());
create policy banners_update on public.banners
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy banners_delete on public.banners
  for delete to authenticated using (public.is_admin());

-- ---------------------------------------------------------------------------
-- 7.12 device_tokens
--   owner full CRUD only.
-- ---------------------------------------------------------------------------
create policy device_tokens_select on public.device_tokens
  for select to authenticated using (user_id = auth.uid());
create policy device_tokens_insert on public.device_tokens
  for insert to authenticated with check (user_id = auth.uid());
create policy device_tokens_update on public.device_tokens
  for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy device_tokens_delete on public.device_tokens
  for delete to authenticated using (user_id = auth.uid());

-- ---------------------------------------------------------------------------
-- 7.13 activity_logs  (append-only audit)
--   admin read; staff may insert their own actions. No update/delete.
-- ---------------------------------------------------------------------------
create policy activity_logs_select on public.activity_logs
  for select to authenticated using (public.is_admin());

create policy activity_logs_insert on public.activity_logs
  for insert to authenticated
  with check (public.is_staff() and actor_id = auth.uid());


-- =============================================================================
-- 8. STORAGE OBJECT POLICIES
--   Policies on storage.objects for the three buckets. Buckets themselves are
--   provisioned separately; these policies are inert until they exist.
--   Path convention for avatars: "<user_uid>/<filename>".
-- =============================================================================

-- ---------------------------------------------------------------------------
-- 8.1 avatars  (private): owner-scoped read/write; admin read/delete.
-- ---------------------------------------------------------------------------
create policy avatars_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'avatars'
    and (owner = auth.uid() or public.is_admin())
  );

create policy avatars_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and owner = auth.uid()
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy avatars_update on storage.objects
  for update to authenticated
  using (bucket_id = 'avatars' and owner = auth.uid())
  with check (
    bucket_id = 'avatars'
    and owner = auth.uid()
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy avatars_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (owner = auth.uid() or public.is_admin())
  );

-- ---------------------------------------------------------------------------
-- 8.2 banners  (public read): anyone reads; admin writes.
-- ---------------------------------------------------------------------------
create policy banners_read on storage.objects
  for select to public
  using (bucket_id = 'banners');

create policy banners_write_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'banners' and public.is_admin());

create policy banners_write_update on storage.objects
  for update to authenticated
  using (bucket_id = 'banners' and public.is_admin())
  with check (bucket_id = 'banners' and public.is_admin());

create policy banners_write_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'banners' and public.is_admin());

-- ---------------------------------------------------------------------------
-- 8.3 service-icons  (public read): anyone reads; admin writes.
-- ---------------------------------------------------------------------------
create policy service_icons_read on storage.objects
  for select to public
  using (bucket_id = 'service-icons');

create policy service_icons_write_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'service-icons' and public.is_admin());

create policy service_icons_write_update on storage.objects
  for update to authenticated
  using (bucket_id = 'service-icons' and public.is_admin())
  with check (bucket_id = 'service-icons' and public.is_admin());

create policy service_icons_write_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'service-icons' and public.is_admin());

-- =============================================================================
-- End of auth_security
-- =============================================================================
