// lib/data/repositories/post_repository_impl.dart

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_local_data_source.dart';
import '../datasources/post_remote_data_source.dart';

/// Offline-first [PostRepository] implementation.
///
/// Always attempts remote fetch first. On [DioException], falls back to the
/// full local cache with [hasReachedMax] = `true`.
class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource _remote;
  final PostLocalDataSource _local;

  const PostRepositoryImpl({
    required PostRemoteDataSource remote,
    required PostLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  @override
  Future<Either<Failure, PostResult>> getPosts({
    required int page,
    required int limit,
  }) async {
    final start = (page - 1) * limit;
    final isRefresh = page == 1;

    try {
      final remotePosts = await _remote.getPosts(start, limit);
      await _local.cachePosts(remotePosts, isRefresh: isRefresh);

      final entities = remotePosts.map((m) => m.toEntity()).toList();
      final reachedMax = remotePosts.length < limit;

      return Right((
        posts: entities,
        hasReachedMax: reachedMax,
        isFromCache: false,
      ));
    } on DioException catch (e) {
      return _fallbackToCache(e.message ?? 'Network error');
    } catch (e) {
      // Catch SocketException or other unexpected errors
      return _fallbackToCache(e.toString());
    }
  }

  Future<Either<Failure, PostResult>> _fallbackToCache(
    String remoteError,
  ) async {
    try {
      final cached = _local.getCachedPosts();
      if (cached.isEmpty) {
        return const Left(CacheFailure('No cached data available'));
      }
      final entities = cached.map((m) => m.toEntity()).toList();
      return Right((posts: entities, hasReachedMax: true, isFromCache: true));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
