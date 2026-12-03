# Install NEAR on iPhone and iPad

## Current iOS build status

NEAR's iOS target is built and checked by GitHub Actions. The automated build is currently **unsigned** and is intended for developer validation only. An unsigned CI artifact is not a normal installable iPhone download.

## Public beta installation

The supported public beta path is TestFlight:

1. Enrol the project owner in the Apple Developer Program.
2. Create the NEAR app record in App Store Connect using bundle identifier `com.artclassstudio.near`.
3. Configure signing certificates, an App Store provisioning profile, and an App Store Connect API key.
4. Configure the CI secrets in GitHub Actions. Keep all private key and certificate material in GitHub Secrets; never commit it.
5. Use a signed release workflow to upload the IPA to App Store Connect.
6. Enable a TestFlight public link in App Store Connect and add that verified URL to the repository homepage.

Apple's distribution workflow requires a valid signing/distribution setup and App Store Connect app record before TestFlight or App Store distribution. See [Apple's distribution guide](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases/) and [TestFlight](https://developer.apple.com/testflight/).

## Developer build artifact

The daily workflow publishes an unsigned iOS developer artifact for seven days under its GitHub Actions run. It is not a direct install link for ordinary iPhone users and will not install through Safari or Files.

[Open daily iOS build workflow](https://github.com/artclass11/NEAR/actions/workflows/daily-health.yml)

Do not describe the unsigned artifact as an iPhone installer. The public install button should point to TestFlight only after a real public TestFlight link has been created and verified.
