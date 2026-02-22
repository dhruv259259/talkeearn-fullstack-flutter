import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/host_entity.dart';
import '../models/host_model.dart';

abstract class DiscoveryRemoteDataSource {
  Future<List<HostModel>> getHosts({
    int page = 1,
    int pageSize = 20,
    String? query,
    List<String>? tags,
  });

  Future<HostModel> getHostById(String hostId);

  Future<HostModel> updateProfile({required String name, required String bio});

  Future<HostModel> updateRates({
    required double audioRate,
    required double videoRate,
    required double messageRate,
  });

  Future<HostModel> updateAvailability({required HostAvailability availability});
}

class DiscoveryRemoteDataSourceImpl implements DiscoveryRemoteDataSource {
  final Dio _dio;

  DiscoveryRemoteDataSourceImpl(this._dio);

  @override
  Future<List<HostModel>> getHosts({
    int page = 1,
    int pageSize = 20,
    String? query,
    List<String>? tags,
  }) async {
    try {
      final response = await _dio.get(
        '/hosts',
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
          if (query != null) 'query': query,
          if (tags != null) 'tags': tags.join(','),
        },
      );
      return (response.data as List)
          .map((e) => HostModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message']?.toString() ?? e.message ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<HostModel> getHostById(String hostId) async {
    try {
      final response = await _dio.get('/hosts/$hostId');
      return HostModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message']?.toString() ?? e.message ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<HostModel> updateProfile({
    required String name,
    required String bio,
  }) async {
    try {
      final response = await _dio.put(
        '/hosts/profile',
        data: {'name': name, 'bio': bio},
      );
      return HostModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message']?.toString() ?? e.message ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<HostModel> updateRates({
    required double audioRate,
    required double videoRate,
    required double messageRate,
  }) async {
    try {
      final response = await _dio.put(
        '/hosts/rates',
        data: {
          'audio_rate': audioRate,
          'video_rate': videoRate,
          'message_rate': messageRate,
        },
      );
      return HostModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message']?.toString() ?? e.message ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<HostModel> updateAvailability({
    required HostAvailability availability,
  }) async {
    try {
      final response = await _dio.put(
        '/hosts/availability',
        data: {'availability': availability.name},
      );
      return HostModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        message: e.response?.data?['message']?.toString() ?? e.message ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
