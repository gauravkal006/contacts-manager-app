import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_info.dart';
import '../../domain/entities/pending_operation.dart';
import '../../domain/repositories/contacts_repository.dart';
import '../../data/datasources/local/app_database.dart';
import '../../data/datasources/remote/contacts_remote_datasource.dart';
import '../../data/repositories/contacts_repository_impl.dart';
import '../../data/sync/sync_engine.dart';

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

/// Background [SyncEngine] provider started automatically with the app.
final syncEngineProvider = Provider<SyncEngine>((ref) {
  final engine = SyncEngine(
    database: ref.watch(appDatabaseProvider),
    remoteDataSource: ref.watch(contactsRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  )..start();
  ref.onDispose(engine.dispose);
  return engine;
});

/// Domain [ContactsRepository] provider.
final contactsRepositoryProvider = Provider<ContactsRepository>((ref) {
  return ContactsRepositoryImpl(
    database: ref.watch(appDatabaseProvider),
    remoteDataSource: ref.watch(contactsRemoteDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
    onMutationQueued: () => unawaited(ref.read(syncEngineProvider).syncNow()),
  );
});

/// Watches all queued offline operations from the local database.
final pendingOperationsStreamProvider =
    StreamProvider<List<PendingOperation>>((ref) {
  return ref.watch(contactsRepositoryProvider).watchPendingOperations();
});

/// Watches whether [SyncEngine] is currently running a sync pass.
final isSyncingStreamProvider = StreamProvider<bool>((ref) {
  return ref.watch(syncEngineProvider).isSyncingStream;
});

/// Action callbacks for triggering or retrying background sync from the UI.
final syncNowActionProvider = Provider<Future<void> Function()>((ref) {
  return () => ref.read(syncEngineProvider).syncNow();
});

/// Action callback for retrying failed sync operations from the UI.
final retryFailedSyncActionProvider = Provider<Future<void> Function()>((ref) {
  return () => ref.read(syncEngineProvider).retryFailed();
});
