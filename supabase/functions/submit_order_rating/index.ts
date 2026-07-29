// POST /submit_order_rating
// Rates a delivered order (1–5). Only the order's own customer may rate, and
// only delivered orders (enforced in the RPC). Re-rating overwrites.
import { userClient } from "../_shared/client.ts";
import { callRpc } from "../_shared/rpc.ts";
import { guard, parseBody } from "../_shared/http.ts";
import { fail } from "../_shared/response.ts";

interface SubmitRatingBody {
  order_id: string;
  stars: number;
  comment?: string | null;
}

Deno.serve(async (req) => {
  const guarded = guard(req);
  if (guarded) return guarded;

  const parsed = await parseBody<SubmitRatingBody>(req, ["order_id", "stars"]);
  if ("error" in parsed) return parsed.error;
  const b = parsed.body;

  if (typeof b.stars !== "number" || b.stars < 1 || b.stars > 5) {
    return fail({ code: "validation", message: "Rating must be between 1 and 5." });
  }

  return await callRpc(userClient(req), "submit_order_rating", {
    p_order_id: b.order_id,
    p_stars: b.stars,
    p_comment: b.comment ?? null,
  });
});
