import '../../../core/exceptions/app_exceptions.dart';
import '../../../core/models/app_user.dart';
import '../../../core/storage/secure_storage.dart';
import 'dart:async';

abstract class AuthRepository {
  Future<AppUser> login(String username, String password);
  Future<void> logout();
  Future<AppUser?> getCurrentUser();
  Future<void> updateUser(AppUser user);
  Future<void> enableBiometric();
  Future<void> disableBiometric();
  Stream<AppUser?> get currentUserStream;
}

class AuthRepositoryImpl implements AuthRepository {
  final SecureStorageService _secureStorage;

  final StreamController<AppUser?> _userStreamController =
      StreamController<AppUser?>.broadcast();

  // Hardcoded credentials for local auth (in production, use backend)
  static const String _defaultUsername = 'admin';
  static const String _defaultPassword = 'admin123';

  AuthRepositoryImpl(this._secureStorage) {
    _loadCurrentUser();
  }

  @override
  Future<AppUser> login(String username, String password) async {
    try {
      // Validate credentials
      if (username != _defaultUsername || password != _defaultPassword) {
        throw AuthException(message: 'Invalid credentials');
      }

      // Create user object
      final user = AppUser(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        username: username,
        lastLogin: DateTime.now(),
        hasBiometricEnabled: false,
      );

      // Save user and token
      await _secureStorage.saveUser(user);
      await _secureStorage.saveAuthToken('token_${user.id}');

      _userStreamController.add(user);

      return user;
    } catch (e) {
      throw AuthException(
        message: 'Login failed',
        originalError: e,
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _secureStorage.clear();
      _userStreamController.add(null);
    } catch (e) {
      throw AuthException(
        message: 'Logout failed',
        originalError: e,
      );
    }
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    try {
      return await _secureStorage.getUser();
    } catch (e) {
      throw AuthException(
        message: 'Failed to get current user',
        originalError: e,
      );
    }
  }

  @override
  Future<void> updateUser(AppUser user) async {
    try {
      await _secureStorage.saveUser(user);
      _userStreamController.add(user);
    } catch (e) {
      throw AuthException(
        message: 'Failed to update user',
        originalError: e,
      );
    }
  }

  @override
  Future<void> enableBiometric() async {
    try {
      final user = await getCurrentUser();
      if (user == null) {
        throw AuthException(message: 'User not found');
      }
      await updateUser(user.copyWith(hasBiometricEnabled: true));
    } catch (e) {
      throw AuthException(
        message: 'Failed to enable biometric',
        originalError: e,
      );
    }
  }

  @override
  Future<void> disableBiometric() async {
    try {
      final user = await getCurrentUser();
      if (user == null) {
        throw AuthException(message: 'User not found');
      }
      await updateUser(user.copyWith(hasBiometricEnabled: false));
    } catch (e) {
      throw AuthException(
        message: 'Failed to disable biometric',
        originalError: e,
      );
    }
  }

  @override
  Stream<AppUser?> get currentUserStream => _userStreamController.stream;

  Future<void> _loadCurrentUser() async {
    try {
      final user = await getCurrentUser();
      _userStreamController.add(user);
    } catch (e) {
      _userStreamController.addError(e);
    }
  }

  void dispose() {
    _userStreamController.close();
  }
}
