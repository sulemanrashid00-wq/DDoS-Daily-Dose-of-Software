import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';

class CodeSnippetBox extends StatefulWidget {
  final String code;
  final String? language;

  const CodeSnippetBox({
    super.key,
    required this.code,
    this.language,
  });

  @override
  State<CodeSnippetBox> createState() => _CodeSnippetBoxState();
}

class _CodeSnippetBoxState extends State<CodeSnippetBox> with SingleTickerProviderStateMixin {
  late AnimationController _copyController;
  late Animation<double> _copyScale;
  bool _isCopied = false;

  @override
  void initState() {
    super.initState();
    _copyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _copyScale = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _copyController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _copyController.dispose();
    super.dispose();
  }

  void _handleCopy() {
    Clipboard.setData(ClipboardData(text: widget.code));
    HapticFeedback.lightImpact();
    
    setState(() => _isCopied = true);
    _copyController.forward().then((_) => _copyController.reverse());
    
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isCopied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    final Color secondary = isLight ? AppColors.lightTextSecondary : AppColors.textSecondary;
    final Color success = isLight ? const Color(0xFF15803D) : AppColors.success;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: isLight
            ? const Color(0xFF0F172A).withValues(alpha: 0.04)
            : const Color(0xFF0D0F17), // Ultra-deep obsidian base
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLight ? AppColors.lightDivider : AppColors.divider,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isLight ? 0.06 : 0.5),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: isLight ? 0.55 : 0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(11),
                topRight: Radius.circular(11),
              ),
              border: Border(
                bottom: BorderSide(
                  color: isLight ? AppColors.lightDivider : AppColors.divider,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    // Mac-style window buttons
                    _buildWindowButton(Colors.redAccent),
                    const SizedBox(width: 6),
                    _buildWindowButton(Colors.amber),
                    const SizedBox(width: 6),
                    _buildWindowButton(Colors.green),
                    const SizedBox(width: 12),
                    if (widget.language != null)
                      Text(
                        widget.language!.toUpperCase(),
                        style: AppTextStyles.caption.copyWith(
                          color: secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
                GestureDetector(
                  onTap: _handleCopy,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: ScaleTransition(
                      scale: _copyScale,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isCopied ? Icons.check_circle_outline : Icons.copy_rounded,
                            size: 16,
                            color: _isCopied ? success : secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isCopied ? 'COPIED' : 'COPY',
                            style: AppTextStyles.caption.copyWith(
                              color: _isCopied ? success : secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Code content
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.code,
              style: AppTextStyles.code.copyWith(
                height: 1.5,
                color: isLight ? AppColors.lightTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWindowButton(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

