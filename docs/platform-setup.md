# Android and iOS platform setup

The tracked source is a Flutter application. Flutter's native runner folders can be generated with the stable Flutter SDK after cloning:

    flutter create --project-name near --platforms=android,ios .

This command generates Android Gradle and iOS Xcode runner projects for the Flutter SDK installed on the developer machine. Commit generated platform files after reviewing them in the target SDK version.

## Android

In android/app/src/main/AndroidManifest.xml, add foreground-only permissions inside the root manifest:

    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />

No background-location permission is needed. The app asks for permission only when the visitor taps Use my location. Ensure the application has internet access (the Flutter template normally includes the INTERNET permission).

## iOS

In ios/Runner/Info.plist, add this purpose string:

    <key>NSLocationWhenInUseUsageDescription</key>
    <string>NEAR uses your location only when you choose to find products and services near you.</string>

Do not add always/background location capabilities.

## Backend configuration

    flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLIC_ANON_KEY

Apply backend/supabase/migrations/0001_nearby_discovery.sql using a privileged migration connection. Never add a service-role key to Dart source, build arguments that are committed, CI logs, or mobile binaries.

## Release requirements

Before store submission: generate and review platform runners, configure application identifiers and signing, add privacy disclosures and support details, verify foreground location permission prompts on physical devices, test denied/restricted location paths, verify seller contact links, and run release builds on Android and iOS.
