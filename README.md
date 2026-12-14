# Gulabi Drive

A small offline Flutter 3D courier game set in a fictional Rajasthani neighbourhood. Explore freely or race the clock in a yellow and green auto. The renderer projects procedural geometry onto Flutter Canvas. No server or network connection is needed.

## Play

Hold GO while steering with the left and right arrows. REV brakes and then reverses. BOOST recharges as you drive. Follow the compass and mint gates to complete eight deliveries within 90 seconds. Each delivery earns 80 in-game rupees. Traffic collisions slow you down and cost two seconds in Timed Run. Free Ride has no deadline. Toggle night mode and camera distance mid-drive.

## Development

Use Flutter 3.35.7 with the Android SDK or Xcode. From the repository root run

    flutter pub get
    flutter run

Build Android with flutter build apk --release. For iOS open ios/Runner.xcworkspace on macOS, set the Runner signing team and a unique bundle identifier, then run flutter build ipa. Configure your own signing credentials before distribution.

The separately provided ARM64 test APK was built from lib/main.dart using the Flutter AOT compiler and packaged manually with Android build tools, a FlutterActivity launcher and a temporary test key. A local Gradle build uses the normal generated Flutter host and its own signing key.

This is an arcade prototype with a compact road grid. Scores reset on app restart. The painter uses face depth sorting, so some objects can overlap during sharp turns. Physical Android and iOS device testing remains pending.

## 1.1 • Bazaar update

Tap EXIT and walk to a blue dot. GET CAR, GET BIKE or GET AUTO selects the nearest parked ride within 3.3 metres. Hold WALK and RUN together to sprint. The starting car is ahead on the right and the bike is on the left. Parked rides stay where you leave them for the current session.

Gold dots mark food stalls. Approach a stall to buy chai (Rs 10 for 30 seconds of faster sprinting) or a thali (Rs 20 for 45 seconds and a boost refill). Start with Rs 40. Pedestrians are decorative. A traffic collision triggers a police car that follows your trail for 14 seconds. Further collisions raise the level up to three stars. If caught, you stop and pay up to Rs 25 per star from your in-game wallet.
