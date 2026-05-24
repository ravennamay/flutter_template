import 'package:flutter_vlc_player/flutter_vlc_player.dart';
import '../../../core/exceptions/app_exceptions.dart';
import '../../../core/models/camera.dart';
import 'dart:async';

enum PlayerState {
  idle,
  loading,
  playing,
  paused,
  stopped,
  error,
  offline,
}

class RtspPlayerService {
  late VlcPlayerController _vlcController;
  StreamStatus _streamStatus = StreamStatus.offline;
  PlayerState _playerState = PlayerState.idle;
  
  final StreamController<PlayerState> _stateController =
      StreamController<PlayerState>.broadcast();
  final StreamController<StreamStatus> _statusController =
      StreamController<StreamStatus>.broadcast();

  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;
  Timer? _watchdogTimer;
  Timer? _freezeDetectionTimer;

  bool get isPlaying => _playerState == PlayerState.playing;
  PlayerState get playerState => _playerState;
  StreamStatus get streamStatus => _streamStatus;

  Stream<PlayerState> get playerStateStream => _stateController.stream;
  Stream<StreamStatus> get streamStatusStream => _statusController.stream;

  Future<void> initialize() async {
    try {
      _vlcController = VlcPlayerController.live(
        autoPlay: true,
        looping: true,
        options: VlcPlayerOptions(
          advanced: VlcAdvancedOptions([
            VlcAdvancedOptions.rtspTransport('udp'),
            VlcAdvancedOptions.networkCaching(500), // Low latency
            VlcAdvancedOptions.live555Timeout(5000),
          ]),
          http: VlcHttpOptions([
            VlcHttpOptions.httpReconnect(true),
          ]),
          rtp: VlcRtpOptions([
            VlcRtpOptions.rtpOverRtsp(true),
          ]),
          video: VlcVideoOptions([
            VlcVideoOptions.dropLateLateFrames(true),
            VlcVideoOptions.skipLoop(true),
          ]),
        ),
      );

      _setupControllerListeners();
      _updatePlayerState(PlayerState.idle);
    } catch (e) {
      throw StreamException(
        message: 'Failed to initialize player',
        originalError: e,
      );
    }
  }

  Future<void> playCamera(Camera camera) async {
    try {
      _updateStreamStatus(StreamStatus.connecting);
      _updatePlayerState(PlayerState.loading);
      _reconnectAttempts = 0;

      // Construct RTSP URL
      final rtspUrl = _constructRtspUrl(camera);

      await _vlcController.play(rtspUrl);

      _startWatchdog(camera);
      _startFreezeDetection();

      _updateStreamStatus(StreamStatus.online);
      _updatePlayerState(PlayerState.playing);
    } catch (e) {
      _handleStreamError(e, camera);
    }
  }

  String _constructRtspUrl(Camera camera) {
    final url = camera.rtspUrl;
    
    if (camera.username != null && camera.password != null) {
      // Insert credentials into URL if not already present
      if (!url.contains('@')) {
        final uri = Uri.parse(url);
        final newUri = uri.replace(
          userInfo: '${camera.username}:${camera.password}',
        );
        return newUri.toString();
      }
    }
    
    return url;
  }

  Future<void> pause() async {
    try {
      await _vlcController.pause();
      _updatePlayerState(PlayerState.paused);
    } catch (e) {
      throw StreamException(
        message: 'Failed to pause playback',
        originalError: e,
      );
    }
  }

  Future<void> resume() async {
    try {
      await _vlcController.play();
      _updatePlayerState(PlayerState.playing);
    } catch (e) {
      throw StreamException(
        message: 'Failed to resume playback',
        originalError: e,
      );
    }
  }

  Future<void> stop() async {
    try {
      _reconnectTimer?.cancel();
      _watchdogTimer?.cancel();
      _freezeDetectionTimer?.cancel();
      
      await _vlcController.stopRendererScanning();
      _updatePlayerState(PlayerState.stopped);
      _updateStreamStatus(StreamStatus.offline);
    } catch (e) {
      throw StreamException(
        message: 'Failed to stop playback',
        originalError: e,
      );
    }
  }

  Future<void> setMute(bool mute) async {
    try {
      await _vlcController.setVolume(mute ? 0 : 100);
    } catch (e) {
      throw StreamException(
        message: 'Failed to set mute',
        originalError: e,
      );
    }
  }

  Future<void> setVolume(int volume) async {
    try {
      assert(volume >= 0 && volume <= 100);
      await _vlcController.setVolume(volume);
    } catch (e) {
      throw StreamException(
        message: 'Failed to set volume',
        originalError: e,
      );
    }
  }

  Future<void> screenshot(String outputPath) async {
    try {
      // Note: VLC player screenshot implementation depends on platform
      // This is a placeholder for the actual implementation
      throw StreamException(message: 'Screenshot feature coming soon');
    } catch (e) {
      throw StreamException(
        message: 'Failed to take screenshot',
        originalError: e,
      );
    }
  }

  Future<void> reconnect(Camera camera) async {
    try {
      _reconnectAttempts++;
      if (_reconnectAttempts > camera.reconnectAttempts) {
        _updateStreamStatus(StreamStatus.error);
        return;
      }

      _updateStreamStatus(StreamStatus.connecting);
      
      // Exponential backoff
      final delay = Duration(
        milliseconds: camera.reconnectDelayMs *
            (1 << (_reconnectAttempts - 1).clamp(0, 5)),
      );
      
      await Future.delayed(delay);
      
      if (_playerState != PlayerState.stopped) {
        await playCamera(camera);
      }
    } catch (e) {
      _handleStreamError(e, camera);
    }
  }

  void _setupControllerListeners() {
    _vlcController.addListener(_onVlcEvent);
  }

  void _onVlcEvent() {
    if (_vlcController.value.isPlaying) {
      _updatePlayerState(PlayerState.playing);
    } else if (_vlcController.value.isBuffering) {
      _updatePlayerState(PlayerState.loading);
    }
  }

  void _startWatchdog(Camera camera) {
    _watchdogTimer?.cancel();
    _watchdogTimer = Timer.periodic(
      Duration(seconds: (camera.connectionTimeoutMs / 1000).toInt()),
      (_) {
        if (_playerState == PlayerState.playing) {
          // Verify connection is still active
          // Implementation depends on VLC controller capabilities
        }
      },
    );
  }

  void _startFreezeDetection() {
    _freezeDetectionTimer?.cancel();
    _freezeDetectionTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) {
        // Detect if stream is frozen
        // Implementation depends on frame analysis
      },
    );
  }

  void _handleStreamError(dynamic error, Camera camera) {
    _updatePlayerState(PlayerState.error);
    _updateStreamStatus(StreamStatus.error);
    
    // Attempt automatic reconnection
    if (_reconnectAttempts < camera.reconnectAttempts) {
      reconnect(camera);
    }
  }

  void _updatePlayerState(PlayerState state) {
    _playerState = state;
    _stateController.add(state);
  }

  void _updateStreamStatus(StreamStatus status) {
    _streamStatus = status;
    _statusController.add(status);
  }

  VlcPlayerController get controller => _vlcController;

  Future<void> dispose() async {
    _reconnectTimer?.cancel();
    _watchdogTimer?.cancel();
    _freezeDetectionTimer?.cancel();
    
    _stateController.close();
    _statusController.close();
    
    await _vlcController.stopRendererScanning();
    await _vlcController.dispose();
  }
}
