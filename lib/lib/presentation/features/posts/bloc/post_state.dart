// lib/presentation/features/posts/bloc/post_state.dart

import 'package:equatable/equatable.dart';

import '../../../../domain/entities/post.dart';

/// Possible statuses for the post list.
enum PostStatus { initial, loading, success, failure }

/// Immutable state for [PostBloc].
class PostState extends Equatable {
  final PostStatus status;
  final List<Post> posts;
  final bool hasReachedMax;
  final bool isOffline;
  final String? errorMessage;
  final int currentPage;

  const PostState({
    this.status = PostStatus.initial,
    this.posts = const [],
    this.hasReachedMax = false,
    this.isOffline = false,
    this.errorMessage,
    this.currentPage = 0,
  });

  /// Initial state.
  const PostState.initial() : this();

  PostState copyWith({
    PostStatus? status,
    List<Post>? posts,
    bool? hasReachedMax,
    bool? isOffline,
    String? errorMessage,
    int? currentPage,
  }) {
    return PostState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isOffline: isOffline ?? this.isOffline,
      errorMessage: errorMessage,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    posts,
    hasReachedMax,
    isOffline,
    errorMessage,
    currentPage,
  ];
}
