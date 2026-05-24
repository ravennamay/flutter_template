import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_vlc_player/flutter_vlc_player.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../core/models/camera.dart';
import '../../../camera/presentation/providers/camera_provider.dart';
import '../../data/rtsp_player_service.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  final String cameraId;

  const PlayerScreen({
    Key? key,
    required this.cameraId,
  }) : super(key: key);

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late RtspPlayerService _playerService;
  bool _showControls = true;
  bool _isMuted = false;
  int _volume = 80;
  bool _isFullscreen = false;

  @override
  void initState() {
    super.initState();
    _playerService = RtspPlayerService();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      await _playerService.initialize();
      
      final camera = await ref.read(cameraProvider(widget.cameraId).future);
      if (camera != null && mounted) {
        await _playerService.playCamera(camera);
        ref.read(lastConnectedProvider(widget.cameraId));
      }
    } catch (e) {
      _showError('Failed to initialize player: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
  }

  void _toggleFullscreen() {
    setState(() => _isFullscreen = !_isFullscreen);
  }

  @override
  void dispose() {
    _playerService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cameraAsync = ref.watch(cameraProvider(widget.cameraId));

    return cameraAsync.when(
      data: (camera) {
        if (camera == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Camera Not Found')),
            body: const Center(
              child: Text('Camera not found'),
            ),
          );
        }

        return _buildPlayerScreen(context, camera);
      },
      loading: () => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, st) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildPlayerScreen(BuildContext context, Camera camera) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _isFullscreen
          ? null
          : AppBar(
              title: Text(camera.name),
              actions: [
                StreamBuilder<StreamStatus>(
                  stream: _playerService.streamStatusStream,
                  initialData: StreamStatus.offline,
                  builder: (context, snapshot) {
                    final status = snapshot.data ?? StreamStatus.offline;
                    final color = _statusColor(status);
                    
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            border: Border.all(color: color),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                status.name.toUpperCase(),
                                style: TextStyle(
                                  color: color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          children: [
            // Video player
            VlcPlayer(
              controller: _playerService.controller,
              aspectRatio: 16 / 9,
              placeholder: Container(
                color: AppColors.surfaceLight,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),

            // Controls overlay
            if (_showControls)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top controls
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.4),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back),
                              onPressed: () => context.pop(),
                              color: Colors.white,
                            ),
                            Text(
                              camera.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.fullscreen),
                              onPressed: _toggleFullscreen,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),

                      // Bottom controls
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.4),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Volume control
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      _isMuted
                                          ? Icons.volume_off
                                          : Icons.volume_up,
                                      color: Colors.white,
                                    ),
                                    onPressed: () async {
                                      setState(() => _isMuted = !_isMuted);
                                      await _playerService.setMute(_isMuted);
                                    },
                                  ),
                                  Expanded(
                                    child: Slider(
                                      value: _volume.toDouble(),
                                      min: 0,
                                      max: 100,
                                      onChanged: (value) async {
                                        setState(() => _volume = value.toInt());
                                        await _playerService
                                            .setVolume(_volume);
                                      },
                                    ),
                                  ),
                                  Text(
                                    '$_volume%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Action buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.screenshot_monitor),
                                  onPressed: () {
                                    // Screenshot functionality
                                  },
                                  color: Colors.white,
                                  tooltip: 'Screenshot',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.fiber_manual_record),
                                  onPressed: () {
                                    // Recording functionality
                                  },
                                  color: Colors.white,
                                  tooltip: 'Record',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.info_outline),
                                  onPressed: () {
                                    // Show stream info
                                  },
                                  color: Colors.white,
                                  tooltip: 'Info',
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
          ],
        ),
      ),
    );
  }

  Color _statusColor(StreamStatus status) {
    switch (status) {
      case StreamStatus.online:
        return AppColors.success;
      case StreamStatus.offline:
        return AppColors.error;
      case StreamStatus.connecting:
      case StreamStatus.buffering:
        return AppColors.warning;
      case StreamStatus.error:
        return AppColors.error;
    }
  }
}
