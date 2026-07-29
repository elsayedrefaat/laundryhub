# Portfolio Review

An independent-style engineering review of Cleanzy as it stands after five
sprints, written from four perspectives a real reviewer might bring to this
repository, followed by the final evaluation the Sprint 5 brief asked for:
13 scored dimensions and five direct questions. `docs/FINAL_SCORE.md` is the
scorecard; this is the narrative behind it.

---

## Four perspectives

### As a Senior Flutter Engineer

The architecture is the strongest signal here: Clean Architecture applied
without dogma (`data → domain → presentation` per feature, `Either<Failure,
T>` from `fpdart` instead of exceptions crossing layer boundaries), a
codegen-free `copyWith` sentinel that solves a real bug (clearing a nullable
field) without pulling in `build_runner`, and a router `redirect` that's a
pure, unit-tested function rather than logic buried in a widget's
`initState`. These are the choices of someone who has hit the problems
Freezed/`gen_l10n`/naive `copyWith` are meant to solve and picked a
deliberately lighter tool for this project's size — and said so in
`docs/TECH_DEBT.md` item 10, rather than presenting the lack of codegen as
an oversight.

What a Flutter engineer would flag on a closer read: the `buildWhen`
isolation (Sprint 4) is real and well-targeted (see `docs/Sprint4_Report.md`
for the exact rebuild-scope table), but it only exists on Create Order's 9
call sites — every other feature's single `BlocBuilder` wraps its whole
page, which is *fine* today (there's only one consumer per page) but is a
pattern a reviewer would want confirmed as "not needed yet," not "not
noticed."

### As a Tech Lead

The thing a tech lead actually cares about — can a new hire ship a feature
safely on day three — is answered by `lib/di/modules/` and the feature-first
structure: one module file, one repository/datasource pair `with
SupabaseFailureMapper`, register in `injection_container.dart`. That's a
known, repeatable recipe, not tribal knowledge. `CONTRIBUTING.md`'s mandatory
pre-PR gate (`flutter clean && pub get && dart format . && flutter analyze
&& flutter test`) means "did you run the checks" is never a review comment.

The gap a tech lead would push back on before merging new feature work:
`docs/TECH_DEBT.md` item 4 — five of six repositories have zero tests, and
there are zero datasource-level tests anywhere. The one repository that *is*
tested (`SupabaseCreateOrderRepository`, Sprint 4) establishes a pattern the
other five don't follow yet, which means "add a repository test" isn't
enforced by anything except discipline. A tech lead would want that gap
closed, or at minimum CI-gated, before calling the test suite "done" rather
than "started."

### As an Engineering Manager

From a delivery-risk standpoint, the five sprint reports plus this release's
documents are the actual artifact worth noting: every claimed fix is tied to
a real `flutter analyze`/`flutter test` run, not a description of intended
work. `docs/FINAL_SCORE.md`'s honesty about the overall score *not* climbing
after Sprint 2 — because breadth-limited dimensions (Accessibility 6.5,
Localization 7) offset depth gains (Documentation 9.5, Code quality 9) — is
the kind of reporting that builds trust in status updates generally; a
manager who reads that section learns more about how this engineer reports
progress than about the app itself.

The risk an EM would price in: `docs/TECH_DEBT.md` items 1–3 (localization,
accessibility, responsiveness) are all "infrastructure done, breadth
missing" — meaning the *pattern* is proven (Auth/Onboarding fully localized
and RTL-correct) but shipping it everywhere is still 4 more screens' worth
of mechanical, low-risk-but-nonzero work. That's plannable, estimable debt,
not a surprise — which is exactly what a manager wants debt to look like.

### As a Startup CTO

For a CTO evaluating "can I bet the company on this codebase," the two
questions are: does it work, and can it scale past the first version. On
the first — yes: server-authoritative pricing/order logic (Postgres RPCs +
RLS + Edge Functions), a real auth guard gating routes, and 131 tests
covering the business-logic layer say this wasn't hand-waved. On the
second — `docs/Sprint4_Report.md`'s scalability review is grounded in the
actual schema (the role model already exists in Postgres/JWT `app_metadata`,
just not read client-side yet) rather than generic "it depends" language,
which is what a CTO needs to actually plan a roadmap.

What a CTO would ask before funding the next phase: item 9 in
`docs/TECH_DEBT.md` — Supabase Realtime is designed into the schema but not
wired, meaning "live order tracking" (a core value proposition for an
on-demand laundry app) is currently one-shot reads. That's the single
highest-leverage feature gap for the product, not a code-quality gap — worth
naming explicitly rather than burying in a 12-item list.

---

## Final Evaluation

### Scores

See `docs/FINAL_SCORE.md` for the full progression table across all five
sprints. Final (Sprint 5) scores:

