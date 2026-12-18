# Android build warning audit

Checked on 2026-12-17. App version: 1.0.14+14.

## Current toolchain

- Flutter 3.44.4 / Dart 3.12.2 (installed SDK).
- Gradle 8.14.3, Android Gradle Plugin 8.11.1, Kotlin Gradle Plugin 2.2.20.
- The app now uses `kotlin.compilerOptions` instead of deprecated
  `android.kotlinOptions`, preserving JVM 11 for both Java and Kotlin.
- `android.builtInKotlin=false` and `android.newDsl=false` remain intentional.

## Dependency cleanup

Removed unused, discontinued `flutter_markdown` and `intl_utils`. Localization
uses Easy Localization; no imports or generator configuration required either
removed package. Their unused transitive `markdown` dependency was also removed.

Resolved Firebase patch versions: core 4.15.2, analytics 12.6.1, remote config
6.7.1. These retain the current Firebase major versions. Their Android scripts
still conditionally apply KGP when AGP is below 9 or built-in Kotlin is disabled.

Updated shared_preferences to 2.5.6, resolving shared_preferences_android 2.5.4.
Its Android script no longer explicitly applies KGP and uses compilerOptions.
The resolver retained a compatible JNI dependency set; no overrides were added.

## Remaining migration

Full built-in Kotlin enablement requires Flutter 3.47 or later and AGP 9 or
later according to the [Flutter migration guide](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers).
Do not enable it on the installed Flutter 3.44.4 SDK.

When upgrading the SDK, select an AGP/Gradle/JDK combination from the official
compatibility table, check all resolved plugins, remove the app's explicit KGP
application, then enable built-in Kotlin. Review the Android DSL migration
separately. Actual Android compilation and device verification will be needed
before declaring that migration complete; neither was performed in this audit.

## Other messages

- Material icon tree-shaking is successful size optimization, not a warning.
- Newer packages outside current constraints are upgrade notices, not failures.
- The supplied Java source/target 8 and deprecated API messages do not name a
  Gradle task or source file. The app targets Java/Kotlin 11, so changing the
  app's target alone would not resolve dependency compilation warnings.
  Identify the emitting plugin in a task-labelled build log before changing it.
  No global warning suppression or third-party cache patches were applied.

## Validation

Dependency resolution succeeded with no discontinued-package notice.
`dart analyze lib test` reported no issues. `git diff --check` passed.
No app launch, build, emulator, or runtime tests were performed. Static Dart
analysis does not validate Kotlin DSL configuration or native plugin behavior.
