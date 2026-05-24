import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/camera/presentation/screens/add_camera_screen.dart';
import '../../features/camera/presentation/screens/camera_list_screen.dart';
import '../../features/camera/presentation/screens/camera_config_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/player/presentation/screens/player_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';

enum AppRoute {
  splash,
  login,
  dashboard,
  cameraList,
  addCamera,
  cameraConfig,
  player,
  settings,
}

final goRouterProvider = Provider((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: AppRoute.splash.name,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: AppRoute.login.name,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        name: AppRoute.dashboard.name,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/cameras',
        name: AppRoute.cameraList.name,
        builder: (context, state) => const CameraListScreen(),
      ),
      GoRoute(
        path: '/cameras/add',
        name: AppRoute.addCamera.name,
        builder: (context, state) => const AddCameraScreen(),
      ),
      GoRoute(
        path: '/cameras/:id/config',
        name: AppRoute.cameraConfig.name,
        builder: (context, state) {
          final cameraId = state.pathParameters['id'];
          return CameraConfigScreen(cameraId: cameraId ?? '');
        },
      ),
      GoRoute(
        path: '/player/:id',
        name: AppRoute.player.name,
        builder: (context, state) {
          final cameraId = state.pathParameters['id'];
          return PlayerScreen(cameraId: cameraId ?? '');
        },
      ),
      GoRoute(
        path: '/settings',
        name: AppRoute.settings.name,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    redirect: (context, state) {
      // Redirect logic will be handled in the auth flow
      return null;
    },
  );
});

// Helper extension for easier navigation
extension GoRouterExt on GoRouter {
  void goToSplash() => go('/splash');
  void goToLogin() => go('/login');
  void goToDashboard() => go('/dashboard');
  void goToCameraList() => go('/cameras');
  void goToAddCamera() => go('/cameras/add');
  void goToCameraConfig(String cameraId) => go('/cameras/$cameraId/config');
  void goToPlayer(String cameraId) => go('/player/$cameraId');
  void goToSettings() => go('/settings');
}
