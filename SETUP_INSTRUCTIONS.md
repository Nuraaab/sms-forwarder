# SMS Forwarder - Version Management Setup Instructions

## Overview
This app now includes version management that checks for updates from a backend API. If the backend version is newer than the app version, users will be blocked from using the app until they update.

## Backend Setup

### 1. Deploy Backend to Render

Follow the instructions in `backend/DEPLOYMENT.md` to:
- Set up MongoDB
- Deploy backend to Render
- Get your backend URL

### 2. Update Backend URL in Flutter App

1. Open `lib/services/version_service.dart`
2. Find this line:
   ```dart
   static const String baseUrl = 'https://your-backend-url.onrender.com';
   ```
3. Replace with your actual Render backend URL:
   ```dart
   static const String baseUrl = 'https://sms-forwarder-backend.onrender.com';
   ```

## How It Works

### Version Check Flow

1. **On App Startup**: 
   - App checks connectivity
   - Fetches version from backend API
   - Compares with app's static version (1.0.0)
   - If backend version > app version → Shows update screen and blocks app

2. **Periodic Checks**:
   - Every 10 minutes, app checks version again
   - If version becomes outdated, app is blocked immediately

3. **Update Screen**:
   - Full-screen blocking UI
   - Shows current and latest versions
   - "Update Now" button (you can customize to open app store)
   - "Check Again" button to retry

### Version Format

- Uses semantic versioning: `x.y.z` (e.g., `1.0.0`, `1.0.1`, `1.1.0`)
- Comparison is done numerically (1.0.1 > 1.0.0)

## Updating App Version

### To Force Users to Update:

1. **Update Backend Version**:
   ```bash
   curl -X POST https://your-backend-url.onrender.com/api/version \
     -H "Content-Type: application/json" \
     -d '{"version": "1.0.1"}'
   ```

2. **Update Flutter App Version**:
   - Update `pubspec.yaml`: `version: 1.0.1+1`
   - Update `lib/services/version_service.dart`: `static const String currentAppVersion = '1.0.1';`
   - Build and release new APK

### Example Workflow:

1. You release app version 1.0.0
2. You find a critical bug
3. You fix and release version 1.0.1
4. You update backend: `POST /api/version` with `{"version": "1.0.1"}`
5. Users with 1.0.0 will see update screen and be blocked
6. Users must update to 1.0.1 to continue using the app

## Testing

### Test Version Check:

1. Set backend version to 1.0.1:
   ```bash
   curl -X POST https://your-backend-url.onrender.com/api/version \
     -H "Content-Type: application/json" \
     -d '{"version": "1.0.1"}'
   ```

2. Run app (with version 1.0.0)
3. App should show update screen

### Test Periodic Check:

1. Start app (version matches backend)
2. Update backend version to higher version
3. Wait 10 minutes (or manually trigger check)
4. App should show update screen

## Customization

### Update App Store URLs

In `lib/screens/update_required_screen.dart`, update the `_openAppStore()` method:

```dart
void _openAppStore() {
  // For Android
  final androidUrl = 'https://play.google.com/store/apps/details?id=com.example.sms_forwarder_app';
  
  // For iOS
  final iosUrl = 'https://apps.apple.com/app/id123456789';
  
  // Use url_launcher package to open URLs
  // Add to pubspec.yaml: url_launcher: ^6.2.1
}
```

### Change Check Interval

In `lib/main.dart`, modify the timer duration:

```dart
_versionCheckTimer = Timer.periodic(
  const Duration(minutes: 10), // Change this value
  (timer) {
    if (mounted) {
      _checkVersion();
    }
  },
);
```

## Important Notes

- If backend is unreachable, app assumes it's up to date (doesn't block)
- Version check happens before app initialization
- App is completely blocked if outdated (no functionality available)
- Backend version must be higher than app version to trigger update

