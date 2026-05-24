import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/router/app_router.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../core/models/camera.dart';
import '../providers/camera_provider.dart';
import '../widgets/camera_card.dart';

class CameraListScreen extends ConsumerStatefulWidget {
  const CameraListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CameraListScreen> createState() => _CameraListScreenState();
}

class _CameraListScreenState extends ConsumerState<CameraListScreen> {
  final _searchController = TextEditingController();
  bool _showFavoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camerasAsync = _showFavoritesOnly
        ? ref.watch(favoriteCamerasProvider)
        : ref.watch(filteredCamerasProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cameras'),
        actions: [
          IconButton(
            icon: Icon(
              _showFavoritesOnly ? Icons.favorite : Icons.favorite_border,
              color: _showFavoritesOnly
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
            onPressed: () {
              setState(() => _showFavoritesOnly = !_showFavoritesOnly);
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.goToSettings(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.goToAddCamera(),
        label: const Text('Add Camera'),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                ref.read(cameraSearchProvider.notifier).state = value;
              },
              decoration: InputDecoration(
                hintText: 'Search cameras...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textTertiary,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(cameraSearchProvider.notifier).state = '';
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Camera list
          Expanded(
            child: camerasAsync.when(
              data: (cameras) {
                if (cameras.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.surfaceLight,
                          ),
                          child: const Icon(
                            Icons.videocam_off,
                            size: 40,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No Cameras',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add your first camera to get started',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: cameras.length,
                  itemBuilder: (context, index) {
                    final camera = cameras[index];
                    return CameraCard(
                      camera: camera,
                      onTap: () => context.goToPlayer(camera.id),
                      onEdit: () =>
                          context.goToCameraConfig(camera.id),
                    )
                        .animate()
                        .fadeIn(
                          duration: const Duration(milliseconds: 400),
                          delay: Duration(milliseconds: index * 50),
                        )
                        .slideY(
                          begin: 0.2,
                          end: 0,
                          duration: const Duration(milliseconds: 400),
                          delay: Duration(milliseconds: index * 50),
                        );
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, st) => Center(
                child: Text('Error: $error'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
