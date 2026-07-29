# Development Workflow

## Iterative build process

The design system and, later, feature UI are built in small, single-purpose
iterations (one token module or one widget at a time), never in bulk. Each
iteration follows the same loop:

1. Implement the one thing in scope for this iteration — nothing else.
2. Run `flutter analyze` — zero issues required.
3. Run `flutter test` — all tests must pass.
4. **Design Fidelity Review** — verify the implementation against the Figma
   file's production screens (see checklist below). Any discrepancy between
   Figma and the current design system is reported with a proposed fix and
   held for approval — existing tokens are never changed silently.
5. **Senior code review** — re-read the diff as a reviewer would: SOLID,
   Clean Architecture layering, readability, const-correctness, no dead code /
   unused imports / duplicate logic, no over- or under-engineering.
6. Refactor anything the review flags, then re-run steps 2–3.
7. Update documentation — `docs/design-system/` for token/widget changes,
   `docs/development/` for process or convention changes, `docs/architecture/`
   with a new ADR for any package, pattern, or structural decision.
8. Stop and wait for approval before starting the next iteration.

An iteration is only complete once analyze, test, the fidelity review, the code
review, and documentation all pass — not just the code.

## Design Fidelity Review checklist

- Colors match the design tokens exactly.
- Typography matches font, weight, size, line height, letter spacing.
- Spacing matches the Figma spacing scale.
- Border radius matches the design tokens.
- Shadows match production shadows.
- Icon sizes and spacing are correct.
- Component dimensions are consistent.
- Padding/margins match the design.
- Alignment is pixel-consistent.
- Touch targets meet accessibility requirements (≥ 44×44 logical pixels).
- RTL layout behaves correctly.
- Dark theme compatibility has been considered (even if not yet implemented).
- Material 3 compatibility is preserved.
- Animations/transitions, if present, match the intended UX.
- Loading / Empty / Error / Disabled / Hover / Focused / Pressed states exist
  where the component calls for them.
- No visual regression against already-implemented screens/widgets.

Not every item is checkable at every layer — e.g. touch targets and interaction
states aren't meaningful for a pure token file. When an item doesn't apply yet,
say so explicitly rather than skipping it silently; note *when* it becomes
checkable (which iteration introduces the relevant widget/screen).

## Source of truth

The Laundry-App Figma file's **production screens only** (Home, Orders, Create
Order, Profile). The file's "Component Preview" page is a separate, unused
generic UI-kit import (different color theme) and is never a source for any
token or component spec.

## Where things live

- `lib/design_system/` — design tokens and shared widgets (feature-agnostic).
- `lib/features/<feature>/` — one folder per screen/flow, each internally
  layered `data` / `domain` / `presentation` (Clean Architecture).
- `docs/design-system/` — token tables mapped to their Figma source, kept in
  sync with `lib/design_system/`.
- `docs/architecture/` — ADRs for irreversible or hard-to-change technical
  decisions (packages, patterns, project structure).
- `docs/development/` — this file; process and conventions.

## Definition of Done

Starting with the first feature implementation (Home) and for every feature,
screen, reusable widget, and major component thereafter, "complete" means every
item below is satisfied — not just that the code compiles:

- **Functional** — business requirements fully implemented, complete user flow,
  edge cases handled, validation implemented, loading/empty/error/success states
  exist, retry actions available where appropriate.
- **Design** — pixel-perfect match with Figma: typography, colors, spacing,
  radius, shadows, icon sizes, component dimensions, visual hierarchy,
  interaction states; no visual regressions.
- **Responsive** — correct on small and large phones (and tablets, if
  supported), Safe Area respected, handles different screen densities,
  supports orientation changes where applicable.
- **Accessibility** — RTL verified, dynamic text scaling supported, minimum
  48×48dp touch targets, semantic labels where appropriate, sufficient color
  contrast, keyboard-navigation readiness and screen-reader compatibility
  considered.
- **Architecture** — Clean Architecture + Feature-First followed, reuses
  existing components, no duplicated business logic or UI, no hardcoded design
  values, no unnecessary abstractions or dependencies, public APIs documented.
- **Performance** — `const` used wherever possible, minimal rebuilds, efficient
  widget tree, lazy loading where appropriate, optimized images/SVGs, no
  unnecessary allocations/animations, no regressions.
- **Testing** — `flutter analyze` and `flutter test` pass; unit tests for
  business logic (Cubits/use cases/repositories); widget tests for critical
  reusable widgets; existing tests continue to pass.
- **Documentation** — `docs/design-system/` and `docs/development/` updated, a
  new ADR added if an architectural decision was made, public reusable widgets
  carry usage documentation.

Before marking anything complete: run a Design Fidelity Review, a senior
engineer code review, a performance review, and an accessibility review; verify
every quality gate; then summarize what was implemented, any trade-offs, and any
remaining technical debt. If any requirement can't be met, that's stated
explicitly and held for approval rather than marking the work done.

## Zero Technical Debt Policy

No TODOs, FIXMEs, temporary implementations, placeholder code, mock logic in
production code, or commented-out code, unless explicitly requested. If a
temporary solution is genuinely unavoidable: explain why, estimate its impact,
document it, log it in
[`docs/development/technical_debt.md`](technical_debt.md), and get approval
before proceeding. The goal is a main branch that is production-ready at all
times.

## RTL-safe spacing

`AppSpacing`'s `horizontalN`/`verticalN`/`allN` helpers are symmetric, so
they're inherently RTL-safe as-is. If a widget ever needs *asymmetric*
one-sided spacing (e.g. a bigger gap after an icon than before it), build it
with `EdgeInsetsDirectional.only(start:, end:)` from `AppSpacing` values —
never `EdgeInsets.only(left:, right:)` — so it mirrors correctly under RTL
instead of needing a manual direction check later.

## Test folder convention

`test/` mirrors `lib/`'s structure as features are added — e.g.
`test/features/create_order/...`, `test/design_system/...` — rather than one
flat folder, so tests stay easy to locate as the app grows toward 200+ screens
and multiple contributors.

## Extending the design system

Adding a new token value (e.g. a new spacing step) is additive, not a redesign:
add the constant, cite its Figma source, update the matching doc table. Adding a
new *package*, pattern, or restructuring existing modules requires an ADR
**before** implementation, per the Architecture Decision Policy.
