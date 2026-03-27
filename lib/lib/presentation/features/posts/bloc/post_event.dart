// lib/presentation/features/posts/bloc/post_event.dart

import 'package:equatable/equatable.dart';

/// Events for [PostBloc].
sealed class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object> get props => [];
}

/// Triggered to fetch the next page of posts.
final class FetchPosts extends PostEvent {
  const FetchPosts();
}

/// Triggered on pull-to-refresh or auto-network-recovery.
final class RefreshPosts extends PostEvent {
  const RefreshPosts();
}
