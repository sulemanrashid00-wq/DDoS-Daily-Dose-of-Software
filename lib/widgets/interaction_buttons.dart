import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';

class LikeButton extends StatefulWidget {
  final int initialCount;
  final VoidCallback? onLike;

  const LikeButton({super.key, this.initialCount = 0, this.onLike});

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> with SingleTickerProviderStateMixin {
  late int count;
  bool isLiked = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    count = widget.initialCount;
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 50),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleLike() {
    HapticFeedback.mediumImpact();
    setState(() {
      isLiked = !isLiked;
      count += isLiked ? 1 : -1;
    });
    if (isLiked) {
      _controller.forward(from: 0.0);
    }
    widget.onLike?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    final Color neon = isLight ? AppColors.lightAccent : AppColors.neonAmber;
    final Color secondary = isLight ? AppColors.lightTextSecondary : AppColors.textSecondary;

    return GestureDetector(
      onTap: _toggleLike,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isLiked ? Icons.local_fire_department : Icons.local_fire_department_outlined,
                  color: isLiked ? neon : secondary,
                  size: 24,
                  shadows: isLiked
                      ? [BoxShadow(color: neon.withValues(alpha: 0.5), blurRadius: 12)]
                      : [],
                ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: AppTextStyles.bodyStrong.copyWith(
                    color: isLiked ? neon : secondary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Theme-aware accent resolvers shared with [EngagementBar].
Color likeActiveColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
        ? AppColors.lightAccent
        : AppColors.neonAmber;

Color likeInactiveColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
        ? AppColors.lightTextSecondary
        : AppColors.textSecondary;

Color bookmarkActiveColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
        ? AppColors.darkCyanOnLight
        : AppColors.electricCyan;

class BookmarkButton extends StatefulWidget {
  const BookmarkButton({super.key});

  @override
  State<BookmarkButton> createState() => _BookmarkButtonState();
}

class _BookmarkButtonState extends State<BookmarkButton> {
  bool isSaved = false;

  void _toggleSave() {
    HapticFeedback.selectionClick();
    setState(() => isSaved = !isSaved);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isSaved ? 'Saved to Bookmarks' : 'Removed from Bookmarks',
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color active = bookmarkActiveColor(context);
    return IconButton(
      icon: Icon(
        isSaved ? Icons.bookmark : Icons.bookmark_outline,
        color: isSaved ? active : likeInactiveColor(context),
        shadows: isSaved
            ? [BoxShadow(color: active.withValues(alpha: 0.5), blurRadius: 12)]
            : [],
      ),
      onPressed: _toggleSave,
    );
  }
}

