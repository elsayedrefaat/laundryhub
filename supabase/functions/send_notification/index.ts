// POST /send_notification
// Sends a notification to a single user, or broadcasts to all active customers
// when user_id is omitted. Admin / service_role only (enforced in the RPC).
import { userClient } from "../_shared/client.ts";
import { callRpc } from "../_shared/rpc.ts";
import { guard, parseBody } from "../_shared/http.ts";

type TargetType = "order" | "promo" | "banner" | "none";

interface SendNotificationBody {
  user_id?: string | null; // null / omitted => broadcast to all active customers
  type_key?: string;
  title: string;
  description: string;
  target_type?: TargetType;
  target_id?: string | null;
}

Deno.serve(async (req) => {
  const guarded = guard(req);
  if (guarded) return guarded;

  const parsed = await parseBody<SendNotificationBody>(req, ["title", "description"]);
  if ("error" in parsed) return parsed.error;
  const b = parsed.body;

  return await callRpc(userClient(req), "send_notification", {
    p_user_id: b.user_id ?? null,
    p_type_key: b.type_key ?? "offer",
    p_title: b.title,
    p_description: b.description,
    p_target_type: b.target_type ?? "none",
    p_target_id: b.target_id ?? null,
  });
});
