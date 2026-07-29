# ADR-002: App Icon Generation — `flutter_launcher_icons`

## Status

Accepted.

## Context

The user supplied a single source app-icon image (a laundry droplet mark on
a blue rounded-square background) and asked for it to become the app's
launcher icon. The project has platform scaffolding for Android, iOS, web,
and Windows (`flutter create`'s default targets), each of which expects
the icon pre-rendered at many different fixed sizes and, for Android, in a
specific `mipmap-<density>/ic_launcher.png` layout; for iOS, a
`Contents.json`-indexed `.appiconset`; for web, a manifest-referenced set
plus "maskable" variants; for Windows, a multi-resolution `.ico`.

Two approaches were available:

1. Manually resize the source PNG to every required dimension (15+ for
   iOS alone) and hand-place each file in its platform-specific location.
2. Use a purpose-built code-generation dev-tool that reads one source
   image and pubspec config, and writes every platform's icon set.

## Decision

Added `flutter_launcher_icons` as a **dev dependency** (`dev_dependencies`
only — it is a build-time tool, not shipped in the app binary) and
configured it in `pubspec.yaml` to regenerate Android, iOS, web, and
Windows icons from `assets/icon/app_icon.png`.

The source image already has its own background/shape baked in (rounded
square, gradient), so it's used as a standard (non-adaptive) icon — no
`adaptive_icon_foreground`/`adaptive_icon_background` split was
configured, matching the project's existing (pre-change) Android setup,
which had no adaptive-icon XML either.

## Alternatives Considered

1. **Manual per-platform resizing** (no new dependency). Rejected: no
   image-manipulation tooling (ImageMagick, Python+Pillow) is available in
   this environment, and hand-authoring iOS's `Contents.json` + 15 exact
   pixel sizes, Android's 5 mipmap densities, and a multi-frame Windows
   `.ico` by script is high-effort and error-prone for a solved problem.
2. **A different generator package** (e.g. `icons_launcher`). Not chosen:
   `flutter_launcher_icons` is the long-standing, most widely adopted tool
   for this exact task on pub.dev, actively maintained, and directly
   supports every platform this project scaffolds (Android/iOS/web/
   Windows) from one config block.

## Future Implications

- Regenerating icons after a design change is `dart run
  flutter_launcher_icons` after replacing `assets/icon/app_icon.png` — no
  manual per-platform work.
- The dependency only runs at build/dev time via its own CLI entry point;
  it adds nothing to the shipped app's dependency graph or runtime
  behavior, so it carries none of the risk a runtime package addition
  would.
- If Android adaptive icons (a distinct foreground layer over a
  system-tintable background) are wanted later, that requires sourcing a
  separate transparent-background foreground asset and adding
  `adaptive_icon_background`/`adaptive_icon_foreground` to the existing
  config block — not a new architectural decision, just a config change.
