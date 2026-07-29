// Calls a SQL RPC and translates its typed result ({ ok, data | error }) into a
// typed HTTP response. Keeps every Edge Function handler thin and uniform.
import { type SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2.45.0";
import { fail, ok, statusForCode } from "./response.ts";

interface RpcResult {
  ok: boolean;
  data?: unknown;
  error?: { code: string; message: string };
}

export async function callRpc(
  supabase: SupabaseClient,
  fn: string,
  args: Record<string, unknown>,
): Promise<Response> {
  const { data, error } = await supabase.rpc(fn, args);

  // Transport / unexpected DB error.
  if (error) {
    return fail({ code: "internal", message: error.message }, 500);
  }

  const result = data as RpcResult | null;
  if (!result || result.ok !== true) {
    const e = result?.error ?? { code: "unknown", message: "Unknown error" };
    return fail(e, statusForCode(e.code));
  }

  return ok(result.data);
}
