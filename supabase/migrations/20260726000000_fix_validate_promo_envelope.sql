-- =============================================================================
-- Cleanzy — fix validate_promo's response envelope
-- Migration: fix_validate_promo_envelope
-- =============================================================================
-- Bug found integrating the Flutter client against the deployed
-- `validate_promo` Edge Function (Phase 7, Part 2):
--
-- `supabase/functions/_shared/rpc.ts`'s `callRpc()` expects every RPC to
-- return `{"ok": true, "data": <payload>}` on success — every RPC in
-- business_logic.sql follows this except `validate_promo`, which returned
-- `_validate_promo_amount(...)`'s result (`{"ok": true, "valid": ...,
-- "discount_amount": ..., "message": ...}`) directly, with no nested
-- "data" key. `callRpc()` still saw `ok: true` and returned `ok(result.data)`
-- — but `result.data` doesn't exist on that shape, so the Edge Function's
-- HTTP response body was `{"success": true}` with the actual validity/
-- discount/message payload silently dropped, for every promo code.
--
-- Fix: wrap the same computation in the "data" envelope every other RPC
-- already uses. Signature is unchanged, so no grant/Edge Function changes
-- are needed.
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
  v_user   uuid := auth.uid();
  v_sub    numeric;
  v_result jsonb;
begin
  if v_user is null then
    return public._err('unauthenticated', 'Sign in required.');
  end if;
  v_sub := public._cart_subtotal(p_bag_slug, p_special_items);
  v_result := public._validate_promo_amount(p_code, v_sub, v_user) || jsonb_build_object('subtotal', v_sub);
  return jsonb_build_object('ok', true, 'data', v_result);
end;
$$;

-- =============================================================================
-- End of fix_validate_promo_envelope
-- =============================================================================
