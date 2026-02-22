import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final NetworkInfo _networkInfo;
  final DioClient _dioClient;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
    required NetworkInfo networkInfo,
    required DioClient dioClient,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo,
        _dioClient = dioClient;

  // ─── Login ───────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final userModel = await _remote.login(email: email, password: password);

      // Persist token & user
      if (userModel.token != null) {
        await _local.cacheToken(userModel.token!);
        _dioClient.setAuthToken(userModel.token!);
      }
      await _local.cacheUser(userModel);

      return Right(userModel);
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  // ─── Register ────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final userModel = await _remote.register(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      if (userModel.token != null) {
        await _local.cacheToken(userModel.token!);
        _dioClient.setAuthToken(userModel.token!);
      }
      await _local.cacheUser(userModel);

      return Right(userModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  // ─── Get current user (session restore) ──────────────────────────────────
  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    // 1. Try restoring from local cache first
    final cachedUser = await _local.getCachedUser();
    if (cachedUser == null) return const Right(null);

    // 2. Restore token into Dio header
    final token = await _local.getToken();
    if (token != null) {
      _dioClient.setAuthToken(token);
    }

    // 3. If online, validate token with server
    if (await _networkInfo.isConnected) {
      try {
        final freshUser = await _remote.getMe();
        await _local.cacheUser(freshUser);
        return Right(freshUser);
      } on UnauthorizedException {
        // Token expired — clear session
        await _local.clearAll();
        _dioClient.clearAuthToken();
        return const Right(null);
      } on ServerException catch (e) {
        // Server error — use cached user (offline-first)
        if (e.statusCode != null && e.statusCode! >= 500) {
          return Right(cachedUser);
        }
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
      } catch (_) {
        // Network issues — return cached
        return Right(cachedUser);
      }
    }

    // 4. Offline — return cached user
    return Right(cachedUser);
  }

  // ─── Logout ──────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // Best-effort server logout
      if (await _networkInfo.isConnected) {
        await _remote.logout();
      }
    } catch (_) {
      // Swallow errors — always clear locally
    }
    await _local.clearAll();
    _dioClient.clearAuthToken();
    return const Right(null);
  }

  // ─── Refresh token ────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, void>> refreshToken() async {
    // TODO: implement token-refresh endpoint
    return const Right(null);
  }

  // ─── Forgot password ──────────────────────────────────────────────────────
  @override
  Future<Either<Failure, void>> forgotPassword({required String email}) async {
    if (!await _networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      await _remote.logout(); // placeholder — replace with real endpoint
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }
}
