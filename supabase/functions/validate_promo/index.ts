// POST /validate_promo
// Validates a promo code against the current cart. The subtotal is recomputed
// server-side from the catalog (bag + special items) — never taken from the client.
import { userClient } from "../_shared/client.ts";
import { callRpc } from "../_shared/rpc.ts";
import { guard, parseBody } from "../_shared/http.ts";

interface SpecialItemInput {
  slug: string;
  quantity: number;
}

interface ValidatePromoBody {
  code: string;
  bag_slug?: string | null;
  special_items?: SpecialItemInput[];
}

Deno.serve(async (req) => {
  const guarded = guard(req);
  if (guarded) return guarded;

  const parsed = await parseBody<ValidatePromoBody>(req, ["code"]);
  if ("error" in parsed) return parsed.error;
  const b = parsed.body;

  return await callRpc(userClient(req), "validate_promo", {
    p_code: b.code,
    p_bag_slug: b.bag_slug ?? null,
    p_special_items: b.special_items ?? [],
  });
});
