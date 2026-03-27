// lib/app/di/injection_container.dart

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/cache_keys.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/network_info.dart';
import '../../data/datasources/post_local_data_source.dart';
import '../../data/datasources/post_remote_data_source.dart';
import '../../data/repositories/post_repository_impl.dart';
import '../../domain/repositories/post_repository.dart';
import '../../domain/usecases/get_posts_usecase.dart';
import '../../presentation/features/posts/bloc/post_bloc.dart';

final sl = GetIt.instance;

/// Initializes all dependencies. Must be called before [runApp].
Future<void> initDependencies() async {
  // ── External ──
  sl.registerLazySingleton<Dio>(() => createDioClient());
  sl.registerLazySingleton<Connectivity>(() => Connectivity());

  // ── Core ──
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl<Connectivity>()),
  );

  // ── Hive ──
  await Hive.initFlutter();
  final postsBox = await Hive.openBox<Map>(CacheKeys.postsBoxName);

  // ── Data Sources ──
  sl.registerLazySingleton<PostRemoteDataSource>(
    () => PostRemoteDataSource(sl<Dio>()),
  );
  sl.registerLazySingleton<PostLocalDataSource>(
    () => PostLocalDataSourceImpl(postsBox),
  );

  // ── Repository ──
  sl.registerLazySingleton<PostRepository>(
    () => PostRepositoryImpl(
      remote: sl<PostRemoteDataSource>(),
      local: sl<PostLocalDataSource>(),
    ),
  );

  // ── Use Cases ──
  sl.registerLazySingleton<GetPostsUseCase>(
    () => GetPostsUseCase(sl<PostRepository>()),
  );

  // ── Bloc (factory — new instance per provision) ──
  sl.registerFactory<PostBloc>(
    () => PostBloc(
      getPostsUseCase: sl<GetPostsUseCase>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
}
