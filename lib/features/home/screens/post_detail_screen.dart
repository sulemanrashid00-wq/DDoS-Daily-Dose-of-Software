import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../../../core/theme/app_theme.dart';
import '../models/progress_stats.dart';
import '../../../services/dio_client.dart';
import '../../../services/social_service.dart';
import '../../../services/content_repository.dart';
import '../../../services/read_receipt_service.dart';
import 'package:markdown/markdown.dart' as md;
import '../../../widgets/glass_card.dart';
import '../../../widgets/code_snippet_box.dart';
import '../../../widgets/citation_card.dart';
import '../../../widgets/engagement_bar.dart';
import '../../../widgets/comment_section.dart';
import '../../../services/tts_service.dart';

class CodeElementBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    if (element.attributes['class'] != null || element.textContent.contains('\n')) {
      final String language = element.attributes['class']?.replaceAll('language-', '') ?? 'code';
      return CodeSnippetBox(
        code: element.textContent,
        language: language,
      );
    }
    return null;
  }
}

class PostDetailScreen extends StatefulWidget {
  final SeriesPost post;
  
  const PostDetailScreen({super.key, required this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen>
    with SingleTickerProviderStateMixin {
  late Future<Map<String, dynamic>> _postDetails;
  final ScrollController _scrollController = ScrollController();
  final TTSService _ttsService = TTSService();
  bool _isAudioPlaying = false;
  String _plainTextContent = '';
  double _progress = 0.0;

  // Audio player UI state.
  late final AnimationController _waveController;
  Duration _audioElapsed = Duration.zero;
  bool _audioActive = false;

  @override
  void initState() {
    super.initState();
    _postDetails = _loadPost().then((data) {
      _plainTextContent = _stripMarkdown(data['content']?.toString() ?? '');
      return data;
    });

    _ttsService.onStateChanged = (isPlaying) {
      if (!mounted) return;
      setState(() {
        _isAudioPlaying = isPlaying;
        // Keep the player visible while paused; hide once fully stopped.
        if (!isPlaying && !_ttsService.isPaused) {
          _audioActive = false;
          _waveController.stop();
        } else if (isPlaying) {
          _waveController.repeat();
        } else {
          _waveController.stop();
        }
      });
    };
    _ttsService.onTick = (elapsed) {
      if (mounted) {
        setState(() {
          _audioElapsed = elapsed;
        });
      }
    };

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _scrollController.addListener(_onScroll);
  }

  String _stripMarkdown(String text) {
    var cleaned = text;

    cleaned = cleaned.replaceAll(RegExp(r'```[\s\S]*?```'), ' Code snippet. ');
    cleaned = cleaned.replaceAll(RegExp(r'!\[([^\]]*)\]\([^)]*\)'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'\[([^\]]*)\]\([^)]*\)'), r'$1');
    cleaned = cleaned.replaceAll(RegExp(r'https?://\S+'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'^#{1,6}\s', multiLine: true), '');
    cleaned = cleaned.replaceAll(RegExp(r'\*\*|__|\*|_|~~|`'), '');
    cleaned = cleaned.replaceAll(RegExp(r'^>\s?', multiLine: true), '');
    cleaned = cleaned.replaceAll(
        RegExp(r'^\s*([-*_]\s*){3,}\s*$', multiLine: true), '');
    cleaned = cleaned.replaceAll(RegExp(r'\[\s?[xX]?\s?\]'), '');
    cleaned = cleaned.replaceAll(RegExp(r'[|]'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'[\[\]()]'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'[ \t]+'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'\n{2,}'), '. ');
    cleaned = cleaned.replaceAll(RegExp(r'\s*\n\s*'), ' ');

    return cleaned.trim();
  }

  void _toggleAudio() {
    if (_ttsService.isPaused) {
      _ttsService.resume();
    } else if (_isAudioPlaying) {
      _ttsService.pause();
    } else {
      setState(() {
        _audioElapsed = Duration.zero;
        _audioActive = true;
      });
      _waveController.repeat();
      _ttsService.speak(_plainTextContent);
    }
  }

  void _stopAudio() {
    _ttsService.stop();
    if (mounted) {
      setState(() {
        _isAudioPlaying = false;
        _audioActive = false;
        _audioElapsed = Duration.zero;
      });
      _waveController.stop();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _scrollController.dispose();
    _ttsService.stop();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return;
    
    final currentScroll = _scrollController.position.pixels;
    final progress = (currentScroll / maxScroll).clamp(0.0, 1.0);
    
    setState(() {
      _progress = progress;
    });

    ReadReceiptService().checkAndDispatchReceipt(widget.post.id, progress);
  }

  Future<Map<String, dynamic>> _loadPost() async {
    try {
      await SocialService.markPostAsRead(widget.post.id);
      final response = await DioClient().get('/posts/${widget.post.id}');
      return response.data as Map<String, dynamic>;
    } catch (_) {
      return ContentRepository.loadPost(widget.post.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.post.seriesTitle),
        backgroundColor: theme.cardColor,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: _progress,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.secondary),
            minHeight: 4,
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _postDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: theme.colorScheme.primary));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Unable to load this post.', style: AppTextStyles.body));
          }
          
          final data = snapshot.data!;
          return Stack(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 900) {
                    return _buildDesktopLayout(data);
                  } else if (constraints.maxWidth >= 600) {
                    return _buildTabletLayout(data);
                  } else {
                    return _buildMobileLayout(data);
                  }
                },
              ),
              if (_audioActive)
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: _buildFloatingAudioPlayer(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDesktopLayout(Map<String, dynamic> data) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        padding: const EdgeInsets.all(32),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context)
                          .colorScheme
                          .secondary
                          .withValues(alpha: 0.1),
                      blurRadius: 40,
                    ),
                  ],

                ),
                child: _buildMainContent(data, isDesktop: true),
              ),
            ),
            const SizedBox(width: 40),
            Expanded(
              flex: 1,
              child: StickySidebar(postId: widget.post.id, data: data, isAudioPlaying: _isAudioPlaying, onListen: _toggleAudio),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabletLayout(Map<String, dynamic> data) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 850),
        child: Column(
          children: [
            Expanded(child: _buildMainContent(data, isTablet: true)),
            EngagementBar(postId: widget.post.id, likes: data['likes'] ?? 0, comments: data['comments'] ?? 0, onListen: _toggleAudio, isAudioPlaying: _isAudioPlaying),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayout(Map<String, dynamic> data) {
    return Column(
      children: [
        Expanded(child: _buildMainContent(data)),
        EngagementBar(postId: widget.post.id, likes: data['likes'] ?? 0, comments: data['comments'] ?? 0, onListen: _toggleAudio, isAudioPlaying: _isAudioPlaying),
      ],
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Widget _buildFloatingAudioPlayer() {
    final isPaused = _ttsService.isPaused;
    final total = _ttsService.estimatedTotal;
    final progress = total.inMilliseconds > 0
        ? (_audioElapsed.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    final Color accent = isLight ? AppColors.darkCyanOnLight : AppColors.electricCyan;
    final Color barBg = isLight ? AppColors.lightCard : AppColors.canvas;
    final Color fg = isLight ? AppColors.lightTextPrimary : Colors.white;
    final Color fgSub = isLight ? AppColors.lightTextSecondary : Colors.white.withValues(alpha: 0.65);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: barBg.withValues(alpha: isLight ? 0.92 : 0.75),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: accent.withValues(alpha: isPaused ? 0.25 : 0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: isPaused ? 0.10 : 0.25),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 30,
                    child: AnimatedBuilder(
                      animation: _waveController,
                      builder: (context, _) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(5, (i) {
                            final amp = isPaused
                                ? 0.22
                                : _waveSin(_waveController.value, i);
                            return Container(
                              width: 4,
                              height: (30 * amp).clamp(4.0, 30.0),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPaused
                              ? 'Narration paused'
                              : 'Playing article audio',
                          style: TextStyle(
                            color: fg,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${_formatDuration(_audioElapsed)} / ${_formatDuration(total)}',
                          style: TextStyle(
                            color: fgSub,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildPlayerControl(
                    icon: isPaused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    glow: true,
                    onTap: _toggleAudio,
                  ),
                  const SizedBox(width: 6),
                  _buildPlayerControl(
                    icon: Icons.stop_rounded,
                    glow: false,
                    onTap: _stopAudio,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 3,
                  backgroundColor: fg.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Smooth pseudo-random bar amplitude in [0.15, 1.0], phase-shifted per bar.
  double _waveSin(double t, int index) {
    final phase = t * 2 * 3.14159 + index * 1.15;
    final v = (phase * 180 / 3.14159) % 360;
    final base = v < 180 ? (v / 180) : (2 - v / 180);
    return (0.15 + 0.85 * base * (1.0 - 0.12 * (index % 3)))
        .clamp(0.15, 1.0);
  }

  Widget _buildPlayerControl({
    required IconData icon,
    required bool glow,
    required VoidCallback onTap,
  }) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    final Color accent = isLight ? AppColors.darkCyanOnLight : AppColors.electricCyan;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: glow
              ? accent
              : accent.withValues(alpha: 0.12),
          border: Border.all(
            color: accent.withValues(alpha: 0.35),
          ),
          boxShadow: glow
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.45),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: 20,
          color: glow ? (isLight ? Colors.white : Colors.black) : accent,
        ),
      ),
    );
  }

  Widget _buildMainContent(Map<String, dynamic> data, {bool isDesktop = false, bool isTablet = false}) {
    final imageUrl = data['imageUrl']?.toString();
    final padding = isDesktop ? 40.0 : (isTablet ? 32.0 : 20.0);

    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: 30),
      physics: const BouncingScrollPhysics(),
      children: [
        if (imageUrl != null && imageUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              imageUrl,
              height: isDesktop ? 300 : 220,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        if (imageUrl != null && imageUrl.isNotEmpty) const SizedBox(height: 24),
        
        Text(
          data['title']?.toString() ?? widget.post.postTitle,
          style: AppTextStyles.heading1.copyWith(fontSize: isDesktop ? 42 : 32),
        ),
        const SizedBox(height: 12),
        
        Row(
          children: [
            Icon(
              Icons.schedule,
              size: 16,
              color: Theme.of(context).brightness == Brightness.light
                  ? AppColors.darkAccentOnLight
                  : AppColors.neonAmber,
            ),
            const SizedBox(width: 6),
            Text(
              '${data['readTimeMinutes'] ?? widget.post.readTimeLabel} min read',
              style: AppTextStyles.bodyStrong.copyWith(
                color: Theme.of(context).brightness == Brightness.light
                    ? AppColors.darkAccentOnLight
                    : AppColors.neonAmber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        
        GlassCard(
          padding: EdgeInsets.all(isDesktop ? 32 : 24),
          child: MarkdownBody(
            data: data['content']?.toString() ?? 'No content available.',
            selectable: true,
            builders: {
              'code': CodeElementBuilder(),
            },
            styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
              p: AppTextStyles.body.copyWith(fontSize: isDesktop ? 18 : 16, height: 1.7),
              h1: AppTextStyles.heading1,
              h2: AppTextStyles.heading2,
              h3: AppTextStyles.heading3,
              code: AppTextStyles.code.copyWith(
                backgroundColor: Colors.transparent,
                color: Theme.of(context).brightness == Brightness.light
                    ? AppColors.lightTextPrimary
                    : null,
              ),
              codeblockPadding: const EdgeInsets.all(16),
              codeblockDecoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? AppColors.lightBackground
                    : AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              blockquoteDecoration: BoxDecoration(
                color: (Theme.of(context).brightness == Brightness.light
                        ? AppColors.lightAccent
                        : AppColors.neonAmber)
                    .withValues(alpha: 0.1),
                border: Border(
                  left: BorderSide(
                    color: Theme.of(context).brightness == Brightness.light
                        ? AppColors.lightAccent
                        : AppColors.neonAmber,
                    width: 4,
                  ),
                ),
              ),
              blockquotePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
        
        const SizedBox(height: 40),
        Text('Citations & References', style: AppTextStyles.heading2),
        const SizedBox(height: 16),
        CitationCard(
          sourceName: data['sourceReference'] ?? 'DDoS Internal Documentation',
          url: data['sourceUrl'] ?? 'https://ddos.app/docs',
          badgeText: 'Verified Source',
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}

class StickySidebar extends StatelessWidget {
  final String postId;
  final Map<String, dynamic> data;
  final bool isAudioPlaying;
  final VoidCallback onListen;

  const StickySidebar({super.key, required this.postId, required this.data, required this.isAudioPlaying, required this.onListen});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        EngagementBar(postId: postId, likes: data['likes'] ?? 0, comments: data['comments'] ?? 0, onListen: onListen, isAudioPlaying: isAudioPlaying),
        const SizedBox(height: 24),
        Expanded(
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CommentSection(postId: postId),
            ),
          ),
        ),
      ],
    );
  }
}
