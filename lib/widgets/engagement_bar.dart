import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'glass_card.dart';
import 'interaction_buttons.dart';
import 'comment_section.dart';

class EngagementBar extends StatelessWidget {
  final String postId;
  final int likes;
  final int comments;

  const EngagementBar({
    super.key,
    required this.postId,
    this.likes = 0,
    this.comments = 0,
  });

  void _openComments(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, __) => CommentSection(postId: postId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          LikeButton(initialCount: likes),
          Row(
            children: [
              GestureDetector(
                onTap: () => _openComments(context),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    const Icon(Icons.chat_bubble_outline, color: AppColors.textSecondary, size: 22),
                    const SizedBox(width: 6),
                    Text(
                      '$comments',
                      style: AppTextStyles.bodyStrong.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              const BookmarkButton(),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.share_outlined, color: AppColors.textSecondary),
                onPressed: () {
                  // Implement share logic
                },
              ),
            ],
          )
        ],
      ),
    );
  }
}
