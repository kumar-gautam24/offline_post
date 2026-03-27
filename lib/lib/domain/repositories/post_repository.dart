// lib/domain/repositories/post_repository.dart

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/post.dart';

/// Result type for paginated post fetching.
/// [isFromCache] signals that the result is a full cache dump (offline fallback).
typedef PostResult = ({List<Post> posts, bool hasReachedMax, bool isFromCache});

/// Contract for post data access.
abstract class PostRepository {
  /// Fetches posts with pagination.
  ///
  /// Returns [PostResult] on success or [Failure] on error.
  /// When offline and serving cached data, [hasReachedMax] is `true`.
  Future<Either<Failure, PostResult>> getPosts({
    required int page,
    required int limit,
  });
}
