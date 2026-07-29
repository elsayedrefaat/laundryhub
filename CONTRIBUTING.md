# Contributing

This is primarily a portfolio/reference project, but it's built to a real
production bar and contributions that keep it that way are welcome.

> **License note.** This repository is published under a proprietary,
> all-rights-reserved license (see [`LICENSE`](LICENSE)), not an open
> source license. By opening a pull request, you agree that your
> contribution may be reviewed, adapted, and incorporated into the project
> under that same license. If that's not something you're comfortable
> with, opening an issue with feedback instead is just as welcome.

## Local setup

```bash
flutter pub get
cp .env.EXAMPLE .env      # fill in your own Supabase project's values
flutter run
```

See the README's [Getting started](README.md#getting-started) section for
the full Supabase setup (migrations, seed data, Edge Functions).

## Before opening a PR

Run the full quality gate locally — this is exactly what every sprint in
`docs/` was verified against, and what CI (if configured) will run:

```bash
flutter clean
flutter pub get
dart format .
flutter analyze
flutter test
```

All four must be clean: no formatting diffs, zero analyzer issues, zero
failing tests.

## Guidelines

- **Preserve the architecture.** Clean Architecture (`data` → `domain` →
  `presentation`) and feature-first modules (`lib/features/<name>/`) are
  load-bearing conventions, not suggestions — see
  `docs/Architecture_Diagrams.md` before restructuring anything.
- **Use the design system.** Colors, typography, spacing, and radius all
  come from `lib/design_system/` tokens (`AppColors`/`context.colors`,
  `AppTypography`, `AppSpacing`, `AppRadius`) — no hardcoded values in
  screens or widgets.
- **Localize new strings.** Every user-facing string goes through
  `AppLocalizations` (`context.l10n.t('key')`) with both an `en` and an
  `ar` entry — `test/core/localization/app_localizations_test.dart` fails
  the build if a key is missing a translation.
- **Keep errors user-safe.** Repositories convert exceptions to `Failure`s
  via the shared `SupabaseFailureMapper` mixin — `Failure.message` must
  always be safe to render directly to a user.
- **Test what you touch.** New repository/use-case logic gets a test
  mocking the layer below it (see
  `test/features/create_order/data/repositories/` for the current
  reference pattern); new Cubit behavior gets a `bloc_test`.
- **Small, focused commits.** Prefer a commit per logical change over one
  large diff — it's much easier to review and to bisect later.

## Reporting issues

Open a GitHub issue using the **Bug report** or **Feature request** template
(`.github/ISSUE_TEMPLATE/`) with the app version, platform
(Android/iOS/web/desktop), and reproduction steps. If it's a visual bug, a
screenshot helps a lot.

## Discussions

For open-ended questions, architecture questions, or "how would you
approach X" conversations that aren't a specific bug or feature request,
please use **[GitHub Discussions](../../discussions)** instead of an issue
— it keeps the issue tracker focused on actionable, scoped work.
