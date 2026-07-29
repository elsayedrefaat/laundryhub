// POST /update_app_settings
// Upserts an app_settings key. Admin only; sensitive keys (tax_rate, currency)
// require super_admin (enforced in the RPC). `value` is arbitrary JSON.
import { userClient } from "../_shared/client.ts";
import { callRpc } from "../_shared/rpc.ts";
import { guard, parseBody } from "../_shared/http.ts";
import { fail } from "../_shared/response.ts";

interface UpdateAppSettingsBody {
  key: string;
  value: unknown; // stored as jsonb
}

Deno.serve(async (req) => {
  const guarded = guard(req);
  if (guarded) return guarded;

  const parsed = await parseBody<UpdateAppSettingsBody>(req, ["key"]);
  if ("error" in parsed) return parsed.error;
  const b = parsed.body;

  if (b.value === undefined) {
    return fail({ code: "validation", message: "A value is required." });
  }

  return await callRpc(userClient(req), "update_app_settings", {
    p_key: b.key,
    p_value: b.value,
  });
});
