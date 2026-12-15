# iOS Firebase Analytics `fetchSBT` crash

The crash `-[APMMeasurement fetchSBT]: unrecognized selector sent to instance` occurs inside the native Firebase Analytics worker. Dart exception handlers cannot recover this Objective-C exception.

The local SPM lockfiles resolve Firebase and GoogleAppMeasurement to 12.19.0. Runner previously had no `-ObjC` linker flag. Firebase's maintainers reproduced this exact failure without that flag and documented adding it as a workaround. They also reported a library fix in 12.19.2:

- [Firebase issue 16634 and maintainer explanation](https://github.com/firebase/firebase-ios-sdk/issues/16634)
- [Firebase installation requirements for transitively linked Analytics](https://firebase.google.com/docs/ios/installation-methods#google_analytics)

## Applied configuration change

- Runner **Debug**, **Profile**, **Release** now explicitly set `OTHER_LDFLAGS = $(inherited) -ObjC`.
- Removed optional CocoaPods includes from `ios/Flutter/Debug.xcconfig` and `Release.xcconfig`.
- Removed the empty Pods project group. The Flutter-generated SPM package remains the app's plugin dependency.
- Package versions, signing, app IDs and Analytics behavior are unchanged.

The project plist was parsed and all three Runner configurations were checked for both `$(inherited)` and `-ObjC`. The app has not been built or launched by the agent.

For the next developer-run check, open `ios/Runner.xcworkspace`, use **Product → Clean Build Folder**, then rebuild/install the native app. Hot reload/restart cannot apply linker settings. If updating packages instead, use Xcode's package resolver with compatible fixed Firebase/GoogleAppMeasurement releases; do not edit lockfile revision hashes manually.
