# Gallery App

A live collaborative Flutter gallery app backed by **Cloudinary** (image hosting) and **Cloud Firestore** (real-time metadata sync), with **Firebase Anonymous Auth** for per-device ownership.

## Features
- **First-launch username** persisted locally via `shared_preferences`.
- **Upload from Gallery or Camera** (`image_picker`) with a reference name.
- **Cloudinary unsigned upload** via multipart `POST` (`http`).
- **Real-time gallery grid** powered by Cloud Firestore `.snapshots()` (`StreamBuilder`) and `cached_network_image`.
- **Live upload alerts**: shows a floating `SnackBar` with a **VIEW** action when another user uploads an image.
- **Owner-only edit/delete**: long-press any image you uploaded to rename or delete it.

## Tech Stack
- **Flutter** (Material 3)
- **State Management**: `provider` (`ChangeNotifier`, `MultiProvider`) + Firestore `Stream`s
- **Backend / Services**:
  - Firebase Core, Firebase Auth (Anonymous), Cloud Firestore
  - Cloudinary Unsigned Upload REST API

## Project Structure
```text
lib/
├── core/
│   └── constants.dart          # Cloudinary config & theme color
├── models/
│   └── image_item.dart         # Firestore document model
├── providers/
│   ├── auth_provider.dart      # Anonymous auth + local username
│   └── gallery_provider.dart   # Image picking, upload, rename, delete
├── screens/
│   ├── username_screen.dart    # First-launch username prompt
│   ├── home_shell.dart         # Bottom navigation + live upload alerts
│   ├── upload_screen.dart      # Gallery/camera picker & upload preview
│   └── gallery_screen.dart     # Real-time 2-column image grid
├── services/
│   ├── cloudinary_service.dart # Multipart upload to Cloudinary
│   └── firestore_service.dart  # Firestore CRUD & snapshot streams
├── firebase_options.dart       # FlutterFire generated config
└── main.dart                   # App entry point & AuthGate
```

## Setup

1. **Clone the repository**
   ```bash
   git clone <YOUR_REPO_URL>
   cd gallery_app
   flutter pub get
   ```

2. **Configure Firebase**
   - Create a Firebase project and enable **Anonymous Authentication** and **Cloud Firestore**.
   - Run `flutterfire configure` to generate `lib/firebase_options.dart`, `android/app/google-services.json`, and `ios/Runner/GoogleService-Info.plist`.

3. **Configure Cloudinary**
   - In your Cloudinary Dashboard, go to **Settings > Upload > Add upload preset** and set **Signing mode** to **Unsigned**.
   - Update `lib/core/constants.dart`:
     ```dart
     const String cloudinaryCloudName = 'YOUR_CLOUD_NAME';
     const String cloudinaryUploadPreset = 'YOUR_UNSIGNED_PRESET';
     ```
   > **Note:** If demo credentials are present in `constants.dart`, they are provided for demo/testing purposes only—replace them with your own for production use.

4. **iOS Permissions (if running on iOS)**
   - Add `NSPhotoLibraryUsageDescription` and `NSCameraUsageDescription` to `ios/Runner/Info.plist`.

5. **Run the app**
   ```bash
   flutter run
   ```

## License
This project is open-source under the [MIT License](LICENSE).
