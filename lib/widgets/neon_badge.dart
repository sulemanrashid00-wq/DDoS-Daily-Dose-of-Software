import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class NeonBadge extends StatelessWidget {
  final String text;
  final Color color;

  const NeonBadge({
    super.key,
    required this.text,
    this.color = AppColors.electricCyan,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    final Color effective =
        isLight && color == AppColors.electricCyan ? AppColors.darkCyanOnLight : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: effective.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: effective.withValues(alpha: 0.8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: effective.withValues(alpha: 0.3),
            blurRadius: 12,
            spreadRadius: -2,
          ),
          BoxShadow(
            color: effective.withValues(alpha: 0.1),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: effective,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
          shadows: [
            Shadow(
              color: effective.withValues(alpha: 0.8),
              blurRadius: 8,
            )
          ],
        ),
      ),
    );
  }
}
