import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/progress_stats.dart';

class DailyPostCard extends StatelessWidget {
  final SeriesPost post;
  final VoidCallback onTap;
  const DailyPostCard({super.key, required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color secondaryText =
        Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.seriesTitle.toUpperCase(),
                    style: AppTextStyles.caption.copyWith(
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(post.postTitle, style: AppTextStyles.heading2),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 14,
                        color: secondaryText,
                      ),
                      const SizedBox(width: 4),
                      Text(post.readTimeLabel, style: AppTextStyles.caption),
                      const SizedBox(width: 12),
                      Text(
                        '· ${post.difficultyLabel}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (post.isRead)
              const Icon(Icons.check_circle, color: AppColors.success, size: 20)
            else
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: secondaryText,
              ),
          ],
        ),
      ),
    );
  }
}
