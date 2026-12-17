import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_info.dart';
import '../../domain/repositories/contacts_repository.dart';
import '../../data/datasources/local/app_database.dart';
import '../../data/datasources/remote/contacts_remote_datasource.dart';
import '../../data/repositories/contacts_repository_impl.dart';

/// Singleton Drift database provider.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Configured Dio HTTP client for `https://dummyjson.com`.
final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: const <String, dynamic>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );
});

/// Network connectivity provider backed by `connectivity_plus`.
final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return ConnectivityNetworkInfo(Connectivity());
});

/// Remote data source provider.
final contactsRemoteDataSourceProvider =
    Provider<ContactsRemoteDataSource>((ref) {
  return DioContactsRemoteDataSource(ref.watch(dioProvider));
});

/// Domain [ContactsRepository] provider.
final contactsRepositoryProvider = Provider<ContactsRepository>((ref) {
  return ContactsRepositoryImpl(
    database: ref.watch(appDatabaseProvider),
    remoteDataSource: ref.watch(contactsRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});
