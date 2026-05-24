# Quick Start Guide

## Setup

### 1. Install Dependencies
```bash
flutter pub get
flutter pub run build_runner build
```

### 2. Run App
```bash
flutter run
```

### 3. Login
- **Username**: `admin`
- **Password**: `admin123`

## Project Structure Quick Reference

| Path | Purpose |
|------|---------|
| `lib/config/` | Global configuration (theme, routing) |
| `lib/core/` | Core utilities (models, storage, exceptions) |
| `lib/features/` | Feature modules (auth, camera, player, etc.) |
| `lib/main.dart` | App entry point |

## Adding a New Camera

1. Tap **"Add Camera"** button
2. Fill in camera details:
   - **Name**: Display name
   - **IP Address**: Camera IP (optional)
   - **RTSP URL**: e.g., `rtsp://192.168.1.100:554/stream`
   - **Credentials**: Username/password (if required)
3. Enable/disable advanced options
4. Tap **"Add Camera"**

## Viewing a Stream

1. Go to **Dashboard** or **Cameras**
2. Tap on a camera card or the **View** button
3. Controls appear on tap:
   - Volume control (bottom left)
   - Screenshot button
   - Recording button
   - Fullscreen button (top right)

## Managing Cameras

- **Star icon**: Add/remove from favorites
- **Edit icon**: Modify camera settings
- **Delete**: Remove from list

## Settings

- **Theme**: Dark mode (default)
- **Quality**: Default video quality
- **Notifications**: Enable/disable alerts
- **Cache**: Clear cached data
- **Logout**: Sign out

## Key Features

### Dashboard
- Overview with online/offline stats
- Quick access to favorite cameras
- Recent cameras list

### Camera List
- Search by name or IP
- Filter by favorites
- Edit/delete cameras

### Player
- Low-latency RTSP playback
- Volume control
- Screenshot & recording
- Stream status indicator
- Fullscreen mode

### Settings
- Account information
- App preferences
- Cache management
- About & version

## Development Tips

### Edit a Camera
1. Camera List → Camera Card → Edit icon
2. Modify fields
3. Save changes

### Search Cameras
1. Camera List → Search field
2. Type camera name or IP
3. Results filter in real-time

### View Camera Status
- **Green**: Online (streaming)
- **Yellow**: Connecting or buffering
- **Red**: Offline or error

### Enable Biometric Login
- Login screen → Biometric button (if available)
- Fingerprint/Face ID authentication

## Testing

### Add Test Camera
```
Name: Test Camera 1
IP: 192.168.1.100
URL: rtsp://192.168.1.100:554/stream
```

### Quick Test
1. Add a camera
2. Go to Dashboard (should appear in stats)
3. View player (attempts connection)
4. Check status indicator

## Common Issues

### "RTSP URL must start with rtsp://"
- Ensure URL format is correct
- Example: `rtsp://192.168.1.100:554/stream`

### Camera shows "Offline"
- Check camera IP address
- Verify RTSP port (usually 554)
- Check network connectivity
- Verify credentials if required

### No Audio
- Audio not enabled in camera settings
- Disable and re-enable audio in camera config

### Poor Video Quality
- Check network bandwidth
- Try different quality setting
- Reduce camera bitrate
- Check for interference

## File Structure Reference

```
lib/
├── config/
│   ├── router/app_router.dart
│   └── theme/
│       ├── app_colors.dart
│       └── app_theme.dart
├── core/
│   ├── exceptions/app_exceptions.dart
│   ├── models/
│   │   ├── camera.dart
│   │   └── app_user.dart
│   └── storage/
│       ├── hive_service.dart
│       ├── secure_storage.dart
│       └── hive_adapters.dart
├── features/
│   ├── auth/
│   │   ├── data/auth_repository.dart
│   │   └── presentation/
│   │       ├── providers/auth_provider.dart
│   │       └── screens/
│   │           ├── splash_screen.dart
│   │           └── login_screen.dart
│   ├── camera/
│   │   ├── data/camera_repository.dart
│   │   └── presentation/
│   │       ├── providers/camera_provider.dart
│   │       ├── screens/
│   │       │   ├── camera_list_screen.dart
│   │       │   ├── add_camera_screen.dart
│   │       │   └── camera_config_screen.dart
│   │       └── widgets/camera_card.dart
│   ├── player/
│   │   ├── data/rtsp_player_service.dart
│   │   └── presentation/
│   │       └── screens/player_screen.dart
│   ├── dashboard/
│   │   └── presentation/
│   │       └── screens/dashboard_screen.dart
│   └── settings/
│       └── presentation/
│           └── screens/settings_screen.dart
└── main.dart
```

## Next Steps

1. **Customize Theme**: Edit `lib/config/theme/app_colors.dart`
2. **Add Backend**: Implement API repository
3. **Add Recording**: Integrate video_player
4. **Add PTZ**: Implement ONVIF protocol
5. **Deploy**: Build for iOS/Android

## Useful Commands

```bash
# Clean build
flutter clean
flutter pub get

# Code generation
flutter pub run build_runner build --delete-conflicting-outputs

# Run with specific device
flutter run -d <device_id>

# Debug print statements
flutter run --verbose

# Build APK
flutter build apk --release

# Build iOS
flutter build ios --release
```

## Resources

- [Flutter Docs](https://flutter.dev/docs)
- [Riverpod](https://riverpod.dev)
- [GoRouter](https://pub.dev/packages/go_router)
- [VLC Player Plugin](https://pub.dev/packages/flutter_vlc_player)
- [Material 3 Design](https://material.io/blog/material-3)
