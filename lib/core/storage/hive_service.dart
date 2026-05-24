import 'package:hive_flutter/hive_flutter.dart';
import '../exceptions/app_exceptions.dart';
import '../models/camera.dart';

class HiveService {
  static const String _camerasBox = 'cameras';
  static const String _cameraGroupsBox = 'camera_groups';
  static const String _settingsBox = 'settings';

  Future<void> init() async {
    try {
      await Hive.initFlutter();
      await Hive.openBox<Camera>(_camerasBox);
      await Hive.openBox<CameraGroup>(_cameraGroupsBox);
      await Hive.openBox<dynamic>(_settingsBox);
    } catch (e) {
      throw StorageException(
        message: 'Failed to initialize Hive database',
        originalError: e,
      );
    }
  }

  Box<Camera> get camerasBox {
    try {
      return Hive.box<Camera>(_camerasBox);
    } catch (e) {
      throw StorageException(
        message: 'Failed to access cameras box',
        originalError: e,
      );
    }
  }

  Box<CameraGroup> get cameraGroupsBox {
    try {
      return Hive.box<CameraGroup>(_cameraGroupsBox);
    } catch (e) {
      throw StorageException(
        message: 'Failed to access camera groups box',
        originalError: e,
      );
    }
  }

  Box<dynamic> get settingsBox {
    try {
      return Hive.box<dynamic>(_settingsBox);
    } catch (e) {
      throw StorageException(
        message: 'Failed to access settings box',
        originalError: e,
      );
    }
  }

  // Camera operations
  Future<void> saveCamera(Camera camera) async {
    try {
      await camerasBox.put(camera.id, camera);
    } catch (e) {
      throw StorageException(
        message: 'Failed to save camera',
        originalError: e,
      );
    }
  }

  Future<Camera?> getCamera(String id) async {
    try {
      return camerasBox.get(id);
    } catch (e) {
      throw StorageException(
        message: 'Failed to get camera',
        originalError: e,
      );
    }
  }

  Future<List<Camera>> getAllCameras() async {
    try {
      return camerasBox.values.toList();
    } catch (e) {
      throw StorageException(
        message: 'Failed to get cameras',
        originalError: e,
      );
    }
  }

  Future<void> deleteCamera(String id) async {
    try {
      await camerasBox.delete(id);
    } catch (e) {
      throw StorageException(
        message: 'Failed to delete camera',
        originalError: e,
      );
    }
  }

  // Camera group operations
  Future<void> saveCameraGroup(CameraGroup group) async {
    try {
      await cameraGroupsBox.put(group.id, group);
    } catch (e) {
      throw StorageException(
        message: 'Failed to save camera group',
        originalError: e,
      );
    }
  }

  Future<List<CameraGroup>> getAllCameraGroups() async {
    try {
      return cameraGroupsBox.values.toList();
    } catch (e) {
      throw StorageException(
        message: 'Failed to get camera groups',
        originalError: e,
      );
    }
  }

  // Settings operations
  Future<void> saveSetting(String key, dynamic value) async {
    try {
      await settingsBox.put(key, value);
    } catch (e) {
      throw StorageException(
        message: 'Failed to save setting',
        originalError: e,
      );
    }
  }

  T? getSetting<T>(String key, {T? defaultValue}) {
    try {
      return settingsBox.get(key, defaultValue: defaultValue) as T?;
    } catch (e) {
      throw StorageException(
        message: 'Failed to get setting',
        originalError: e,
      );
    }
  }

  Future<void> clearAll() async {
    try {
      await camerasBox.clear();
      await cameraGroupsBox.clear();
      await settingsBox.clear();
    } catch (e) {
      throw StorageException(
        message: 'Failed to clear storage',
        originalError: e,
      );
    }
  }
}
