import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/router/app_router.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../camera/presentation/providers/camera_provider.dart';
import '../../../camera/presentation/widgets/camera_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cameraListAsync = ref.watch(cameraListProvider);
    final favoriteCamerasAsync = ref.watch(favoriteCamerasProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.goToSettings(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats section
            cameraListAsync.when(
              data: (cameras) {
                final onlineCount =
                    cameras.where((c) => c.status == StreamStatus.online).length;
                final offlineCount = cameras.length - onlineCount;

                return Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Total Cameras',
                        value: cameras.length.toString(),
                        icon: Icons.videocam,
                        color: AppColors.primary,
                      )
                          .animate()
                          .fadeIn(duration: const Duration(milliseconds: 400))
                          .slideY(begin: 0.3, end: 0),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Online',
                        value: onlineCount.toString(),
                        icon: Icons.check_circle,
                        color: AppColors.success,
                      )
                          .animate()
                          .fadeIn(
                            duration: const Duration(milliseconds: 400),
                            delay: const Duration(milliseconds: 100),
                          )
                          .slideY(begin: 0.3, end: 0),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Offline',
                        value: offlineCount.toString(),
                        icon: Icons.error,
                        color: AppColors.error,
                      )
                          .animate()
                          .fadeIn(
                            duration: const Duration(milliseconds: 400),
                            delay: const Duration(milliseconds: 200),
                          )
                          .slideY(begin: 0.3, end: 0),
                    ),
                  ],
                );
              },
              loading: () => const SizedBox(
                height: 100,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, st) => Center(
                child: Text('Error: $error'),
              ),
            ),
            const SizedBox(height: 32),

            // Favorite cameras section
            Text(
              'Favorites',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            favoriteCamerasAsync.when(
              data: (cameras) {
                if (cameras.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      border: Border.all(color: AppColors.borderLight),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 48,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No favorite cameras yet',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(
                        duration: const Duration(milliseconds: 400),
                        delay: const Duration(milliseconds: 300),
                      );
                }

                return SizedBox(
                  height: 220,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: cameras.length,
                    itemBuilder: (context, index) {
                      final camera = cameras[index];
                      return Container(
                        width: 300,
                        margin: EdgeInsets.only(
                          right: index < cameras.length - 1 ? 12 : 0,
                        ),
                        child: CameraCard(
                          camera: camera,
                          onTap: () => context.goToPlayer(camera.id),
                          onEdit: () =>
                              context.goToCameraConfig(camera.id),
                        )
                            .animate()
                            .fadeIn(
                              duration: const Duration(milliseconds: 400),
                              delay: Duration(milliseconds: 300 + index * 50),
                            )
                            .slideX(
                              begin: 0.3,
                              end: 0,
                              duration: const Duration(milliseconds: 400),
                              delay: Duration(
                                  milliseconds: 300 + index * 50),
                            ),
                      );
                    },
                  ),
                );
              },
              loading: () => const SizedBox(
                height: 220,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, st) => Center(
                child: Text('Error: $error'),
              ),
            ),
            const SizedBox(height: 32),

            // All cameras section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'All Cameras',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () => context.goToCameraList(),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            cameraListAsync.when(
              data: (cameras) {
                if (cameras.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      border: Border.all(color: AppColors.borderLight),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.videocam_off,
                            size: 48,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No cameras added yet',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => context.goToAddCamera(),
                            child: const Text('Add Camera'),
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(
                        duration: const Duration(milliseconds: 400),
                        delay: const Duration(milliseconds: 400),
                      );
                }

                return Column(
                  children: List.generate(
                    cameras.take(3).length,
                    (index) {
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
                            delay: Duration(
                                milliseconds: 400 + index * 50),
                          )
                          .slideY(
                            begin: 0.2,
                            end: 0,
                            duration: const Duration(milliseconds: 400),
                            delay: Duration(
                                milliseconds: 400 + index * 50),
                          );
                    },
                  ),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, st) => Center(
                child: Text('Error: $error'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border.all(color: AppColors.borderLight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
