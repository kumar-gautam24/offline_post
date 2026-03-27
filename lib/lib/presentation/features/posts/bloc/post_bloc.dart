// lib/presentation/features/posts/bloc/post_bloc.dart

import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/network_info.dart';
import '../../../../domain/usecases/get_posts_usecase.dart';
import 'post_event.dart';
import 'post_state.dart';

/// Manages post list state with pagination, offline support,
/// and automatic network recovery.
class PostBloc extends Bloc<PostEvent, PostState> {
  final GetPostsUseCase _getPostsUseCase;
  final NetworkInfo _networkInfo;
  late final StreamSubscription<bool> _connectivitySub;

  PostBloc({
    required GetPostsUseCase getPostsUseCase,
    required NetworkInfo networkInfo,
  }) : _getPostsUseCase = getPostsUseCase,
       _networkInfo = networkInfo,
       super(const PostState.initial()) {
    on<FetchPosts>(_onFetchPosts, transformer: droppable());
    on<RefreshPosts>(_onRefreshPosts, transformer: restartable());

    _connectivitySub = _networkInfo.onConnectionRestored.listen((restored) {
      if (restored && state.isOffline) {
        add(const RefreshPosts());
      }
    });
  }

  Future<void> _onFetchPosts(FetchPosts event, Emitter<PostState> emit) async {
    if (state.hasReachedMax) return;

    final nextPage = state.currentPage + 1;

    // Only show full-screen loading on first load
    if (state.posts.isEmpty) {
      emit(state.copyWith(status: PostStatus.loading));
    }

    final result = await _getPostsUseCase(
      page: nextPage,
      limit: ApiConstants.pageSize,
    );

    result.fold(
      (failure) {
        if (state.posts.isNotEmpty) {
          // Keep existing posts, surface error as message
          emit(
            state.copyWith(
              errorMessage: failure.message,
              isOffline: true,
              hasReachedMax: true,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: PostStatus.failure,
              errorMessage: failure.message,
            ),
          );
        }
      },
      (postResult) {
        emit(
          state.copyWith(
            status: PostStatus.success,
            posts: postResult.isFromCache
                ? postResult.posts
                : [...state.posts, ...postResult.posts],
            hasReachedMax: postResult.hasReachedMax,
            currentPage: postResult.isFromCache ? state.currentPage : nextPage,
            isOffline: postResult.isFromCache,
            errorMessage: null,
          ),
        );
      },
    );
  }

  Future<void> _onRefreshPosts(
    RefreshPosts event,
    Emitter<PostState> emit,
  ) async {
    // Silent refresh: do NOT emit loading if we have existing data
    if (state.posts.isEmpty) {
      emit(state.copyWith(status: PostStatus.loading));
    }

    final result = await _getPostsUseCase(
      page: 1,
      limit: ApiConstants.pageSize,
    );

    result.fold(
      (failure) {
        // Silent fail — keep existing posts visible
        if (state.posts.isEmpty) {
          emit(
            state.copyWith(
              status: PostStatus.failure,
              errorMessage: failure.message,
            ),
          );
        }
      },
      (postResult) {
        emit(
          state.copyWith(
            status: PostStatus.success,
            posts: postResult.posts,
            hasReachedMax: postResult.hasReachedMax,
            currentPage: 1,
            isOffline: false,
            errorMessage: null,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _connectivitySub.cancel();
    return super.close();
  }
}
