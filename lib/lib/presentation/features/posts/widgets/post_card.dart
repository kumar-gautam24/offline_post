// lib/presentation/features/posts/widgets/post_card.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../domain/entities/post.dart';

/// A card displaying a post's title and body preview.
///
/// Uses [Hero] animation on the title text for a smooth transition
/// to [PostDetailScreen].
class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onTap;

  const PostCard({super.key, required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.sm / 2,
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(color: AppColors.divider, width: 0.5),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // Accent strip
                  Container(
                    width: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(AppTheme.cardRadius),
                        bottomLeft: Radius.circular(AppTheme.cardRadius),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(Spacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // User badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Spacing.sm,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'User ${post.userId}',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: Spacing.sm),
                          // Title with Hero
                          Hero(
                            tag: 'post_title_${post.id}',
                            flightShuttleBuilder:
                                (_, animation, _, fromCtx, toCtx) {
                                  return AnimatedBuilder(
                                    animation: animation,
                                    builder: (context, _) {
                                      return Material(
                                        color: Colors.transparent,
                                        child: Text(
                                          post.title,
                                          style: TextStyle.lerp(
                                            AppTextStyles.titleMedium,
                                            AppTextStyles.headlineMedium,
                                            animation.value,
                                          ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    },
                                  );
                                },
                            child: Material(
                              color: Colors.transparent,
                              child: Text(
                                post.title,
                                style: AppTextStyles.titleMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(height: Spacing.sm / 2),
                          // Body preview
                          Text(
                            post.body,
                            style: AppTextStyles.bodyMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(right: Spacing.md),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.secondaryText,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
