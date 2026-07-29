// Typed JSON response helpers shared by all Cleanzy Edge Functions.
import { corsHeaders } from "./cors.ts";

export interface ApiError {
  code: string;
  message: string;
}

export type ApiResponse<T> =
  | { success: true; data: T }
  | { success: false; error: ApiError };

function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

export function ok<T>(data: T, status = 200): Response {
  return jsonResponse({ success: true, data }, status);
}

export function fail(error: ApiError, status = 400): Response {
  return jsonResponse({ success: false, error }, status);
}

// Map a business error code (from the SQL RPC layer) to an HTTP status.
export function statusForCode(code: string): number {
  switch (code) {
    case "unauthenticated":
      return 401;
    case "forbidden":
      return 403;
    case "not_found":
      return 404;
    case "conflict":
      return 409;
    default:
      return 400; // validation and anything else
  }
}
