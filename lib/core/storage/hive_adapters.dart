import 'package:hive_flutter/hive_flutter.dart';
import '../models/camera.dart';

Future<void> initializeHiveAdapters() async {
  // Register adapters for custom types
  if (!Hive.isAdapterRegistered(0)) {
    // Camera adapter
    Hive.registerAdapter(CameraAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    // CameraGroup adapter
    Hive.registerAdapter(CameraGroupAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    // StreamStatus adapter
    Hive.registerAdapter(StreamStatusAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    // StreamQuality adapter
    Hive.registerAdapter(StreamQualityAdapter());
  }
}

class CameraAdapter extends TypeAdapter<Camera> {
  @override
  final int typeId = 0;

  @override
  Camera read(BinaryReader reader) {
    return Camera.fromJson(
      Map<String, dynamic>.from(reader.readMap()),
    );
  }

  @override
  void write(BinaryWriter writer, Camera obj) {
    writer.writeMap(obj.toJson());
  }
}

class CameraGroupAdapter extends TypeAdapter<CameraGroup> {
  @override
  final int typeId = 1;

  @override
  CameraGroup read(BinaryReader reader) {
    return CameraGroup.fromJson(
      Map<String, dynamic>.from(reader.readMap()),
    );
  }

  @override
  void write(BinaryWriter writer, CameraGroup obj) {
    writer.writeMap(obj.toJson());
  }
}

class StreamStatusAdapter extends TypeAdapter<StreamStatus> {
  @override
  final int typeId = 2;

  @override
  StreamStatus read(BinaryReader reader) {
    return StreamStatus.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, StreamStatus obj) {
    writer.writeByte(obj.index);
  }
}

class StreamQualityAdapter extends TypeAdapter<StreamQuality> {
  @override
  final int typeId = 3;

  @override
  StreamQuality read(BinaryReader reader) {
    return StreamQuality.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, StreamQuality obj) {
    writer.writeByte(obj.index);
  }
}
