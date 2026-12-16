#!/bin/bash
set -e

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter was not found. Install/enable Flutter first."
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$(mktemp -d)"

mkdir -p "$BACKUP_DIR/android/app/src/main/kotlin/appinventor/ai_jaimalva/Nuskin2"
cp "$ROOT_DIR/lib/main.dart" "$BACKUP_DIR/main.dart"
cp "$ROOT_DIR/pubspec.yaml" "$BACKUP_DIR/pubspec.yaml"
cp "$ROOT_DIR/android/app/build.gradle.kts" "$BACKUP_DIR/app-build.gradle.kts"
cp "$ROOT_DIR/android/settings.gradle.kts" "$BACKUP_DIR/settings.gradle.kts"
cp "$ROOT_DIR/android/app/src/main/AndroidManifest.xml" "$BACKUP_DIR/AndroidManifest.xml"
cp "$ROOT_DIR/android/app/src/main/kotlin/appinventor/ai_jaimalva/Nuskin2/MainActivity.kt" "$BACKUP_DIR/MainActivity.kt"

cd "$ROOT_DIR"
flutter create . --platforms=android --org appinventor.ai_jaimalva

cp "$BACKUP_DIR/main.dart" "$ROOT_DIR/lib/main.dart"
cp "$BACKUP_DIR/pubspec.yaml" "$ROOT_DIR/pubspec.yaml"
cp "$BACKUP_DIR/app-build.gradle.kts" "$ROOT_DIR/android/app/build.gradle.kts"
cp "$BACKUP_DIR/settings.gradle.kts" "$ROOT_DIR/android/settings.gradle.kts"
cp "$BACKUP_DIR/AndroidManifest.xml" "$ROOT_DIR/android/app/src/main/AndroidManifest.xml"

rm -rf "$ROOT_DIR/android/app/src/main/kotlin/appinventor/ai_jaimalva/fuel_cost_calculator"
mkdir -p "$ROOT_DIR/android/app/src/main/kotlin/appinventor/ai_jaimalva/Nuskin2"
cp "$BACKUP_DIR/MainActivity.kt" "$ROOT_DIR/android/app/src/main/kotlin/appinventor/ai_jaimalva/Nuskin2/MainActivity.kt"

flutter pub get
rm -rf "$BACKUP_DIR"

echo ""
echo "Setup complete."
echo "Package: appinventor.ai_jaimalva.Nuskin2"
echo "Run: flutter run"
