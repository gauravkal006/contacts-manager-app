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

    test('searchContacts, createContact, and updateContact parse DTOs',
        () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          '/users/search',
          queryParameters: {'q': 'emily', 'limit': 20, 'skip': 0},
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/users/search'),
          statusCode: 200,
          data: {
            'users': [
              {'id': 1, 'firstName': 'Emily', 'lastName': 'Johnson'},
            ],
            'total': 1,
            'skip': 0,
            'limit': 20,
          },
        ),
      );

      final searchRes = await dataSource.searchContacts(query: 'emily');
      expect(searchRes.users.single.firstName, 'Emily');

      when(
        () => mockDio.post<Map<String, dynamic>>(
          '/users/add',
          data: {'firstName': 'Ada'},
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/users/add'),
          statusCode: 201,
          data: {'id': 209, 'firstName': 'Ada'},
        ),
      );

      final created = await dataSource.createContact({'firstName': 'Ada'});
      expect(created.id, 209);

      when(
        () => mockDio.put<Map<String, dynamic>>(
          '/users/1',
          data: {'firstName': 'Ada2'},
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/users/1'),
          statusCode: 200,
          data: {'id': 1, 'firstName': 'Ada2'},
        ),
      );

      final updated = await dataSource.updateContact(1, {'firstName': 'Ada2'});
      expect(updated.firstName, 'Ada2');
    });

    test('maps cancel and unknown DioException types cleanly', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          '/users/search',
          queryParameters: any(named: 'queryParameters'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/users/search'),
          type: DioExceptionType.cancel,
        ),
      );

      await expectLater(
        dataSource.searchContacts(query: 'q'),
        throwsA(isA<CancelledFailure>()),
      );

      when(() => mockDio.get<Map<String, dynamic>>('/users/1')).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/users/1'),
          type: DioExceptionType.unknown,
        ),
      );

      await expectLater(
        dataSource.fetchContactById(1),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });
}
