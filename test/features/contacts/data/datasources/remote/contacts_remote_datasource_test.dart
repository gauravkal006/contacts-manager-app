import 'package:contacts_manager_app/core/error/app_failure.dart';
import 'package:contacts_manager_app/features/contacts/data/datasources/remote/contacts_remote_datasource.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late DioContactsRemoteDataSource dataSource;

  setUp(() {
    mockDio = MockDio();
    dataSource = DioContactsRemoteDataSource(mockDio);
  });

  group('DioContactsRemoteDataSource', () {
    test('fetchContacts parses ContactsResponseDto', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'limit': 20, 'skip': 0},
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/users'),
          statusCode: 200,
          data: {
            'users': [
              {
                'id': 1,
                'firstName': 'Emily',
                'lastName': 'Johnson',
                'email': 'emily@example.com',
                'phone': '123',
              },
            ],
            'total': 100,
            'skip': 0,
            'limit': 20,
          },
        ),
      );

      final result = await dataSource.fetchContacts(limit: 20, skip: 0);
      expect(result.total, 100);
      expect(result.users.single.firstName, 'Emily');
    });

    test('maps DioException connectionError to NetworkFailure', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          '/users',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/users'),
          type: DioExceptionType.connectionError,
        ),
      );

      expect(
        () => dataSource.fetchContacts(limit: 20, skip: 0),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('maps DioException timeout to TimeoutFailure', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          '/users',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/users'),
          type: DioExceptionType.receiveTimeout,
        ),
      );

      expect(
        () => dataSource.fetchContacts(limit: 20, skip: 0),
        throwsA(isA<TimeoutFailure>()),
      );
    });

    test('maps DioException 404 to NotFoundFailure and 500 to retryable ServerFailure',
        () async {
      when(() => mockDio.get<Map<String, dynamic>>('/users/999')).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/users/999'),
          type: DioExceptionType.badResponse,
          response: Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: '/users/999'),
            statusCode: 404,
          ),
        ),
      );

      await expectLater(
        dataSource.fetchContactById(999),
        throwsA(isA<NotFoundFailure>()),
      );

      when(() => mockDio.delete<Map<String, dynamic>>('/users/1')).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/users/1'),
          type: DioExceptionType.badResponse,
          response: Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: '/users/1'),
            statusCode: 503,
          ),
        ),
      );

      await expectLater(
        dataSource.deleteContact(1),
        throwsA(
          isA<ServerFailure>().having((f) => f.isRetryable, 'isRetryable', true),
        ),
      );
    });
  });
}
