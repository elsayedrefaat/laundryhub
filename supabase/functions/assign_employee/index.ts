// POST /assign_employee
// Assigns an order to an employee. Admin only (enforced in the RPC).
import { userClient } from "../_shared/client.ts";
import { callRpc } from "../_shared/rpc.ts";
import { guard, parseBody } from "../_shared/http.ts";

interface AssignEmployeeBody {
  order_id: string;
  employee_id: string;
}

Deno.serve(async (req) => {
  const guarded = guard(req);
  if (guarded) return guarded;

  const parsed = await parseBody<AssignEmployeeBody>(req, ["order_id", "employee_id"]);
  if ("error" in parsed) return parsed.error;
  const b = parsed.body;

  return await callRpc(userClient(req), "assign_employee", {
    p_order_id: b.order_id,
    p_employee_id: b.employee_id,
  });
});
