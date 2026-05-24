import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../exceptions/app_exceptions.dart';
import '../models/app_user.dart';
import 'dart:convert';

class SecureStorageService {
  static const String _authTokenKey = 'auth_token';
  static const String _userKey = 'app_user';
  static const String _cameraCredentialsPrefix = 'camera_creds_';

  final FlutterSecureStorage _storage;

  SecureStorageService({
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveAuthToken(String token) async {
    try {
      await _storage.write(key: _authTokenKey, value: token);
    } catch (e) {
      throw SecurityException(
        message: 'Failed to save authentication token',
        originalError: e,
      );
    }
  }

  Future<String?> getAuthToken() async {
    try {
      return await _storage.read(key: _authTokenKey);
    } catch (e) {
      throw SecurityException(
        message: 'Failed to read authentication token',
        originalError: e,
      );
    }
  }

  Future<void> saveUser(AppUser user) async {
    try {
      final json = jsonEncode(user.toJson());
      await _storage.write(key: _userKey, value: json);
    } catch (e) {
      throw SecurityException(
        message: 'Failed to save user data',
        originalError: e,
      );
    }
  }

  Future<AppUser?> getUser() async {
    try {
      final json = await _storage.read(key: _userKey);
      if (json == null) return null;
      return AppUser.fromJson(jsonDecode(json));
    } catch (e) {
      throw SecurityException(
        message: 'Failed to read user data',
        originalError: e,
      );
    }
  }

  Future<void> saveCameraCredentials(
    String cameraId, {
    required String username,
    required String password,
  }) async {
    try {
      final credentials = AuthCredentials(
        username: username,
        password: password,
      );
      final json = jsonEncode(credentials.toJson());
      await _storage.write(
        key: '$_cameraCredentialsPrefix$cameraId',
        value: json,
      );
    } catch (e) {
      throw SecurityException(
        message: 'Failed to save camera credentials',
        originalError: e,
      );
    }
  }

  Future<AuthCredentials?> getCameraCredentials(String cameraId) async {
    try {
      final json = await _storage.read(
        key: '$_cameraCredentialsPrefix$cameraId',
      );
      if (json == null) return null;
      return AuthCredentials.fromJson(jsonDecode(json));
    } catch (e) {
      throw SecurityException(
        message: 'Failed to read camera credentials',
        originalError: e,
      );
    }
  }

  Future<void> deleteCameraCredentials(String cameraId) async {
    try {
      await _storage.delete(key: '$_cameraCredentialsPrefix$cameraId');
    } catch (e) {
      throw SecurityException(
        message: 'Failed to delete camera credentials',
        originalError: e,
      );
    }
  }

  Future<void> clear() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      throw SecurityException(
        message: 'Failed to clear secure storage',
        originalError: e,
      );
    }
  }
}
