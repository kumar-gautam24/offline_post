// lib/data/datasources/post_local_data_source.dart

import 'package:hive/hive.dart';

import '../../core/errors/exceptions.dart';
import '../models/post_model.dart';

/// Contract for local post caching.
abstract class PostLocalDataSource {
  /// Retrieves all cached posts from Hive.
  List<PostModel> getCachedPosts();

  /// Caches the given [posts].
  ///
  /// When [isRefresh] is `true`, clears the box before inserting.
  /// Posts are stored as JSON maps keyed by `post.id` to prevent duplicates.
  Future<void> cachePosts(List<PostModel> posts, {required bool isRefresh});
}

/// Hive-backed implementation storing posts as raw JSON maps.
class PostLocalDataSourceImpl implements PostLocalDataSource {
  final Box<Map> _box;

  const PostLocalDataSourceImpl(this._box);

  @override
  List<PostModel> getCachedPosts() {
    try {
      return _box.values
          .map((raw) => PostModel.fromJson(Map<String, dynamic>.from(raw)))
          .toList();
    } catch (e) {
      throw CacheException('Failed to read cached posts: $e');
    }
  }

  @override
  Future<void> cachePosts(
    List<PostModel> posts, {
    required bool isRefresh,
  }) async {
    try {
      if (isRefresh) {
        await _box.clear();
      }
      final postsMap = <String, Map<String, dynamic>>{
        for (final p in posts) p.id.toString(): p.toJson(),
      };
      await _box.putAll(postsMap);
    } catch (e) {
      throw CacheException('Failed to cache posts: $e');
    }
  }
}
