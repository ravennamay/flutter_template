# CameraMonitor - Professional IP Camera Monitoring App

## Architecture Overview

This is an enterprise-grade IP camera monitoring application built with **Clean Architecture**, **MVVM**, and **Repository Pattern** for maximum scalability, testability, and maintainability.

### Project Structure

```
lib/
├── config/
│   ├── router/
│   │   └── app_router.dart          # GoRouter configuration
│   └── theme/
│       ├── app_colors.dart          # Color palette
│       └── app_theme.dart           # Material 3 theme
│
├── core/
│   ├── exceptions/
│   │   └── app_exceptions.dart      # Custom exception hierarchy
│   ├── models/
│   │   ├── camera.dart              # Camera entity (freezed)
│   │   └── app_user.dart            # User authentication model
│   └── storage/
│       ├── hive_service.dart        # Local database
│       ├── hive_adapters.dart       # Type adapters
│       └── secure_storage.dart      # Encrypted credential storage
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   └── auth_repository.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── auth_provider.dart
│   │       └── screens/
│   │           ├── splash_screen.dart
│   │           └── login_screen.dart
│   │
│   ├── camera/
│   │   ├── data/
│   │   │   └── camera_repository.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── camera_provider.dart
│   │       ├── screens/
│   │       │   ├── camera_list_screen.dart
│   │       │   ├── add_camera_screen.dart
│   │       │   └── camera_config_screen.dart
│   │       └── widgets/
│   │           └── camera_card.dart
│   │
│   ├── player/
│   │   ├── data/
│   │   │   └── rtsp_player_service.dart
│   │   └── presentation/
│   │       └── screens/
│   │           └── player_screen.dart
│   │
│   ├── dashboard/
│   │   └── presentation/
│   │       └── screens/
│   │           └── dashboard_screen.dart
│   │
│   └── settings/
│       └── presentation/
│           └── screens/
│               └── settings_screen.dart
│
└── main.dart
```

## Core Principles

### 1. **Clean Architecture**
- **Presentation Layer**: UI components, screens, state management
- **Domain Layer**: Business logic, entities, use cases
- **Data Layer**: Repositories, data sources (local/remote)

### 2. **MVVM Pattern**
- Models: Data structures (freezed)
- View: Screens and widgets
- ViewModel: Business logic via Riverpod providers

### 3. **Dependency Injection**
- **Riverpod** for all dependency management
- All services/repositories exposed via providers
- No singletons, pure functional style

### 4. **State Management**
- **Riverpod** for reactive state
- **FutureProvider** for async operations
- **StateNotifier** for complex state transitions
- **StreamProvider** for real-time updates (player status)

## Key Design Decisions

### Authentication Flow
```
SplashScreen 
  → Check if authenticated
  → If not: LoginScreen (username/password + biometric)
  → If yes: DashboardScreen
```

### Data Persistence
- **Hive**: Local camera database (encrypted)
- **SecureStorage**: Credentials and auth tokens
- **SharedPreferences**: User preferences

### Video Streaming
- **flutter_vlc_player**: Handles RTSP playback
- **Low-latency configuration**: Network caching 500ms
- **Automatic reconnection**: Exponential backoff strategy
- **Freeze detection**: Monitor for stream frozen state
- **Watchdog timer**: Verify connection health

### Theme System
- **Dark mode by default**: Premium cyberpunk aesthetic
- **Glassmorphism**: Subtle blur and transparency effects
- **Color palette**: Neon cyan/blue with premium dark backgrounds
- **Material 3**: Modern components and animations

## Technology Stack

### Core
- **Flutter**: 3.13+
- **Dart**: 3.0+

### State Management
- `flutter_riverpod`: Provider-based state management
- `riverpod_annotation`: Code generation support

### Routing
- `go_router`: Modern declarative routing

### UI/UX
- `flutter_animate`: Smooth animations
- `material_design_3`: Modern Material Design

### Video
- `flutter_vlc_player`: RTSP streaming
- `video_player`: Video playback capabilities

### Persistence
- `hive_flutter`: Local NoSQL database
- `flutter_secure_storage`: Secure credential storage

### Serialization
- `freezed`: Immutable models with code generation
- `json_serializable`: JSON serialization

### Security
- `local_auth`: Biometric authentication
- `flutter_secure_storage`: Encrypted storage

### Utilities
- `dio`: HTTP client
- `logger`: Structured logging
- `sentry_flutter`: Error tracking
- `package_info_plus`: App metadata

## Important Patterns

### 1. **Exception Handling**
```dart
class StreamException extends AppException {
  // Custom exception for stream errors
}

// Usage
try {
  await playerService.playCamera(camera);
} catch (e) {
  throw StreamException(
    message: 'Failed to play camera',
    originalError: e,
  );
}
```

### 2. **Repository Pattern**
```dart
abstract class CameraRepository {
  Future<void> addCamera(Camera camera);
  Future<void> updateCamera(Camera camera);
  Future<void> deleteCamera(String cameraId);
  // ...
}

class CameraRepositoryImpl implements CameraRepository {
  // Implementation with HiveService
}
```

