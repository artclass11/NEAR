# NEAR

**Find products and services around you. No account required.**

NEAR is a minimal, privacy-conscious local discovery app for Android and iOS. People can search nearby products and services, filter results, inspect listing details, and contact providers without signing in.

## Product principles

- **Browse without login:** discovery is public and does not require an account.
- **Location with consent:** location is requested only when the user asks to search nearby. Manual area search remains possible.
- **Privacy by design:** precise device coordinates are used for the search request and are not persisted by the app. Public search returns approximate distance, not sellers' raw coordinates.
- **Safe publishing:** public browsing is separate from listing submission and moderation. Never grant unrestricted anonymous database writes.
- **Simple, accessible UI:** a fast search-first experience with clear product/service filters and useful empty/error states.
- **One codebase:** Flutter / Dart for Android and iOS.

## Current implementation

This repository is being bootstrapped with a feature-first Flutter architecture, a Supabase/Postgres + PostGIS search adapter, a public read-only search RPC, security migration, and CI checks.

Backend configuration is supplied at build time:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLIC_ANON_KEY
```

The publishable key is a public client key, not a secret. Database permissions and RPC security are the security boundary. Do not put service-role keys, database passwords, or other privileged credentials in the mobile app.

Apply the SQL migration in `backend/supabase/migrations/` to a Supabase project with PostGIS enabled. A self-hosted Supabase stack is also supported. Without backend configuration, the app starts in an explicit setup state and does not invent nearby listings.

## Development

Prerequisites: Flutter stable SDK and Dart bundled with Flutter.

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Generate platform runner projects when setting up a fresh checkout:

```bash
flutter create --project-name near --platforms=android,ios .
```

Then run on an attached device or simulator:

```bash
flutter run
```

Android and iOS location permission declarations are documented in `docs/platform-setup.md`.

## Listing workflow and abuse prevention

NEAR's first milestone is anonymous discovery. The database migration exposes published listings through a constrained, rate-limitable search RPC and does not grant anonymous INSERT, UPDATE, or DELETE access. A future seller submission endpoint must be server-side, validate payloads, apply rate limits and bot protection, and queue submissions for moderation before publication.

## Project enquiries

Interested in buying or licensing the NEAR project?

**Instagram:** https://www.instagram.com/amormagics/

## Architecture

See [docs/architecture.md](docs/architecture.md) and [docs/platform-setup.md](docs/platform-setup.md).

## License

MIT. See [LICENSE](LICENSE).
