// POST /complete_order
// Marks an order delivered (sets completed_at, timeline event, notification,
// activity log). Admin or the assigned employee (enforced in the RPC).
import { userClient } from "../_shared/client.ts";
import { callRpc } from "../_shared/rpc.ts";
import { guard, parseBody } from "../_shared/http.ts";

interface CompleteOrderBody {
  order_id: string;
  note?: string | null;
}

Deno.serve(async (req) => {
  const guarded = guard(req);
  if (guarded) return guarded;

  const parsed = await parseBody<CompleteOrderBody>(req, ["order_id"]);
  if ("error" in parsed) return parsed.error;
  const b = parsed.body;

  return await callRpc(userClient(req), "complete_order", {
    p_order_id: b.order_id,
    p_note: b.note ?? null,
  });
});
