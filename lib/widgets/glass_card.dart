import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blur;
  final bool enableGlow;
  final Color? glowColor;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 16.0,
    this.padding,
    this.margin,
    this.blur = 20.0,
    this.enableGlow = false,
    this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    final Color onBg = isLight ? AppColors.lightTextPrimary : AppColors.textPrimary;
    final Color secondary = isLight ? AppColors.lightTextSecondary : AppColors.textSecondary;
    final Color accent = isLight ? AppColors.darkCyanOnLight : AppColors.electricCyan;
    final Color borderColor = isLight ? AppColors.lightDivider : AppColors.divider;

    final effectiveGlow = glowColor ?? accent;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          if (enableGlow)
            BoxShadow(
              color: effectiveGlow.withValues(alpha: isLight ? 0.16 : 0.2),
              blurRadius: 32,
              spreadRadius: 4,
            )
          else
            BoxShadow(
              color: Colors.black.withValues(alpha: isLight ? 0.08 : 0.4),
              blurRadius: 24,
              spreadRadius: -2,
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: const EdgeInsets.all(1.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (isLight ? Colors.white : Colors.white).withValues(alpha: isLight ? 0.9 : 0.3),
                  (isLight ? Colors.white : Colors.white).withValues(alpha: isLight ? 0.6 : 0.02),
                  effectiveGlow.withValues(alpha: enableGlow ? 0.5 : 0.1),
                ],
              ),
            ),
            child: Container(
              padding: padding ?? const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius - 1),
                color: (isLight ? AppColors.lightCard : AppColors.background).withValues(alpha: isLight ? 0.97 : 0.5),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: isLight ? 0.0 : 0.08),
                    Colors.white.withValues(alpha: isLight ? 0.0 : 0.02),
                  ],
                ),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: borderColor,
                  textTheme: Theme.of(context).textTheme.copyWith(
                        bodyLarge: Theme.of(context).textTheme.bodyLarge?.copyWith(color: onBg),
                        bodyMedium: Theme.of(context).textTheme.bodyMedium?.copyWith(color: onBg),
                        bodySmall: Theme.of(context).textTheme.bodySmall?.copyWith(color: secondary),
                      ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
