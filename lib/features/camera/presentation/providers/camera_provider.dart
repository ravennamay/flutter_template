import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/camera.dart';
import '../../../../core/storage/hive_service.dart';
import '../../data/camera_repository.dart';

// Service providers
final hiveServiceProvider = Provider((ref) => HiveService());

final cameraRepositoryProvider = Provider((ref) {
  final hiveService = ref.watch(hiveServiceProvider);
  return CameraRepositoryImpl(hiveService);
});

// Camera list state
final cameraListProvider = FutureProvider((ref) async {
  final repository = ref.watch(cameraRepositoryProvider);
  return repository.getAllCameras();
});

// Favorite cameras
final favoriteCamerasProvider = FutureProvider((ref) async {
  final repository = ref.watch(cameraRepositoryProvider);
  return repository.getFavoriteCameras();
});

// Single camera
final cameraProvider = FutureProvider.family<Camera?, String>((ref, cameraId) async {
  final repository = ref.watch(cameraRepositoryProvider);
  return repository.getCamera(cameraId);
});

// Camera search/filter
final cameraSearchProvider = StateProvider<String>((ref) => '');

final filteredCamerasProvider = FutureProvider((ref) async {
  final cameras = await ref.watch(cameraListProvider.future);
  final searchQuery = ref.watch(cameraSearchProvider);

  if (searchQuery.isEmpty) {
    return cameras;
  }

  return cameras
      .where((camera) =>
          camera.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          camera.ipAddress?.toLowerCase().contains(searchQuery.toLowerCase()) == true)
      .toList();
});

// Camera status
final cameraStatusProvider =
    StateNotifierProvider.family<CameraStatusNotifier, StreamStatus, String>(
  (ref, cameraId) => CameraStatusNotifier(
    ref.watch(cameraRepositoryProvider),
    cameraId,
  ),
);

class CameraStatusNotifier extends StateNotifier<StreamStatus> {
  final CameraRepository _repository;
  final String _cameraId;

  CameraStatusNotifier(this._repository, this._cameraId)
      : super(StreamStatus.offline);

  Future<void> updateStatus(StreamStatus status) async {
    state = status;
    try {
      await _repository.updateCameraStatus(_cameraId, status);
    } catch (e) {
      state = StreamStatus.error;
    }
  }
}

// Add/Update camera
final addCameraProvider =
    FutureProvider.family<void, Camera>((ref, camera) async {
  final repository = ref.watch(cameraRepositoryProvider);
  await repository.addCamera(camera);
  ref.invalidate(cameraListProvider);
  ref.invalidate(favoriteCamerasProvider);
});

final updateCameraProvider =
    FutureProvider.family<void, Camera>((ref, camera) async {
  final repository = ref.watch(cameraRepositoryProvider);
  await repository.updateCamera(camera);
  ref.invalidate(cameraListProvider);
  ref.invalidate(cameraProvider(camera.id));
});

// Delete camera
final deleteCameraProvider =
    FutureProvider.family<void, String>((ref, cameraId) async {
  final repository = ref.watch(cameraRepositoryProvider);
  await repository.deleteCamera(cameraId);
  ref.invalidate(cameraListProvider);
  ref.invalidate(favoriteCamerasProvider);
  ref.invalidate(cameraProvider(cameraId));
});

// Toggle favorite
final toggleFavoritProvider =
    FutureProvider.family<void, String>((ref, cameraId) async {
  final repository = ref.watch(cameraRepositoryProvider);
  await repository.toggleFavorite(cameraId);
  ref.invalidate(cameraListProvider);
  ref.invalidate(favoriteCamerasProvider);
  ref.invalidate(cameraProvider(cameraId));
});

// Track last connected time
final lastConnectedProvider =
    FutureProvider.family<void, String>((ref, cameraId) async {
  final repository = ref.watch(cameraRepositoryProvider);
  await repository.updateLastConnected(cameraId);
  ref.invalidate(cameraProvider(cameraId));
});
