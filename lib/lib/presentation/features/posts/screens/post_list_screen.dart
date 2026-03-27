// lib/presentation/features/posts/screens/post_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/extensions.dart';

import '../bloc/post_bloc.dart';
import '../bloc/post_event.dart';
import '../bloc/post_state.dart';
import '../widgets/error_view.dart';
import '../widgets/post_card.dart';
import '../widgets/post_shimmer.dart';
import 'post_detail_screen.dart';

/// Main screen displaying a paginated, filterable list of posts.
class PostListScreen extends StatefulWidget {
  const PostListScreen({super.key});

  @override
  State<PostListScreen> createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  final _scrollController = ScrollController();
  final ValueNotifier<int?> _selectedFilter = ValueNotifier<int?>(null);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<PostBloc>().add(const FetchPosts());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _selectedFilter.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom && _selectedFilter.value == null) {
      context.read<PostBloc>().add(const FetchPosts());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.8);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Posts', style: AppTextStyles.headlineMedium),
            ValueListenableBuilder<int?>(
              valueListenable: _selectedFilter,
              builder: (context, filterUserId, _) {
                return BlocBuilder<PostBloc, PostState>(
                  buildWhen: (prev, curr) =>
                      prev.posts.length != curr.posts.length,
                  builder: (context, state) {
                    if (state.posts.isEmpty) return const SizedBox.shrink();
                    final count = filterUserId == null
                        ? state.posts.length
                        : state.posts
                              .where((p) => p.userId == filterUserId)
                              .length;
                    final total = state.posts.length;
                    final suffix = filterUserId != null
                        ? ' from User $filterUserId'
                        : '';
                    return Text(
                      '$count of $total posts$suffix',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.secondaryText,
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
        actions: [
          BlocBuilder<PostBloc, PostState>(
            buildWhen: (prev, curr) => prev.isOffline != curr.isOffline,
            builder: (context, state) {
              if (!state.isOffline) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.only(right: Spacing.md),
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      color: AppColors.error,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Offline',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<PostBloc, PostState>(
        listenWhen: (prev, curr) =>
            prev.isOffline != curr.isOffline ||
            prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          if (state.isOffline && state.posts.isNotEmpty) {
            context.showSnackBar('Viewing offline data');
          }
          if (state.errorMessage != null &&
              state.posts.isNotEmpty &&
              state.status != PostStatus.failure) {
            context.showSnackBar(state.errorMessage!, isError: true);
          }
        },
        buildWhen: (prev, curr) =>
            prev.status != curr.status ||
            prev.posts.length != curr.posts.length ||
            prev.hasReachedMax != curr.hasReachedMax ||
            prev.isOffline != curr.isOffline,
        builder: (context, state) {
          return switch (state.status) {
            PostStatus.initial || PostStatus.loading when state.posts.isEmpty =>
              const PostShimmerList(),
            PostStatus.failure when state.posts.isEmpty => ErrorView(
              message: state.errorMessage ?? 'An unexpected error occurred',
              onRetry: () => context.read<PostBloc>().add(const FetchPosts()),
            ),
            _ => ValueListenableBuilder<int?>(
              valueListenable: _selectedFilter,
              builder: (context, selectedUserId, _) {
                final filteredPosts = selectedUserId == null
                    ? state.posts
                    : state.posts
                          .where((p) => p.userId == selectedUserId)
                          .toList();

                final availableUserIds =
                    state.posts.map((p) => p.userId).toSet().toList()..sort();

                return Column(
                  children: [
                    // ── Filter Chips ──
                    if (availableUserIds.length > 1)
                      _FilterChipBar(
                        userIds: availableUserIds,
                        selectedUserId: selectedUserId,
                        onSelected: (userId) {
                          _selectedFilter.value = userId;
                        },
                      ),
                    // ── Post List ──
                    Expanded(
                      child: RefreshIndicator(
                        color: AppColors.accent,
                        onRefresh: () async {
                          HapticFeedback.lightImpact();
                          context.read<PostBloc>().add(const RefreshPosts());
                          await context.read<PostBloc>().stream.firstWhere(
                            (s) =>
                                s.status == PostStatus.success ||
                                s.status == PostStatus.failure,
                          );
                        },
                        child: filteredPosts.isEmpty
                            ? _EmptyFilterView(
                                onClear: () {
                                  _selectedFilter.value = null;
                                },
                              )
                            : ListView.builder(
                                controller: _scrollController,
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: selectedUserId != null
                                    ? filteredPosts.length
                                    : (state.hasReachedMax
                                          ? filteredPosts.length
                                          : filteredPosts.length + 1),
                                padding: const EdgeInsets.only(
                                  top: Spacing.sm,
                                  bottom: Spacing.xl,
                                ),
                                itemBuilder: (context, index) {
                                  if (index >= filteredPosts.length) {
                                    return _BottomLoader(
                                      hasError: state.errorMessage != null,
                                      onRetry: () => context
                                          .read<PostBloc>()
                                          .add(const FetchPosts()),
                                    );
                                  }
                                  final post = filteredPosts[index];
                                  return PostCard(
                                    post: post,
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              PostDetailScreen(post: post),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
          };
        },
      ),
    );
  }
}

/// Horizontally scrollable bar of filter chips.
class _FilterChipBar extends StatelessWidget {
  final List<int> userIds;
  final int? selectedUserId;
  final ValueChanged<int?> onSelected;

  const _FilterChipBar({
    required this.userIds,
    required this.selectedUserId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.sm,
        ),
        itemCount: userIds.length + 1, // +1 for "All"
        separatorBuilder: (_, _) => const SizedBox(width: Spacing.sm),
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final userId = isAll ? null : userIds[index - 1];
          final isSelected = selectedUserId == userId;
          final label = isAll ? 'All' : 'User $userId';

          return FilterChip(
            label: Text(label),
            selected: isSelected,
            onSelected: (_) {
              if (!isSelected) {
                HapticFeedback.selectionClick();
                onSelected(userId);
              }
            },
            selectedColor: AppColors.accentLight,
            backgroundColor: AppColors.background,
            checkmarkColor: AppColors.accent,
            side: BorderSide(
              color: isSelected ? AppColors.accent : AppColors.divider,
              width: isSelected ? 1.5 : 0.5,
            ),
            labelStyle: AppTextStyles.labelSmall.copyWith(
              color: isSelected ? AppColors.accent : AppColors.primaryText,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          );
        },
      ),
    );
  }
}

/// Shown when a filter has no matching posts.
class _EmptyFilterView extends StatelessWidget {
  final VoidCallback onClear;

  const _EmptyFilterView({required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.filter_list_off_rounded,
            size: 48,
            color: AppColors.secondaryText.withValues(alpha: 0.5),
          ),
          const SizedBox(height: Spacing.md),
          Text(
            'No posts for this user',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: Spacing.md),
          TextButton(
            onPressed: onClear,
            style: TextButton.styleFrom(foregroundColor: AppColors.accent),
            child: const Text('Show All Posts'),
          ),
        ],
      ),
    );
  }
}

class _BottomLoader extends StatelessWidget {
  final bool hasError;
  final VoidCallback onRetry;

  const _BottomLoader({required this.hasError, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    if (hasError) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.md),
        child: Center(
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: Text('Tap to retry', style: AppTextStyles.labelSmall),
            style: TextButton.styleFrom(foregroundColor: AppColors.accent),
          ),
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: Spacing.md),
      child: Center(
        child: SizedBox(
          height: 24,
          width: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.accent,
          ),
        ),
      ),
    );
  }
}
