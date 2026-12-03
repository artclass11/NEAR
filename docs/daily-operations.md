# Daily operations

NEAR runs an automated health and improvement workflow every day at 03:17 UTC, and can also be started manually.

## Daily checks

1. Resolve and refresh dependencies within the version constraints in `pubspec.yaml`.
2. Apply Dart's safe automated fixes and format application/test code.
3. Run Flutter static analysis and unit/widget tests.
4. Test the same maintenance candidate on both Android and iOS runners.
5. Build an Android debug APK and an unsigned iOS developer artifact.
6. Retry each native build once after a clean rebuild if its first attempt fails.
7. When all validation passes, open or update one pull request with the source fixes and dependency lockfile.
8. When a job fails, create or update a single open health issue with the failed workflow link.

## Self-healing boundaries

The automation only applies deterministic Dart fixes, formatting, compatible dependency updates, and clean-build recovery. It does not rewrite business logic, bypass security checks, disable tests, or merge its own changes. Tested changes are proposed in a pull request so a maintainer can review the diff.

## Outputs

- Android APK: temporary GitHub Actions artifact, retained for seven days.
- iOS app bundle: unsigned developer artifact, retained for seven days; not installable by ordinary iPhone users.
- Safe source/dependency updates: one maintenance pull request after both platform validations pass.
- Failure tracking: one deduplicated open GitHub issue.

## Workflow

[Daily Health, Self-Heal & Improvement](../.github/workflows/daily-health.yml)
