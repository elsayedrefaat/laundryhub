-- =============================================================================
-- Cleanzy — Phase 10 critical fix: atomic default-address switch
-- Migration: set_default_address_rpc
-- =============================================================================
-- Replaces the client's previous two-round-trip "clear old default, then set
-- new default" sequence (SupabaseAddressesDatasource) with a single
-- transactional RPC. The addresses table's own partial unique index already
-- guarantees at most one default per user at rest; it does NOT protect
-- against a dropped connection between the two separate client writes
-- leaving a user with zero defaults (which then silently breaks
-- CreateOrderCubit.submitOrder, since GetDefaultAddress returns null). A
-- single SECURITY DEFINER function makes both writes one transaction.
-- =============================================================================

create or replace function public.set_default_address(p_address_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user uuid := auth.uid();
  v_found boolean;
begin
  if v_user is null then
    return public._err('unauthenticated', 'Sign in required.');
  end if;

  select true into v_found
    from public.addresses
   where id = p_address_id and user_id = v_user and deleted_at is null;
  if not found then
    return public._err('not_found', 'Address not found.');
  end if;

  -- Both writes below run inside this function's single transaction, so a
  -- crash or dropped connection can never leave the user with zero defaults
  -- (the previous failure mode) — either both apply or neither does.
  update public.addresses
     set is_default = false
   where user_id = v_user and is_default and id <> p_address_id;

  update public.addresses
     set is_default = true
   where id = p_address_id;

  return jsonb_build_object(
    'ok', true,
    'data', (
      select jsonb_build_object(
        'id', id,
        'label', label,
        'street_address', street_address,
        'city', city,
        'is_default', is_default
      )
      from public.addresses
      where id = p_address_id
    )
  );
end;
$$;

revoke execute on function public.set_default_address(uuid) from public;
grant execute on function public.set_default_address(uuid) to authenticated, service_role;

-- =============================================================================
-- End of set_default_address_rpc
-- =============================================================================
