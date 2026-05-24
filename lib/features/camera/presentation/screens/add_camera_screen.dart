import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../core/models/camera.dart';
import '../providers/camera_provider.dart';

class AddCameraScreen extends ConsumerStatefulWidget {
  const AddCameraScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AddCameraScreen> createState() => _AddCameraScreenState();
}

class _AddCameraScreenState extends ConsumerState<AddCameraScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ipController = TextEditingController();
  final _rtspUrlController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _showPassword = false;
  bool _isLoading = false;
  bool _enableHardwareAccel = true;
  bool _enableAudio = false;

  @override
  void dispose() {
    _nameController.dispose();
    _ipController.dispose();
    _rtspUrlController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _addCamera() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final camera = Camera(
        id: 'camera_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text,
        rtspUrl: _rtspUrlController.text,
        ipAddress: _ipController.text,
        username: _usernameController.text.isEmpty ? null : _usernameController.text,
        password: _passwordController.text.isEmpty ? null : _passwordController.text,
        enableAudio: _enableAudio,
        enableHardwareAcceleration: _enableHardwareAccel,
      );

      await ref.read(addCameraProvider(camera).future);

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      _showError('Failed to add camera: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add Camera'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic info section
              Text(
                'Basic Information',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameController,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  hintText: 'Camera Name',
                  prefixIcon: Icon(Icons.videocam),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _ipController,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  hintText: 'IP Address (optional)',
                  prefixIcon: Icon(Icons.router),
                ),
              ),
              const SizedBox(height: 24),

              // RTSP Configuration
              Text(
                'RTSP Configuration',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _rtspUrlController,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  hintText: 'rtsp://192.168.1.100:554/stream',
                  prefixIcon: Icon(Icons.link),
                  helperText: 'Full RTSP stream URL',
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'RTSP URL is required';
                  }
                  if (!value!.startsWith('rtsp://')) {
                    return 'URL must start with rtsp://';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Credentials
              Text(
                'Credentials (Optional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _usernameController,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  hintText: 'Username',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _passwordController,
                enabled: !_isLoading,
                obscureText: !_showPassword,
                decoration: InputDecoration(
                  hintText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _showPassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() => _showPassword = !_showPassword);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Advanced settings
              Text(
                'Advanced Settings',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),

              SwitchListTile(
                title: const Text('Hardware Acceleration'),
                subtitle: const Text('Improves performance'),
                value: _enableHardwareAccel,
                onChanged: (value) {
                  setState(() => _enableHardwareAccel = value);
                },
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 8),

              SwitchListTile(
                title: const Text('Enable Audio'),
                subtitle: const Text('Stream audio from camera'),
                value: _enableAudio,
                onChanged: (value) {
                  setState(() => _enableAudio = value);
                },
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 32),

              // Add button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _addCamera,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Add Camera'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
