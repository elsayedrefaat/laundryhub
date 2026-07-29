# Release Checklist — Sprint 5 Sign-off

A point-in-time checklist for this release. Each line reflects something
actually run or verified this sprint (see `docs/Release_Report.md` for the
full detail), not a generic template.

## Build & quality gates

- [x] `flutter clean` — succeeds
- [x] `flutter pub get` — succeeds, all constraints satisfied
- [x] `dart format .` — 220 files, 0 changed
- [x] `flutter analyze` — 0 issues
- [x] `flutter test` — 131 / 131 passing
- [x] `flutter test --coverage` — 131 / 131 passing, `coverage/lcov.info` generated (28.1% line coverage — see `docs/Release_Report.md` for the breakdown by area)
- [x] Auto-regenerated plugin registrant files (macOS/Windows) reverted after the clean/test cycle so the diff stays scoped

## Repository hygiene

- [x] No `TODO`/`FIXME`/`XXX`/`HACK` comments in `lib/`
- [x] No commented-out code
- [x] No unused assets, dead files, or duplicate utilities
- [x] No stray debug artifacts (two leftover screenshots found and removed)
- [x] Magic numbers/strings already centralized (`AppRoutes`, `SupabaseConstants`) — nothing to extract

## GitHub readiness

- [x] `.gitignore` present and correct
- [x] `LICENSE` present (MIT)
- [x] README has badges (Flutter, architecture, state, backend, tests, analyzer, license), each linking to real evidence
- [x] `CONTRIBUTING.md` present, with a mandatory pre-PR quality-gate section
- [x] `.env.EXAMPLE` present; secrets never committed (verified: only the public anon key is expected in `.env`)
- [x] Setup instructions in README match a fresh `pub get` + `.env` copy + `flutter run` flow
- [x] Known limitations / roadmap section reflects the current `docs/TECH_DEBT.md`, not an earlier sprint's

## Documentation

- [x] `README.md` — rewritten, current
- [x] `CHANGELOG.md` — full history, Keep-a-Changelog style, one section per sprint
- [x] `docs/ARCHITECTURE_REPORT.md` — historical record preserved, preface added pointing to the current reference
- [x] `docs/Architecture_Diagrams.md` — 13 sections, Mermaid diagrams, matches actual code
- [x] `docs/TECH_DEBT.md` — rewritten, current, honest
- [x] `docs/FINAL_SCORE.md` — rewritten, full 5-point progression
- [x] `docs/Release_Report.md` — this sprint's full report
- [x] `docs/Portfolio_Review.md` — persona review + final evaluation

## Product behavior

- [x] No product behavior changed this sprint (documentation/hygiene only, per the brief's explicit non-goal)
- [x] No public repository/use-case/Cubit API changed
- [x] No design-system token value changed

## Sign-off

All items above are checked against real command output and a manual
repository read performed this sprint — none are assumed. Outstanding,
known-and-documented gaps (localization/accessibility/responsiveness
breadth, datasource-level tests, Realtime, pagination, role awareness,
offline support) are tracked in `docs/TECH_DEBT.md` and are **not** blockers
for this release; they are scoped, future work, not overlooked defects.

**Release status: ready**, with the scope and caveats stated in
`docs/Portfolio_Review.md`.
