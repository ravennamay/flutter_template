import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/app_user.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../data/auth_repository.dart';

final secureStorageProvider = Provider((ref) => SecureStorageService());

final authRepositoryProvider = Provider((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthRepositoryImpl(secureStorage);
});

final currentUserProvider = StreamProvider((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.currentUserStream;
});

final isAuthenticatedProvider = Provider((ref) {
  final userAsync = ref.watch(currentUserProvider);
  return userAsync.whenData((user) => user != null).value ?? false;
});

// Login notifier
final loginProvider = FutureProvider.family<AppUser, (String, String)>(
  (ref, credentials) async {
    final authRepository = ref.watch(authRepositoryProvider);
    final user = await authRepository.login(
      credentials.$1,
      credentials.$2,
    );
    ref.invalidate(currentUserProvider);
    return user;
  },
);

// Logout provider
final logoutProvider = FutureProvider((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  await authRepository.logout();
  ref.invalidate(currentUserProvider);
});

// Biometric providers
final enableBiometricProvider = FutureProvider((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  await authRepository.enableBiometric();
  ref.invalidate(currentUserProvider);
});

final disableBiometricProvider = FutureProvider((ref) async {
  final authRepository = ref.watch(authRepositoryProvider);
  await authRepository.disableBiometric();
  ref.invalidate(currentUserProvider);
});
