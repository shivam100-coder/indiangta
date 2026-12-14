# Gulabi Drive

A small offline Flutter 3D courier game set in a fictional Rajasthani neighbourhood. Explore freely or race the clock in a yellow and green auto. The renderer projects procedural meshes onto Flutter Canvas. No external art or server required.

## Run
With Flutter 3.35.7 and the appropriate platform SDK installed, run the following from the project root if platform folders are absent.

    flutter create --platforms=android,ios --org in.novacraft --project-name gulabi_drive --no-pub .
    rm -f test/widget_test.dart
    flutter pub get
    flutter run

Use flutter build apk --release for Android. For iOS use macOS with Xcode, set your team and unique bundle identifier in Runner, then run flutter build ipa. Use your own signing keys for distribution.

Progress lasts for the current session. This is a prototype with arcade handling and a compact street grid.
