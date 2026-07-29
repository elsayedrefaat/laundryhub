// Small request helpers: CORS preflight, method guard, and JSON body parsing
// with a required-field check. Shared by every handler.
import { corsHeaders } from "./cors.ts";
import { fail } from "./response.ts";

// Returns a Response for OPTIONS/non-POST requests, or null to continue.
export function guard(req: Request): Response | null {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return fail({ code: "validation", message: "Method not allowed." }, 405);
  }
  return null;
}

// Parse the JSON body and assert the listed fields are present (non-empty).
export async function parseBody<T>(
  req: Request,
  required: (keyof T)[],
): Promise<{ body: T } | { error: Response }> {
  let body: T;
  try {
    body = await req.json() as T;
  } catch {
    return { error: fail({ code: "validation", message: "Invalid JSON body." }) };
  }
  for (const key of required) {
    const v = (body as Record<string, unknown>)[key as string];
    if (v === undefined || v === null || v === "") {
      return {
        error: fail({ code: "validation", message: `Missing field: ${String(key)}` }),
      };
    }
  }
  return { body };
}
