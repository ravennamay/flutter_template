import 'package:freezed_annotation/freezed_annotation.dart';

part 'camera.freezed.dart';
part 'camera.g.dart';

enum StreamStatus {
  offline,
  connecting,
  online,
  buffering,
  error,
}

enum StreamQuality {
  low,
  medium,
  high,
  auto,
}

@freezed
class Camera with _$Camera {
  const factory Camera({
    required String id,
    required String name,
    required String rtspUrl,
    String? username,
    String? password,
    String? ipAddress,
    String? description,
    bool? isFavorite,
    DateTime? lastConnected,
    @Default(StreamStatus.offline) StreamStatus status,
    @Default(StreamQuality.auto) StreamQuality preferredQuality,
    @Default(false) bool enableAudio,
    @Default(true) bool enableHardwareAcceleration,
    @Default(10) int reconnectAttempts,
    @Default(5000) int reconnectDelayMs,
    @Default(30000) int connectionTimeoutMs,
    Map<String, dynamic>? onvifConfig,
    Map<String, dynamic>? metadata,
  }) = _Camera;

  factory Camera.fromJson(Map<String, dynamic> json) =>
      _$CameraFromJson(json);
}

@freezed
class CameraGroup with _$CameraGroup {
  const factory CameraGroup({
    required String id,
    required String name,
    List<String>? cameraIds,
    DateTime? createdAt,
  }) = _CameraGroup;

  factory CameraGroup.fromJson(Map<String, dynamic> json) =>
      _$CameraGroupFromJson(json);
}

@freezed
class StreamStats with _$StreamStats {
  const factory StreamStats({
    required int bitrate,
    required int fps,
    required int width,
    required int height,
    required Duration bufferTime,
    required int droppedFrames,
    required Duration latency,
    DateTime? timestamp,
  }) = _StreamStats;

  factory StreamStats.fromJson(Map<String, dynamic> json) =>
      _$StreamStatsFromJson(json);
}

@freezed
class Recording with _$Recording {
  const factory Recording({
    required String id,
    required String cameraId,
    required DateTime startTime,
    DateTime? endTime,
    String? filePath,
    int? fileSize,
    @Default(false) bool isLocal,
    Map<String, dynamic>? metadata,
  }) = _Recording;

  factory Recording.fromJson(Map<String, dynamic> json) =>
      _$RecordingFromJson(json);
}
