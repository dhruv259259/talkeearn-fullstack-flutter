import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> cacheToken(String token);
  Future<String?> getToken();
  Future<void> clearAll();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SecureStorageService _storage;

  AuthLocalDataSourceImpl(this._storage);

  // ─── Cache user (serialised as JSON string) ───────────────────────────────
  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      await _storage.write(
        key: StorageKeys.userJson,
        value: user.toJsonString(),
      );
      await _storage.write(key: StorageKeys.userId, value: user.id);
      await _storage.write(key: StorageKeys.userRole, value: user.role);
    } catch (_) {
      throw const CacheException(message: 'Failed to cache user.');
    }
  }

  // ─── Get cached user ─────────────────────────────────────────────────────
  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final jsonString = await _storage.read(key: StorageKeys.userJson);
      if (jsonString == null) return null;
      return UserModel.fromJsonString(jsonString);
    } catch (_) {
      return null;
    }
  }

  // ─── Cache JWT token ─────────────────────────────────────────────────────
  @override
  Future<void> cacheToken(String token) async {
    try {
      await _storage.write(key: StorageKeys.accessToken, value: token);
    } catch (_) {
      throw const CacheException(message: 'Failed to cache token.');
    }
  }

  // ─── Get stored token ────────────────────────────────────────────────────
  @override
  Future<String?> getToken() async {
    return _storage.read(key: StorageKeys.accessToken);
  }

  // ─── Clear all session data ──────────────────────────────────────────────
  @override
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
