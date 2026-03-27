// lib/domain/usecases/get_posts_usecase.dart

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../repositories/post_repository.dart';

/// Retrieves a paginated list of posts.
class GetPostsUseCase {
  final PostRepository _repository;

  const GetPostsUseCase(this._repository);

  Future<Either<Failure, PostResult>> call({
    required int page,
    required int limit,
  }) {
    return _repository.getPosts(page: page, limit: limit);
  }
}
