# NEAR architecture

## Product boundary

NEAR's first release is anonymous discovery. A visitor can query published products and services without an account. Location is optional: without location permission the visitor can search across all published areas, including by locality name; with permission, the app requests nearby results.

Listing creation, moderation, subscriptions, payments, and seller identity verification are not part of this first mobile client. They must not be simulated with direct anonymous database writes.

## System shape

Flutter Android / iOS
- Discovery UI: query, type filter, explicit location consent
- Listing details and external seller contact
- Project contact screen
- Feature-first Dart layers: presentation, domain, data, and core
- Supabase public publishable key plus a constrained read-only RPC
- Postgres listings table with RLS and PostGIS geography index

## Mobile architecture

- Feature-first: discovery and project contact are isolated features.
- Repository boundary: UI depends on ListingRepository, not directly on PostgREST.
- Dependency injection: Riverpod provides repositories and location services.
- Configuration: Supabase URL and public publishable key are compile-time Dart defines.
- Failure states: unconfigured backend, empty results, location denial, and network failures have separate user-facing states.
- No account flow: there is no sign-in screen or user profile dependency in discovery.

## Geospatial search

The search_listings RPC accepts an optional latitude/longitude pair, bounded radius, text filter, type filter, and bounded result limit. It uses PostGIS ST_DWithin for radius filtering and a GiST index for the geography column. Without coordinates it returns the latest matching published listings across areas. Search output includes a locality and distance but does not expose raw listing coordinates.

The client requests device location only after the visitor taps Use my location. The first implementation requests foreground location only and does not retain coordinates in local storage.

## Security model

- RLS is enabled on public.listings.
- Anonymous and authenticated app roles receive no direct table privileges.
- The RPC is SECURITY DEFINER, has a fixed search_path, validates input ranges, filters only published and unexpired records, and returns a constrained projection.
- Public execution is read-only by design.
- Never ship a service-role key or database credential in the app.
- A seller submission service must validate content server-side, throttle by IP/device signals, apply bot protection, require moderation, and audit all state changes. Do not solve spam by opening unrestricted INSERT access.
- Contact details in a public listing are visible to every visitor. Collect and publish them only with the seller's explicit consent.

## Operations and scale path

For an initial deployment, use managed Supabase or a self-hosted Supabase stack with Postgres/PostGIS. Configure backups, database migrations, monitoring, API rate limits, and alerting before public launch. At larger scale, add a dedicated search API, caching, abuse scoring, content moderation, image object storage with upload limits, and observability without coupling those concerns to the Flutter UI.

## Project sale / licensing

The app's project enquiry screen and README direct purchase and licensing enquiries to https://www.instagram.com/amormagics/.
