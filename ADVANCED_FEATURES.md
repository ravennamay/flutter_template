# Advanced Features Implementation Guide

## Table of Contents
1. [Multi-Camera Grid](#multi-camera-grid)
2. [Recording & Export](#recording--export)
3. [PTZ Control](#ptz-control)
4. [Performance Monitoring](#performance-monitoring)
5. [Cloud Integration](#cloud-integration)
6. [Push Notifications](#push-notifications)

---

## Multi-Camera Grid

### Implementation Strategy

Create a grid layout provider that manages multiple simultaneous streams.

#### Step 1: Add Grid Layout Model

```dart
// lib/core/models/grid_layout.dart
enum GridLayoutType {
  single,  // 1x1
  quad,    // 2x2
  nine,    // 3x3
  sixteen, // 4x4
}

@freezed
class GridLayout with _$GridLayout {
  const factory GridLayout({
    required GridLayoutType type,
    required List<String> cameraIds, // IDs in grid order
  }) = _GridLayout;
}
```

#### Step 2: Create Grid Player Service

```dart
// lib/features/player/data/grid_player_service.dart
class GridPlayerService {
  final Map<String, RtspPlayerService> _players = {};
  
  Future<void> initializeGrid(List<Camera> cameras) async {
    for (final camera in cameras) {
      final player = RtspPlayerService();
      await player.initialize();
      await player.playCamera(camera);
      _players[camera.id] = player;
    }
  }
  
  Future<void> removeCamera(String cameraId) async {
    await _players[cameraId]?.dispose();
    _players.remove(cameraId);
  }
  
  RtspPlayerService? getPlayer(String cameraId) => _players[cameraId];
  
  Future<void> disposeAll() async {
    for (final player in _players.values) {
      await player.dispose();
    }
    _players.clear();
  }
}
```

#### Step 3: Create Grid Screen

```dart
// lib/features/player/presentation/screens/grid_player_screen.dart
class GridPlayerScreen extends ConsumerStatefulWidget {
  final GridLayoutType layoutType;

  const GridPlayerScreen({
    Key? key,
    required this.layoutType,
  }) : super(key: key);

  @override
  ConsumerState<GridPlayerScreen> createState() => _GridPlayerScreenState();
}

class _GridPlayerScreenState extends ConsumerState<GridPlayerScreen> {
  late GridPlayerService _gridService;

  @override
  void initState() {
    super.initState();
    _initializeGrid();
  }

  Future<void> _initializeGrid() async {
    final cameras = await ref.read(cameraListProvider.future);
    _gridService = GridPlayerService();
    
    // Limit cameras based on layout
    final count = widget.layoutType.cellCount;
    final selectedCameras = cameras.take(count).toList();
    
    await _gridService.initializeGrid(selectedCameras);
  }

  @override
  Widget build(BuildContext context) {
    final gridCount = widget.layoutType.gridCount;
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Multi-Camera View')),
      body: GridView.count(
        crossAxisCount: gridCount,
        children: _buildGridCells(),
      ),
    );
  }

  List<Widget> _buildGridCells() {
    // Build grid based on layout type
    // Each cell contains a VlcPlayer widget
  }

  @override
  void dispose() {
    _gridService.disposeAll();
    super.dispose();
  }
}
```

### Performance Considerations

- **Max 4 simultaneous streams** on most devices
- Use lower quality for grid view
- Disable audio except for selected camera
- Consider using TextureWidget for efficiency

---

## Recording & Export

### Implementation Strategy

#### Step 1: Create Recording Model

```dart
// lib/core/models/recording.dart
@freezed
class RecordingSession with _$RecordingSession {
  const factory RecordingSession({
    required String id,
    required String cameraId,
    required DateTime startTime,
    DateTime? endTime,
    String? outputPath,
    int? fileSize,
    RecordingState? state,
  }) = _RecordingSession;
}

enum RecordingState {
  recording,
  paused,
  completed,
  error,
}
```

#### Step 2: Create Recording Service

```dart
// lib/features/recording/data/recording_service.dart
class RecordingService {
  late VideoWriter _writer;
  final Map<String, RecordingSession> _activeSessions = {};

  Future<RecordingSession> startRecording(
    Camera camera,
    String outputDir,
  ) async {
    try {
      final session = RecordingSession(
        id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
        cameraId: camera.id,
        startTime: DateTime.now(),
      );

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final outputPath = '$outputDir/camera_${camera.id}_$timestamp.mp4';

      // Initialize video writer
      _writer = VideoWriter(
        filename: outputPath,
        codec: VideoCodec.h264,
        fps: 30,
        frameSize: const Size(1920, 1080),
      );

      _activeSessions[session.id] = session.copyWith(
        state: RecordingState.recording,
        outputPath: outputPath,
      );

      return session;
    } catch (e) {
      throw StreamException(
        message: 'Failed to start recording',
        originalError: e,
      );
    }
  }

  Future<void> stopRecording(String sessionId) async {
    try {
      await _writer.release();
      
      final session = _activeSessions[sessionId];
      if (session != null) {
        _activeSessions[sessionId] = session.copyWith(
          endTime: DateTime.now(),
          state: RecordingState.completed,
        );
      }
    } catch (e) {
      throw StreamException(
        message: 'Failed to stop recording',
        originalError: e,
      );
    }
  }

  Future<void> pauseRecording(String sessionId) async {
    // Implementation for pause
  }

  Future<void> exportRecording(
    String sessionId,
    String exportPath,
  ) async {
    final session = _activeSessions[sessionId];
    if (session?.outputPath != null) {
      // Export/copy file
      await File(session!.outputPath!).copy(exportPath);
    }
  }
}
```

#### Step 3: Create Recording Provider

```dart
// lib/features/recording/presentation/providers/recording_provider.dart
final recordingServiceProvider = Provider((ref) => RecordingService());

final activeRecordingsProvider = 
    StateNotifierProvider<ActiveRecordingsNotifier, Map<String, RecordingSession>>(
  (ref) => ActiveRecordingsNotifier(
    ref.watch(recordingServiceProvider),
  ),
);

class ActiveRecordingsNotifier extends StateNotifier<Map<String, RecordingSession>> {
  final RecordingService _service;

  ActiveRecordingsNotifier(this._service) : super({});

  Future<void> startRecording(Camera camera) async {
    final session = await _service.startRecording(camera, '/sdcard/Recordings');
    state = {...state, session.id: session};
  }

  Future<void> stopRecording(String sessionId) async {
    await _service.stopRecording(sessionId);
    // Update state
  }
}
```

---

## PTZ Control

### Implementation Strategy

#### Step 1: Add ONVIF Support

```dart
// lib/core/services/onvif_service.dart
class OnvifService {
  final String cameraIp;
  final String username;
  final String password;

  OnvifService({
    required this.cameraIp,
    required this.username,
    required this.password,
  });

  Future<void> panTilt(double panSpeed, double tiltSpeed) async {
    // Implement ONVIF PTZ command
    // Service/PTZ/Continuous (speed)
    // Service/PTZ/Stop
  }

  Future<void> zoom(double zoomSpeed) async {
    // Implement ONVIF zoom
  }

  Future<void> goToPreset(int presetToken) async {
    // Navigate to saved preset
  }

  Future<void> setPreset(int presetToken, String presetName) async {
    // Save current position as preset
  }

  Future<List<Preset>> getPresets() async {
    // Retrieve saved presets
    return [];
  }
}
```

#### Step 2: Create PTZ Widget

```dart
// lib/features/player/presentation/widgets/ptz_controls.dart
class PtzControls extends StatelessWidget {
  final Camera camera;

  const PtzControls({required this.camera});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Direction pad
        _DirectionPad(
          onPan: (dx, dy) {
            // Send pan/tilt command
          },
        ),
        
        // Zoom slider
        Slider(
          min: -1,
          max: 1,
          value: 0,
          onChanged: (value) {
            // Send zoom command
          },
        ),
        
        // Preset buttons
        GridView.count(
          crossAxisCount: 4,
          children: List.generate(8, (i) {
            return ElevatedButton(
              onPressed: () {
                // Go to preset
              },
              child: Text('P${i + 1}'),
            );
          }),
        ),
      ],
    );
  }
}
```

---

## Performance Monitoring

### Real-time Stream Statistics

```dart
// lib/features/player/data/stream_stats_service.dart
class StreamStatsService {
  final StreamController<StreamStats> _statsController = 
      StreamController<StreamStats>.broadcast();

  Stream<StreamStats> get statsStream => _statsController.stream;

  void updateStats({
    required int bitrate,
    required int fps,
    required int width,
    required int height,
    required Duration bufferTime,
  }) {
    final stats = StreamStats(
      bitrate: bitrate,
      fps: fps,
      width: width,
      height: height,
      bufferTime: bufferTime,
      droppedFrames: _droppedFrames,
      latency: _calculateLatency(),
      timestamp: DateTime.now(),
    );
    
    _statsController.add(stats);
  }

  void dispose() => _statsController.close();
}
```

### Stats Display Widget

```dart
// lib/features/player/presentation/widgets/stream_stats_overlay.dart
class StreamStatsOverlay extends StatelessWidget {
  final Stream<StreamStats> statsStream;

  const StreamStatsOverlay({required this.statsStream});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 16,
      right: 16,
      child: StreamBuilder<StreamStats>(
        stream: statsStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();

          final stats = snapshot.data!;
          
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('FPS: ${stats.fps}'),
                Text('Bitrate: ${stats.bitrate} kbps'),
                Text('Res: ${stats.width}x${stats.height}'),
                Text('Latency: ${stats.latency.inMilliseconds}ms'),
                Text('Buffer: ${stats.bufferTime.inMilliseconds}ms'),
              ],
            ),
          );
        },
      ),
    );
  }
}
```

---

## Cloud Integration

### Backend API Integration

```dart
// lib/features/cloud/data/cloud_api.dart
@RestApi(baseUrl: 'https://api.example.com')
abstract class CloudApi {
  factory CloudApi(Dio dio) = _CloudApi;

  @POST('/auth/login')
  Future<AuthResponse> login(
    @Body() LoginRequest request,
  );

  @GET('/cameras')
  Future<List<Camera>> getCameras();

  @POST('/cameras')
  Future<Camera> createCamera(@Body() Camera camera);

  @PUT('/cameras/{id}')
  Future<Camera> updateCamera(
    @Path('id') String id,
    @Body() Camera camera,
  );

  @POST('/cameras/{id}/recordings')
  Future<RecordingSession> startRecording(
    @Path('id') String id,
  );

  @GET('/health')
  Future<HealthStatus> healthCheck();
}
```

### Cloud Sync Service

```dart
// lib/features/cloud/data/cloud_sync_service.dart
class CloudSyncService {
  final CloudApi _api;
  final HiveService _hiveService;

  Future<void> syncCameras() async {
    try {
      // Get remote cameras
      final remoteCameras = await _api.getCameras();
      
      // Get local cameras
      final localCameras = await _hiveService.getAllCameras();
      
      // Merge with conflict resolution
      final merged = _mergeChanges(localCameras, remoteCameras);
      
      // Save locally
      for (final camera in merged) {
        await _hiveService.saveCamera(camera);
      }
    } catch (e) {
      throw NetworkException(
        message: 'Failed to sync cameras',
        originalError: e,
      );
    }
  }

  List<Camera> _mergeChanges(
    List<Camera> local,
    List<Camera> remote,
  ) {
    // Implementation for conflict resolution
    return [...local, ...remote];
  }
}
```

---

## Push Notifications

### Setup Firebase Cloud Messaging

```dart
// lib/features/notifications/data/notification_service.dart
class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Request permission
    await _fcm.requestPermission();

    // Get FCM token
    final token = await _fcm.getToken();
    print('FCM Token: $token');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleNotification(message);
    });

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  void _handleNotification(RemoteMessage message) {
    print('Got a message in foreground!');
    print('Message data: ${message.data}');

    if (message.notification != null) {
      print('Message also contained a notification: ${message.notification}');
      
      // Show local notification
      _showLocalNotification(
        title: message.notification!.title,
        body: message.notification!.body,
      );
    }
  }

  void _showLocalNotification({
    required String title,
    required String body,
  }) {
    // Use flutter_local_notifications to show notification
  }
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling a background message: ${message.messageId}');
  // Handle background notification
}
```

---

## Testing Advanced Features

### Unit Test Example

```dart
// test/features/player/grid_player_service_test.dart
void main() {
  group('GridPlayerService', () {
    test('initializes multiple players', () async {
      final service = GridPlayerService();
      final cameras = [mockCamera1, mockCamera2];

      await service.initializeGrid(cameras);

      expect(service.getPlayer(mockCamera1.id), isNotNull);
      expect(service.getPlayer(mockCamera2.id), isNotNull);
    });

    test('removes camera from grid', () async {
      final service = GridPlayerService();
      final cameras = [mockCamera1, mockCamera2];

      await service.initializeGrid(cameras);
      await service.removeCamera(mockCamera1.id);

      expect(service.getPlayer(mockCamera1.id), isNull);
    });
  });
}
```

---

## Performance Best Practices

### Memory Management
- Dispose providers properly
- Cancel subscriptions
- Close streams
- Clear image cache

### Network Optimization
- Use adaptive bitrate
- Implement connection pooling
- Cache when possible
- Batch API requests

### UI Performance
- Use const constructors
- Avoid rebuilds with `.select()`
- Implement lazy loading
- Use ListView/GridView efficiently

---

## Monitoring & Analytics

```dart
// lib/core/services/analytics_service.dart
class AnalyticsService {
  Future<void> logStreamStart(String cameraId) async {
    // Log to analytics service
  }

  Future<void> logStreamError(String cameraId, String error) async {
    // Log error metrics
  }

  Future<void> logRecordingCompleted(Duration duration) async {
    // Log recording metrics
  }
}
```

---

## Next Phase Roadmap

- [ ] WebRTC support for low-latency
- [ ] Object detection (YOLO)
- [ ] Motion detection & alerts
- [ ] NVR integration
- [ ] Desktop app (Windows/macOS)
- [ ] Web interface
- [ ] Smart home (Home Assistant, Apple HomeKit)
