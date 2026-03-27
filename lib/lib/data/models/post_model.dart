// lib/data/models/post_model.dart

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/post.dart';

part 'post_model.freezed.dart';
part 'post_model.g.dart';

/// Data model for a post with JSON serialization via Freezed.
@freezed
abstract class PostModel with _$PostModel {
  const PostModel._();

  const factory PostModel({
    required int id,
    required int userId,
    required String title,
    required String body,
  }) = _PostModel;

  factory PostModel.fromJson(Map<String, dynamic> json) =>
      _$PostModelFromJson(json);

  /// Converts to domain [Post] entity.
  Post toEntity() => Post(id: id, userId: userId, title: title, body: body);

  /// Creates a [PostModel] from a domain [Post] entity.
  factory PostModel.fromEntity(Post post) => PostModel(
    id: post.id,
    userId: post.userId,
    title: post.title,
    body: post.body,
  );
}
