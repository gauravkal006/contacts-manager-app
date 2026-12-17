import 'package:dio/dio.dart';

import '../../../../../core/error/app_failure.dart';
import '../../models/contact_dto.dart';
import '../../models/contacts_response_dto.dart';

/// Remote API contract for DummyJSON `/users` endpoints.
abstract interface class ContactsRemoteDataSource {
  Future<ContactsResponseDto> fetchContacts({
    required int limit,
    required int skip,
  });

  Future<ContactsResponseDto> searchContacts({
    required String query,
    int limit = 20,
    int skip = 0,
    CancelToken? cancelToken,
  });

  Future<ContactDto> fetchContactById(int serverId);

  Future<ContactDto> createContact(Map<String, dynamic> payload);

  Future<ContactDto> updateContact(int serverId, Map<String, dynamic> payload);

  Future<void> deleteContact(int serverId);
}

/// Dio-backed implementation of [ContactsRemoteDataSource].
class DioContactsRemoteDataSource implements ContactsRemoteDataSource {
  DioContactsRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<ContactsResponseDto> fetchContacts({
    required int limit,
    required int skip,
  }) async {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/users',
        queryParameters: <String, dynamic>{
          'limit': limit,
          'skip': skip,
        },
      );
      return ContactsResponseDto.fromJson(_requireMap(response.data));
    });
  }

  @override
  Future<ContactsResponseDto> searchContacts({
    required String query,
    int limit = 20,
    int skip = 0,
    CancelToken? cancelToken,
  }) async {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/users/search',
        queryParameters: <String, dynamic>{
          'q': query,
          'limit': limit,
          'skip': skip,
        },
        cancelToken: cancelToken,
      );
      return ContactsResponseDto.fromJson(_requireMap(response.data));
    });
  }

  @override
  Future<ContactDto> fetchContactById(int serverId) async {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>('/users/$serverId');
      return ContactDto.fromJson(_requireMap(response.data));
    });
  }

  @override
  Future<ContactDto> createContact(Map<String, dynamic> payload) async {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/users/add',
        data: payload,
      );
      return ContactDto.fromJson(_requireMap(response.data));
    });
  }

  @override
  Future<ContactDto> updateContact(
    int serverId,
    Map<String, dynamic> payload,
  ) async {
    return _guard(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        '/users/$serverId',
        data: payload,
      );
      return ContactDto.fromJson(_requireMap(response.data));
    });
  }

  @override
  Future<void> deleteContact(int serverId) async {
    return _guard(() async {
      await _dio.delete<Map<String, dynamic>>('/users/$serverId');
    });
  }

  static Map<String, dynamic> _requireMap(Map<String, dynamic>? data) {
    if (data == null) {
      throw const ServerFailure('Empty response from server.', isRetryable: true);
    }
    return data;
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppFailure {
      rethrow;
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on FormatException catch (e) {
      throw ServerFailure('Invalid server response: ${e.message}');
    } catch (e) {
      throw UnknownFailure(e.toString());
    }
  }

  static AppFailure _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.cancel:
        return const CancelledFailure();
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badCertificate:
        return const ServerFailure('SSL certificate error.');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        if (status == 404) {
          return const NotFoundFailure('Contact not found on server.');
        }
        final retryable = status != null && (status >= 500 || status == 429);
        return ServerFailure(
          'Server error (${status ?? 'unknown'}).',
          statusCode: status,
          isRetryable: retryable,
        );
      case DioExceptionType.unknown:
        return const NetworkFailure();
    }
  }
}
