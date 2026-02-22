import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String role,
  });

  Future<UserModel> getMe();

  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  // ─── Login ───────────────────────────────────────────────────────────────
  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      _assertSuccess(response);
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      _handleDioException(e);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  // ─── Register ────────────────────────────────────────────────────────────
  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'role': role,
        },
      );
      _assertSuccess(response);
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      _handleDioException(e);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  // ─── Get current user (session restore) ──────────────────────────────────
  @override
  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get('/auth/me');
      _assertSuccess(response);
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      _handleDioException(e);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  // ─── Logout ──────────────────────────────────────────────────────────────
  @override
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } on DioException catch (e) {
      // Best-effort: swallow 401 on logout (token already invalid)
      if (e.response?.statusCode != 401) _handleDioException(e);
    } catch (_) {
      // swallow
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────
  void _assertSuccess(Response response) {
    final code = response.statusCode ?? 0;
    if (code < 200 || code >= 300) {
      final msg = response.data?['message']?.toString() ?? 'Server error';
      throw ServerException(message: msg, statusCode: code);
    }
  }

  Never _handleDioException(DioException e) {
    final code = e.response?.statusCode;
    if (code == 401) throw const UnauthorizedException();
    final msg = e.response?.data?['message']?.toString() ??
        e.message ??
        'Network error';
    throw ServerException(message: msg, statusCode: code);
  }
}
