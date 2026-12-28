# Contributing to soco

This document is a short entry point for pull requests and issues. Detailed project conventions live in the linked files below so nothing drifts out of sync.

## Before You Start

- Read [README.md](README.md) for stack overview and local setup.
- Read [AGENTS.md](AGENTS.md) for architecture rules, layer boundaries, domain invariants, security requirements, and versioning rules (applies to both humans and AI coding agents).
- Read [DESIGN.md](DESIGN.md) before making UI or styling changes.
- Check `.agents/skills/` for focused checklists when working on features, database migrations, sync logic, verification, or security audits.

## Branches & Commits

- Create a feature branch off `main` (never commit directly to `main`).
- Use [Conventional Commits](https://www.conventionalcommits.org/) prefixes (e.g., `feat(beans): ...`, `fix(ui): ...`, `refactor(recipes): ...`, `docs: ...`).
- Do **not** manually edit `version:` in `pubspec.yaml`, `.release-please-manifest.json`, or `CHANGELOG.md` in feature PRs.
- Never commit secrets (`env.json`, `.env`, keystores, certificates) or reference a Supabase `service_role` key in client code.

## Releases & Versioning

- Merges to `main` trigger `release-please` (`.github/workflows/release.yml`), which opens or updates a single rolling **Release PR** updating `pubspec.yaml`, `.release-please-manifest.json`, and `CHANGELOG.md`.
- While in `0.x.x` (`bump-minor-pre-major: true`), `feat` and breaking changes bump **minor**; `fix` and `perf` bump **patch**.
- Do not edit or merge the Release PR unless you are a maintainer. When a maintainer merges it, the `vX.Y.Z` tag and GitHub Release are created automatically.

## Local Verification

Every pull request runs `.github/workflows/verify.yml`. Run the same checks locally before opening or updating a PR:

```bash
# If you changed Drift, Riverpod, Freezed, or JSON annotations:
dart run build_runner build --delete-conflicting-outputs

dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release
```

Do not hand-edit generated `*.g.dart` or `*.freezed.dart` files.

## Issues & Pull Requests

- Keep PRs focused on one logical change.
- For bugs, include steps to reproduce, platform (Android, iOS, Web, or Linux), and expected vs. actual behavior.
- For larger features or schema changes, open an issue first to align on scope and design.
- In PR descriptions, summarize what changed and list which local checks you ran.
