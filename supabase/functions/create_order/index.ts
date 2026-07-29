// POST /create_order
// Places an order. All pricing (subtotal, shipping, tax, promo, total) is
// computed server-side by the create_order RPC — client totals are ignored.
import { userClient } from "../_shared/client.ts";
import { callRpc } from "../_shared/rpc.ts";
import { guard, parseBody } from "../_shared/http.ts";

interface SpecialItemInput {
  slug: string;
  quantity: number;
}

interface CreateOrderBody {
  pickup_address_id: string;
  delivery_address_id: string;
  service_slug: string;
  bag_slug: string;
  special_items?: SpecialItemInput[];
  pickup_date: string; // YYYY-MM-DD
  pickup_period: "morning" | "afternoon";
  delivery_date: string; // YYYY-MM-DD
  delivery_period: "morning" | "afternoon";
  promo_code?: string | null;
}

Deno.serve(async (req) => {
  const guarded = guard(req);
  if (guarded) return guarded;

  const parsed = await parseBody<CreateOrderBody>(req, [
    "pickup_address_id",
    "delivery_address_id",
    "service_slug",
    "bag_slug",
    "pickup_date",
    "pickup_period",
    "delivery_date",
    "delivery_period",
  ]);
  if ("error" in parsed) return parsed.error;
  const b = parsed.body;

  return await callRpc(userClient(req), "create_order", {
    p_pickup_address_id: b.pickup_address_id,
    p_delivery_address_id: b.delivery_address_id,
    p_service_slug: b.service_slug,
    p_bag_slug: b.bag_slug,
    p_special_items: b.special_items ?? [],
    p_pickup_date: b.pickup_date,
    p_pickup_period: b.pickup_period,
    p_delivery_date: b.delivery_date,
    p_delivery_period: b.delivery_period,
    p_promo_code: b.promo_code ?? null,
  });
});
