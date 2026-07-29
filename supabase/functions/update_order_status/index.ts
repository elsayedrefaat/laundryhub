// POST /update_order_status
// Advances an order's status. Allowed for an admin or the assigned employee
// (enforced in the RPC, which also writes the timeline event, customer
// notification, and activity log atomically).
import { userClient } from "../_shared/client.ts";
import { callRpc } from "../_shared/rpc.ts";
import { guard, parseBody } from "../_shared/http.ts";

type OrderStatus =
  | "pending"
  | "confirmed"
  | "pickup_scheduled"
  | "picked_up"
  | "in_progress"
  | "out_for_delivery"
  | "delivered"
  | "cancelled";

interface UpdateOrderStatusBody {
  order_id: string;
  status: OrderStatus;
  note?: string | null;
}

Deno.serve(async (req) => {
  const guarded = guard(req);
  if (guarded) return guarded;

  const parsed = await parseBody<UpdateOrderStatusBody>(req, ["order_id", "status"]);
  if ("error" in parsed) return parsed.error;
  const b = parsed.body;

  return await callRpc(userClient(req), "update_order_status", {
    p_order_id: b.order_id,
    p_status: b.status,
    p_note: b.note ?? null,
  });
});
