# Build Setup & Code Generation

## Prerequisites

Ensure Flutter is updated:
```bash
flutter upgrade
```

## Code Generation

This project uses code generation for several features. You MUST run code generation before first run.

### 1. Generate Freezed Models

Freezed generates immutable models with copy methods:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This generates:
- `lib/core/models/camera.freezed.dart`
- `lib/core/models/camera.g.dart`
- `lib/core/models/app_user.freezed.dart`
- `lib/core/models/app_user.g.dart`

### 2. Watch Mode (During Development)

For automatic regeneration during development:

```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

Press `Ctrl+C` to stop watching.

## First Run Checklist

```bash
# 1. Clean everything
flutter clean

# 2. Install dependencies
flutter pub get

# 3. Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# 4. Run app
flutter run
```

## Troubleshooting Code Generation

### Error: "Could not generate build for target X"

**Solution**: Delete generated files and rebuild
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Error: "Part file X not found"

**Solution**: This file should be auto-generated. Rebuild:
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Import issues after generation

**Solution**: Restart IDE and rebuild:
```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

## What Gets Generated

### From Freezed
- Immutable classes
- Copy methods
- Equality operators
- toString methods
- Factory constructors

Example:
```dart
// Before (what you write)
@freezed
class Camera with _$Camera {
  const factory Camera({...}) = _Camera;
  factory Camera.fromJson(...) => _$CameraFromJson(json);
}

// After (generated)
// camera.freezed.dart - Freezed immutable implementation
// camera.g.dart - JSON serialization
```

### From json_serializable
- `fromJson` factory constructors
- `toJson` methods
- JSON serialization logic

### From Riverpod
- Providers are NOT generated but use code generation annotations

## Platform-Specific Setup

### macOS/iOS
```bash
cd ios
pod install
cd ..
```

### Android
```bash
# Android automatically downloads dependencies
# Just run normally
flutter run
```

## Environment Files

Create `.env` file for development:
```
CAMERA_RTSP_URL=rtsp://192.168.1.100:554/stream
DEBUG_MODE=true
```

Load in main.dart if needed:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load();
  // ...
}
```

## Git Ignore

The following are auto-generated and should not be committed:

```
# Generated files
**/*.g.dart
**/*.freezed.dart
**/*.config.dart
**/*.gr.dart

# Build directories
.dart_tool/
build/
ios/Pods/

# IDE
.idea/
.vscode/settings.json
*.iml
```

## Dependencies Versions

Critical versions (as of Flutter 3.13+):

```yaml
# State Management
flutter_riverpod: ^2.4.0
riverpod_annotation: ^2.3.0

# Code Generation
freezed: ^2.4.1
freezed_annotation: ^2.4.1
json_serializable: ^6.7.0
build_runner: ^2.4.0

# UI
flutter_animate: ^4.2.0
material_design_icons_flutter: latest

# Video
flutter_vlc_player: ^7.5.0

# Storage
hive: ^2.2.3
hive_flutter: ^1.1.0

# Security
flutter_secure_storage: ^9.0.0
local_auth: ^2.1.0

# Routing
go_router: ^13.2.0
```

## Monorepo Support

If using in monorepo, ensure pubspec.yaml paths are correct:

```yaml
dependencies:
  my_app:
    path: ./packages/my_app
```

## CI/CD Setup

### GitHub Actions Example

```yaml
name: Build

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: 3.13.0
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Generate code
        run: flutter pub run build_runner build --delete-conflicting-outputs
      
      - name: Run tests
        run: flutter test
      
      - name: Build APK
        run: flutter build apk --release
```

## Debugging Code Generation

Add verbose flag:
```bash
flutter pub run build_runner build -v
```

Check generated files:
```bash
find . -name "*.freezed.dart" -o -name "*.g.dart"
```

## Performance Tips

### Speed up builds
- Use `--delete-conflicting-outputs` only once
- In watch mode, changes trigger incremental generation
- Generate in watch mode during development

### Reduce app size
- Don't depend on unnecessary packages
- Use tree-shaking for unused code
- Remove debug symbols in release builds:
```bash
flutter build apk --release --split-per-abi
```

## Next Steps After Setup

1. ✅ Code generation complete
2. ✅ Dependencies installed
3. ✅ App builds successfully
4. Run: `flutter run`
5. Login with `admin` / `admin123`
6. Add your first camera
7. Start monitoring!