### 3. **Riverpod Providers**
```dart
// Service provider
final cameraRepositoryProvider = Provider((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return CameraRepositoryImpl(hiveService);
});

// State provider
final cameraListProvider = FutureProvider((ref) async {
  final repository = ref.watch(cameraRepositoryProvider);
  return repository.getAllCameras();
});

// Invalidation on mutations
ref.invalidate(cameraListProvider);
```

### 4. **RTSP Player Lifecycle**
```dart
1. initialize()        // Setup VLC controller with low-latency options
2. playCamera()        // Start playback with auto-reconnection
3. [monitoring]        // Watchdog + freeze detection timers
4. dispose()           // Cleanup resources
```

## RTSP Low Latency Strategy

### VLC Options
- `networkCaching: 500ms` - Minimal buffering
- `dropLateLateFrames: true` - Skip late frames
- `rtpOverRtsp: true` - Use TCP for stability
- `live555Timeout: 5000ms` - Quick timeout detection

### Reconnection Logic
```
Connection Failed
  ↓
exponential_backoff = delay * (2 ^ attempt)
  ↓
Max 10 retry attempts
  ↓
Status → ERROR
```

### Stream Monitoring
- **Watchdog Timer**: Verify connection every 30 seconds
- **Freeze Detection**: Monitor frame updates
- **Status Tracking**: offline → connecting → online → error

## UI/UX Patterns

### Screen Transitions
- Use **GoRouter** for smooth navigation
- Animations with `flutter_animate`
- Automatic state invalidation on route change

### Loading States
- Skeleton screens during data fetch
- Progress indicators for long operations
- Graceful error handling with snackbars

### Component Composition
- Reusable widgets (CameraCard, StatCard)
- Responsive design with MediaQuery
- Material 3 components (ElevatedButton, TextField, etc.)

## Testing Strategy

### Unit Tests
```dart
test('Camera repository adds camera successfully', () async {
  final camera = Camera(...);
  await repository.addCamera(camera);
  final retrieved = await repository.getCamera(camera.id);
  expect(retrieved, camera);
});
```

### Widget Tests
```dart
testWidgets('Camera card displays correctly', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: CameraCard(camera: mockCamera, ...),
    ),
  );
  expect(find.byIcon(Icons.videocam), findsOneWidget);
});
```

### Integration Tests
```dart
testWidgets('User can add and view camera', (tester) async {
  // Navigate to add screen
  // Fill form
  // Verify camera appears in list
});
```

## Performance Optimizations

### Memory Management
- Dispose VLC controllers properly
- Cancel timers in cleanup
- Use WeakReferences for large objects

### Build Performance
- StateNotifier for selective rebuilds
- `.select()` to watch specific properties
- Separate concern into small providers

### Video Performance
- Hardware acceleration enabled by default
- H.264/H.265 codec support
- Adaptive bitrate handling

## Security Considerations

### Credential Management
- Passwords encrypted via flutter_secure_storage
- Never logged or transmitted insecurely
- Separate from camera configuration

### Authentication
- Local auth with biometric support
- Auth tokens stored securely
- Session management via Riverpod

### Network
- HTTPS enforced (future backend)
- Certificate pinning ready
- Timeout protection

## Future Enhancements

### Phase 2 - Advanced Features
- [ ] Multi-camera grid layouts (2x2, 3x3, 4x4)
- [ ] Local recording with MediaRecorder
- [ ] Screenshot capture to gallery
- [ ] PTZ control (Pan/Tilt/Zoom)
- [ ] Event-based recording (motion detection)

### Phase 3 - Cloud Integration
- [ ] Cloud sync with backend
- [ ] Remote access
- [ ] Push notifications
- [ ] Cloud recordings

### Phase 4 - AI & Analytics
- [ ] Object detection (YOLO)
- [ ] Person/vehicle detection
- [ ] Smart alerts
- [ ] Analytics dashboard

### Phase 5 - Platform Expansion
- [ ] Desktop apps (Windows/macOS/Linux)
- [ ] Web interface
- [ ] Smart home integration
- [ ] ONVIF support

## Deployment

### Android
- Minimum SDK: 21
- Target SDK: 34+
- Release signing configured

### iOS
- Minimum iOS: 12.0
- Deployment target: 12.0+
- CocoaPods setup complete

### Setup
```bash
# Install dependencies
flutter pub get

# Generate code
flutter pub run build_runner build

# Run debug
flutter run

# Build release
flutter build apk --release
flutter build ipa --release
```

## Troubleshooting

### RTSP Connection Issues
1. Verify URL format: `rtsp://ip:554/stream`
2. Check credentials (username/password)
3. Ensure camera is on same network or port-forwarded
4. Check firewall rules
5. Test with VLC player first

### Performance Issues
1. Reduce video quality
2. Disable hardware acceleration (if buggy)
3. Disable audio streaming
4. Check network bandwidth
5. Monitor device CPU/memory

### Storage Issues
1. Clear Hive cache
2. Check disk space
3. Verify permissions
4. Restart app

## Contributing

Follow these principles:
- Keep features modular
- Add tests for new functionality
- Use meaningful commit messages
- Follow Dart style guide
- Maintain separation of concerns
