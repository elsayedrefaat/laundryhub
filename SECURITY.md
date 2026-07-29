# Security

## Reporting a vulnerability

This is a portfolio/reference project rather than a live production service,
but if you find a genuine security issue in the code (e.g. an RLS policy gap,
an auth bypass, an injection vector in an Edge Function), please **do not**
open a public issue. Instead, open a [GitHub Security Advisory](../../security/advisories/new)
on this repository, or reach out privately to the maintainer via their
GitHub profile. A response should follow within a few days.

## How this application handles security

- **Server-authoritative everything.** Pricing, promo validation, and order
  status transitions are computed and enforced in Postgres (SQL RPCs) and
  Edge Functions, never trusted from the client. See
  [`ARCHITECTURE.md`](ARCHITECTURE.md).
- **Row Level Security on every table** (`supabase/migrations/`), plus
  Postgres helper functions (`is_admin()`, `is_staff()`, `is_super_admin()`,
  `is_service_role()`) that read the caller's role from their JWT
  `app_metadata` rather than from client-supplied input.
- **Edge Functions run with the caller's JWT**, not a service-role bypass —
  RLS still applies to every request they make, so a compromised or buggy
  Edge Function can't silently read/write data the caller's role shouldn't
  reach.
- **Environment secrets are never committed.** `.env` is gitignored; only
  `.env.EXAMPLE` (placeholder values) is tracked. The Supabase key the app
  ships with (`SUPABASE_ANON_KEY`) is Supabase's public/publishable
  anon key by design — it identifies the project, it is not a bypass
  credential, and RLS is what actually protects the data behind it. It is
  still never hardcoded — it's read once through
  `lib/core/config/env.dart`, which fails loudly at startup if it's missing.
- **User-safe error messages.** Every repository maps backend exceptions to
  a typed `Failure` via the shared `SupabaseFailureMapper` mixin, so a raw
  Postgres/Auth error string is never rendered directly to a user.
- **Storage paths, not signed URLs, are persisted.** Database columns store
  bucket-relative paths for avatars/banners/service icons; URL generation
  stays server-controlled rather than baking a potentially long-lived
  signed URL into the database.

## Repository hygiene (why this repo is safe to be public)

Before publishing, this repository was audited and sanitized:
- No `.env` file, API key, service-role key, or access token is present in
  any tracked file or in this repository's git history (history starts
  fresh at the public-portfolio import — see [`NOTICE.md`](NOTICE.md)).
- A local Supabase CLI cache directory that had been accidentally tracked
  in the original private repository (containing a live project
  reference/connection string) was identified during the audit and
  excluded entirely — it is CLI-regenerated state, not application code,
  and is not needed to build or run the app.
- Developer machine-specific paths in local helper scripts were
  genericized.
- No keystore files, signing credentials, `google-services.json`, or
  `GoogleService-Info.plist` are present — this app has no committed
  platform signing material.

If you clone this repo to run it yourself, you provide your **own**
Supabase project's URL and anon key via your own `.env` (copied from
`.env.EXAMPLE`) — see [`README.md`](README.md#getting-started).
