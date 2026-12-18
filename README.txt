AURA WEAR - FLUTTER STARTER DEMO

This is a real Flutter/Dart project based on the supplied Stitch screen concepts.
It currently includes interactive local-demo flows:
- Customer: browse products, product detail, add to bag, checkout with COD, order list, custom stitching request form
- Admin: dashboard, add products, inventory list, view orders, update order status, assign tailor
- Tailor: view assigned orders and update stitching status
- Role switching is available from the top bar for demonstration.

IMPORTANT LIMITATION:
This starter uses in-memory demo data. Products and orders are NOT yet saved to Firebase or shared between phones. Custom stitching requests currently show a local demo confirmation. Add Firebase configuration and database/storage code before claiming live multi-device backend functionality.

HOW TO RUN ON WINDOWS:
1. Extract the ZIP.
2. Open the extracted aura_wear_flutter folder in VS Code (File > Open Folder).
3. Open Terminal > New Terminal.
4. Run: flutter pub get
5. Connect Android phone with USB debugging enabled, or start an Android emulator.
6. Run: flutter devices
7. Run: flutter run
8. To make APK: flutter build apk --release
9. APK location: build\app\outputs\flutter-apk\app-release.apk

If Flutter reports Android licenses missing, run: flutter doctor --android-licenses
If Android toolchain is missing, install Android Studio and its Android SDK tools.
