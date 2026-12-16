# Fuel Cost Calculator

Android application ID / namespace:
`appinventor.ai_jaimalva.Nuskin2`

## Features
- Trip fuel cost calculator
- Fuel required calculation
- Cost per passenger
- Two-vehicle fuel-cost comparison
- About/privacy information screen
- No login, database, or internet required for calculator functions

## First setup
Because the generated archive does not include the binary Gradle wrapper JAR, run this once on your Mac from the project folder:

```bash
flutter create . --platforms=android
```

Then verify that the package values remain:

- `android/app/build.gradle.kts`: `namespace` and `applicationId` = `appinventor.ai_jaimalva.Nuskin2`
- `MainActivity.kt`: package = `appinventor.ai_jaimalva.Nuskin2`

The provided source files already contain those values. If your Flutter version rewrites Android scaffold files, restore them from this archive.

## Run
```bash
flutter pub get
flutter run
```

## Build Play Store AAB
Before publishing, configure your release keystore instead of the current debug signing configuration.

```bash
flutter clean
flutter pub get
flutter build appbundle --release
```

AAB output:
`build/app/outputs/bundle/release/app-release.aab`
