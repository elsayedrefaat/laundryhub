# ADR-001: Font Strategy — Bundled Variable Fonts

## Status

Accepted (supersedes the `google_fonts` approach used in the first draft of `AppTypography`).

## Context

`AppTypography` (design system, typography layer) is built on two font families taken directly from the Figma file's text style tokens: **Nunito** for English/LTR content and **Cairo** for Arabic/RTL content. The app needs a way to ship both non-system families with the app.

Two broad approaches are available in the Flutter ecosystem:

1. Fetch font files at runtime via the `google_fonts` package.
2. Bundle font files as local assets declared in `pubspec.yaml`.

The first implementation of `AppTypography` used `google_fonts`, since it required no font binaries to be sourced and worked immediately. The project requirement is for the app to work **fully offline** with identical typography from first launch, which `google_fonts`' runtime-fetch model does not guarantee.

## Decision

Bundle Nunito and Cairo as local **variable font** assets under `assets/fonts/`, declared in `pubspec.yaml`, and remove the `google_fonts` runtime dependency entirely.

- Each family ships as a single variable font file — `Nunito[wght].ttf` and `Cairo[wght,slnt].ttf` — sourced from the official, OFL-1.1-licensed [google/fonts](https://github.com/google/fonts) repository. Each file covers its whole weight (and, for Cairo, slant) range, so no per-weight duplicate files are needed; Flutter/Skia resolves the requested `FontWeight` against the font's `wght` axis automatically.
- Each family's `OFL.txt` license file is kept alongside its font asset for attribution/redistribution compliance.
- `AppTypography`'s public API — the class itself, the `english()` / `arabic()` / `forLocale()` factories, and all 14 named `TextStyle` fields — was kept unchanged. Only the internal style-building implementation changed, from `GoogleFonts.nunito(...)` calls to `TextStyle(fontFamily: 'Nunito', ...)`. No call site outside this one file needed to change.

## Alternatives Considered

1. **`google_fonts` package (runtime fetch + cache).** Rejected as the long-term approach. It performs a network request the first time a given style/weight is rendered on a fresh install (or in CI/emulator environments without cached fonts), which:
   - breaks the "must work fully offline" requirement,
   - introduces a runtime failure mode (slow/no network → a visible fallback-font flash until the real font loads),
   - adds an indirect third-party runtime dependency (Google's font-serving CDN) that isn't needed once the exact fonts are known ahead of time.
   It remains a reasonable *prototyping* choice — which is why it was used for the first version of `AppTypography` — but not for a production, offline-first app.

2. **Bundling one static `.ttf` per weight** (e.g. `Nunito-Regular.ttf`, `Nunito-Medium.ttf`, `Nunito-SemiBold.ttf`, `Nunito-Bold.ttf`, and the Cairo equivalents). Rejected in favor of the variable font. Would require 4 files per family (8 total) to cover the weights `AppTypography` uses (400/500/600/700), inflating both app size and the `pubspec.yaml` font declaration, for no visual benefit — Flutter fully supports variable fonts as a single asset.

3. **Self-hosting a font server / CDN.** Rejected as unnecessary infrastructure for two well-known, freely-licensed font families. It would add a network dependency and an operational surface (a server to run and maintain) with no upside over bundling the files directly in the app.

## Future Implications

- Typography now works fully offline from first launch, with zero network calls for font rendering.
- Adding a new weight already covered by the variable font's axes (e.g. ExtraBold, `w800`) requires no asset changes — just reference the new `FontWeight` in `AppTypography`.
- If a new script/family is ever needed (e.g. for a future locale), it should be sourced and bundled the same way: an OFL- or Apache-licensed variable font under `assets/fonts/<family>/`, with its license file kept alongside it.
- App binary size grows by the two font files (~280 KB Nunito + ~600 KB Cairo). This is an accepted, one-time trade-off for offline reliability.
- License compliance is satisfied by keeping each family's `OFL.txt` alongside its font asset in the repository.
