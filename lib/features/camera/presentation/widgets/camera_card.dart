import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../core/models/camera.dart';
import '../providers/camera_provider.dart';

class CameraCard extends ConsumerWidget {
  final Camera camera;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const CameraCard({
    Key? key,
    required this.camera,
    required this.onTap,
    required this.onEdit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(cameraStatusProvider(camera.id));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            border: Border.all(color: AppColors.borderLight),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              // Camera preview/status area
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Stack(
                  children: [
                    // Placeholder or actual stream
                    Center(
                      child: Icon(
                        Icons.videocam,
                        size: 60,
                        color: AppColors.textTertiary.withOpacity(0.3),
                      ),
                    ),

                    // Status indicator
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(camera.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              camera.status.name.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Favorite indicator
                    if (camera.isFavorite == true)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Icon(
                          Icons.favorite,
                          color: AppColors.error,
                          size: 24,
                        ),
                      ),
                  ],
                ),
              ),

              // Camera info
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      camera.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      camera.ipAddress ?? camera.rtspUrl,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),

                    // Action buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: onTap,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('View'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: onEdit,
                          color: AppColors.textSecondary,
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            camera.isFavorite == true
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: camera.isFavorite == true
                                ? AppColors.error
                                : AppColors.textSecondary,
                          ),
                          onPressed: () {
                            ref.read(
                              toggleFavoritProvider(camera.id),
                            );
                          },
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(StreamStatus status) {
    switch (status) {
      case StreamStatus.online:
        return AppColors.success;
      case StreamStatus.offline:
        return AppColors.error;
      case StreamStatus.connecting:
        return AppColors.warning;
      case StreamStatus.buffering:
        return AppColors.warning;
      case StreamStatus.error:
        return AppColors.error;
    }
  }
}
