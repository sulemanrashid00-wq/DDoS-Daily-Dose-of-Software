import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'glass_card.dart';
import 'neon_badge.dart';

class CitationCard extends StatefulWidget {
  final String sourceName;
  final String url;
  final String badgeText;

  const CitationCard({
    super.key,
    required this.sourceName,
    required this.url,
    this.badgeText = 'Verified Source',
  });

  @override
  State<CitationCard> createState() => _CitationCardState();
}

class _CitationCardState extends State<CitationCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          // Typically launchUrl(Uri.parse(widget.url))
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Opening source: ${widget.url}', style: AppTextStyles.body.copyWith(color: Colors.white)),
              backgroundColor: AppColors.success,
            ),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          // ignore: deprecated_member_use
          transform: Matrix4.identity()..scale(_isHovered ? 1.02 : 1.0, _isHovered ? 1.02 : 1.0, 1.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: _isHovered
                ? [
                    BoxShadow(color: AppColors.electricCyan.withValues(alpha: 0.35), blurRadius: 16, spreadRadius: 1)
                  ]
                : [],
          ),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.electricCyan.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.link, color: AppColors.electricCyan, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.sourceName,
                        style: AppTextStyles.bodyStrong.copyWith(color: AppColors.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.url,
                        style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                NeonBadge(text: widget.badgeText, color: AppColors.electricCyan),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
