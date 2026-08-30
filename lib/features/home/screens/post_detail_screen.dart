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

class _PostDetailScreenState extends State<PostDetailScreen> {
  late Future<Map<String, dynamic>> _postDetails;
  final ScrollController _scrollController = ScrollController();
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _postDetails = _loadPost();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.post.seriesTitle, style: AppTextStyles.heading3),
        backgroundColor: AppColors.canvas,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: _progress,
            backgroundColor: Colors.transparent,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.electricCyan),
            minHeight: 4,
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _postDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.neonAmber));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Unable to load this post.', style: AppTextStyles.body));
          }
          
          final data = snapshot.data!;
          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 900) {
                return _buildDesktopLayout(data);
              } else if (constraints.maxWidth >= 600) {
                return _buildTabletLayout(data);
              } else {
                return _buildMobileLayout(data);
              }
            },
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
                  boxShadow: [BoxShadow(color: AppColors.electricCyan.withValues(alpha: 0.1), blurRadius: 40)],
                ),
                child: _buildMainContent(data, isDesktop: true),
              ),
            ),
            const SizedBox(width: 40),
            Expanded(
              flex: 1,
              child: StickySidebar(postId: widget.post.id, data: data),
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
            EngagementBar(postId: widget.post.id, likes: data['likes'] ?? 0, comments: data['comments'] ?? 0),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayout(Map<String, dynamic> data) {
    return Column(
      children: [
        Expanded(child: _buildMainContent(data)),
        EngagementBar(postId: widget.post.id, likes: data['likes'] ?? 0, comments: data['comments'] ?? 0),
      ],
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
            const Icon(Icons.schedule, size: 16, color: AppColors.neonAmber),
            const SizedBox(width: 6),
            Text(
              '${data['readTimeMinutes'] ?? widget.post.readTimeLabel} min read',
              style: AppTextStyles.bodyStrong.copyWith(color: AppColors.neonAmber),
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
              code: AppTextStyles.code.copyWith(backgroundColor: Colors.transparent),
              codeblockPadding: const EdgeInsets.all(16),
              codeblockDecoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              blockquoteDecoration: BoxDecoration(
                color: AppColors.neonAmber.withValues(alpha: 0.1),
                border: const Border(left: BorderSide(color: AppColors.neonAmber, width: 4)),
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

  const StickySidebar({super.key, required this.postId, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        EngagementBar(postId: postId, likes: data['likes'] ?? 0, comments: data['comments'] ?? 0),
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
