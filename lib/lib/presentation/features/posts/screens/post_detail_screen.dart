// lib/presentation/features/posts/screens/post_detail_screen.dart

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/entities/post.dart';

/// Detail screen displaying full post content with Hero animations.
class PostDetailScreen extends StatelessWidget {
  final Post post;

  const PostDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 120,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.primaryText,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(
                left: 56,
                right: Spacing.md,
                bottom: Spacing.md,
              ),
              title: Text(
                'Post #${post.id}',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.primaryText,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.md,
                      vertical: Spacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 16,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: Spacing.sm),
                        Text(
                          'User ${post.userId}',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Spacing.lg),
                  // Title with Hero
                  Hero(
                    tag: 'post_title_${post.id}',
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        post.title,
                        style: AppTextStyles.headlineMedium,
                      ),
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  const Divider(),
                  const SizedBox(height: Spacing.md),
                  // Body
                  Text(post.body, style: AppTextStyles.bodyLarge),
                  const SizedBox(height: Spacing.xl),
                  // Post metadata card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Spacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                      border: Border.all(color: AppColors.divider, width: 0.5),
                    ),
                    child: Row(
                      children: [
                        _MetaItem(
                          icon: Icons.tag_rounded,
                          label: 'Post ID',
                          value: '${post.id}',
                        ),
                        const SizedBox(width: Spacing.lg),
                        _MetaItem(
                          icon: Icons.person_rounded,
                          label: 'User ID',
                          value: '${post.userId}',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetaItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.secondaryText),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.labelSmall),
            Text(
              value,
              style: AppTextStyles.titleMedium.copyWith(fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }
}
