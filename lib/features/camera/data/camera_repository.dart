import '../../../core/exceptions/app_exceptions.dart';
import '../../../core/models/camera.dart';
import '../../../core/storage/hive_service.dart';

abstract class CameraRepository {
  Future<void> addCamera(Camera camera);
  Future<void> updateCamera(Camera camera);
  Future<void> deleteCamera(String cameraId);
  Future<Camera?> getCamera(String cameraId);
  Future<List<Camera>> getAllCameras();
  Future<List<Camera>> getFavoriteCameras();
  Future<void> toggleFavorite(String cameraId);
  Future<void> updateCameraStatus(String cameraId, StreamStatus status);
  Future<void> updateLastConnected(String cameraId);
}

class CameraRepositoryImpl implements CameraRepository {
  final HiveService _hiveService;

  CameraRepositoryImpl(this._hiveService);

  @override
  Future<void> addCamera(Camera camera) async {
    try {
      await _hiveService.saveCamera(camera);
    } catch (e) {
      throw CameraException(
        message: 'Failed to add camera',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateCamera(Camera camera) async {
    try {
      await _hiveService.saveCamera(camera);
    } catch (e) {
      throw CameraException(
        message: 'Failed to update camera',
        originalError: e,
      );
    }
  }

  @override
  Future<void> deleteCamera(String cameraId) async {
    try {
      await _hiveService.deleteCamera(cameraId);
    } catch (e) {
      throw CameraException(
        message: 'Failed to delete camera',
        originalError: e,
      );
    }
  }

  @override
  Future<Camera?> getCamera(String cameraId) async {
    try {
      return await _hiveService.getCamera(cameraId);
    } catch (e) {
      throw CameraException(
        message: 'Failed to get camera',
        originalError: e,
      );
    }
  }

  @override
  Future<List<Camera>> getAllCameras() async {
    try {
      return await _hiveService.getAllCameras();
    } catch (e) {
      throw CameraException(
        message: 'Failed to get cameras',
        originalError: e,
      );
    }
  }

  @override
  Future<List<Camera>> getFavoriteCameras() async {
    try {
      final cameras = await getAllCameras();
      return cameras.where((c) => c.isFavorite ?? false).toList();
    } catch (e) {
      throw CameraException(
        message: 'Failed to get favorite cameras',
        originalError: e,
      );
    }
  }

  @override
  Future<void> toggleFavorite(String cameraId) async {
    try {
      final camera = await getCamera(cameraId);
      if (camera == null) {
        throw CameraException(message: 'Camera not found');
      }
      final updated = camera.copyWith(isFavorite: !(camera.isFavorite ?? false));
      await updateCamera(updated);
    } catch (e) {
      throw CameraException(
        message: 'Failed to toggle favorite',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateCameraStatus(String cameraId, StreamStatus status) async {
    try {
      final camera = await getCamera(cameraId);
      if (camera == null) {
        throw CameraException(message: 'Camera not found');
      }
      final updated = camera.copyWith(status: status);
      await updateCamera(updated);
    } catch (e) {
      throw CameraException(
        message: 'Failed to update camera status',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateLastConnected(String cameraId) async {
    try {
      final camera = await getCamera(cameraId);
      if (camera == null) {
        throw CameraException(message: 'Camera not found');
      }
      final updated = camera.copyWith(lastConnected: DateTime.now());
      await updateCamera(updated);
    } catch (e) {
      throw CameraException(
        message: 'Failed to update last connected',
        originalError: e,
      );
    }
  }
}
