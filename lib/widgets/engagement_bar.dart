import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'glass_card.dart';
import 'interaction_buttons.dart';
import 'comment_section.dart';

class EngagementBar extends StatelessWidget {
  final String postId;
  final int likes;
  final int comments;
  final bool isAudioPlaying;
  final VoidCallback? onListen;

  const EngagementBar({
    super.key,
    required this.postId,
    this.likes = 0,
    this.comments = 0,
    this.isAudioPlaying = false,
    this.onListen,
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
        builder: (context, scrollController) => CommentSection(postId: postId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    final Color accent = isLight ? AppColors.darkCyanOnLight : AppColors.electricCyan;
    final Color secondary = Theme.of(context).textTheme.bodyMedium?.color ?? AppColors.textPrimary;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          LikeButton(initialCount: likes),
          Row(
            children: [
              if (onListen != null) ...[
                GestureDetector(
                  onTap: onListen,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isAudioPlaying ? accent : accent.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: accent.withValues(alpha: 0.3)),
                      boxShadow: isAudioPlaying ? [
                        BoxShadow(color: accent.withValues(alpha: 0.5), blurRadius: 12)
                      ] : [],
                    ),
                    child: Icon(
                      isAudioPlaying ? Icons.stop : Icons.volume_up,
                      color: isAudioPlaying ? Colors.black : accent,
                      size: 20
                    ),
                  ),
                ),
                const SizedBox(width: 16),
              ],
              GestureDetector(
                onTap: () => _openComments(context),
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Icon(Icons.chat_bubble_outline, color: secondary, size: 22),
                    const SizedBox(width: 6),
                    Text(
                      '$comments',
                      style: AppTextStyles.bodyStrong.copyWith(color: secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              const BookmarkButton(),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.share_outlined, color: secondary),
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