| Dimension | Score /10 |
|---|---:|
| Architecture | 9 |
| Flutter best practices | 8.5 |
| Code quality | 9 |
| Maintainability | 8.5 |
| Scalability | 8.5 |
| Performance | 8 |
| Security | 8.5 |
| Accessibility | 6.5 |
| Localization | 7 |
| Testing | 7.5 |
| Documentation | 9.5 |
| Developer experience | 8.5 |
| Portfolio quality | 9 |
| **Overall engineering score** | **≈ 8.4** |

### 1. Is this repository production-ready?

**Yes, for its actual current scope** — a customer-facing MVP with
server-authoritative business logic, a real auth guard, and a verified,
passing test suite. **Not yet** for the specific gaps that are genuinely
product-facing rather than cosmetic: no live order tracking (Realtime
unwired), pagination that will silently truncate history past 50 items, and
no payments/push-dispatch (explicitly out of scope, per
`docs/TECH_DEBT.md` item 12, not overlooked). None of these are code-quality
defects — they're scoped features not yet built, which is a materially
different risk profile than "the code that exists is unreliable."

### 2. Is this repository suitable as a Senior Flutter Engineer portfolio project?

**Yes.** The combination that makes the case: a real architectural fix
(the `copyWith` nullable-clearing bug) tied to a test that would catch a
regression, a documented five-sprint history where every claim was checked
against a real toolchain instead of asserted, and portfolio infrastructure
(architecture diagrams, changelog, contributing guide, license) that most
side projects skip entirely. A senior reviewer skimming this repo for 15
minutes would see evidence of judgment (what was fixed vs. what was
deliberately deferred and why) rather than just a feature list.

### 3. What would still prevent it from being considered Staff-level engineering?

Three concrete gaps, not a vague "needs more polish":

- **Test breadth, not depth.** The tested layers (use cases, Cubits, the
  router guard, one repository) are tested well. But 5 of 6 repositories,
  every datasource, and every widget/page body are untested. Staff-level
  work usually means the *risky* layers are covered comprehensively — here,
  the layer that talks to the network (datasources) has literally zero
  tests, which is where real bugs (malformed responses, RLS denials, edge
  cases in RPC envelopes) actually live.
- **UI-layer breadth.** Localization, accessibility, and responsiveness are
  all *correctly implemented* where they've been applied (Auth, Onboarding,
  shared widgets) but not applied to the other 5 features. A staff engineer
  is expected to either finish the rollout or make an explicit, written
  product call to scope it down — the current state is "in progress,"
  clearly labeled as such, which is honest but not yet finished.
- **No systems-level proof under load.** Nothing here demonstrates behavior
  under concurrency, large datasets, or degraded network conditions — the
  scalability review (Sprint 4) is a sound *analysis*, but staff-level
  portfolios usually pair that analysis with at least one measured result
  (e.g., a pagination benchmark, a load test against the RPCs).

### 4. If you were interviewing the repository owner, what questions would you ask?

1. "Sprint 2 found that failure handling, RPC parsing, and DI modules were
   *already* correctly implemented — walk me through how you verified that
   rather than assuming it, and what you'd do differently to catch that
   earlier."
2. "You chose a hand-rolled `copyWith` sentinel over Freezed, and hand-rolled
   `AppLocalizations` over `gen_l10n`. What would make you actually migrate,
   and what's the cost you're avoiding by not migrating today?"
3. "Your test suite is deep on business logic and empty on datasources and
   widgets. If you had one more week, would you add datasource tests, golden
   tests, or finish the localization/a11y rollout — and why that order?"
4. "The schema already models `employee`/`admin` roles, but the client
   doesn't read them. Walk me through exactly what you'd change to add an
   employee-facing view — which files, which layer, and what stays
   untouched."
5. "Your `FINAL_SCORE.md` shows the overall score plateauing after Sprint 2
   even though real work kept happening in Sprints 3–4. Why did you report
   it that way instead of finding a metric that trended upward?"

### 5. What are the five highest-impact improvements that could elevate this repository from Senior-level to exceptional?

1. **Datasource-level tests** for the raw PostgREST/Edge Function call
   sites — currently zero exist at any layer for the actual network
   boundary, which is where real-world bugs concentrate.
2. **Finish the localization/accessibility/responsiveness rollout** to
   Home, Orders, Profile, and Create Order — the pattern is proven; this is
   volume, not risk, and closing it converts "in progress" into "done."
3. **Wire Supabase Realtime** for order status — the single change with the
   highest product impact, since live tracking is the app's core value
   proposition and the schema already supports it.
4. **Cursor-based pagination** for order/notification history before either
   list organically exceeds the current hard `limit: 50` in production.
5. **One end-to-end integration test** (sign up → create order → track to
   completion) plus a handful of golden tests for the design system's core
   widgets — the missing top and bottom of an otherwise well-built test
   pyramid (see `docs/Architecture_Diagrams.md` §13).
