import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'comment_tile.dart';
import '../models/comment.dart';
import '../services/social_service.dart';

class CommentSection extends StatefulWidget {
  final String postId;

  const CommentSection({super.key, required this.postId});

  @override
  State<CommentSection> createState() => _CommentSectionState();
}

class _CommentSectionState extends State<CommentSection> {
  final TextEditingController _commentController = TextEditingController();
  List<Comment> comments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    try {
      final data = await SocialService.getComments(widget.postId);
      setState(() {
        comments = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    // Optimistic update
    final newComment = Comment(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      postId: widget.postId,
      userId: 'current_user',
      userName: 'You',
      body: text,
      createdAt: DateTime.now(),
    );

    setState(() {
      comments.insert(0, newComment);
      _commentController.clear();
    });

    try {
      await SocialService.addComment(
        postId: widget.postId,
        body: text,
        userId: 'current_user',
        userName: 'You',
      );
      // Reload to get actual ID (simplified for this task)
      _loadComments();
    } catch (e) {
      // Revert optimistic update
      setState(() {
        comments.removeWhere((c) => c.id == newComment.id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: AppColors.neonAmber.withValues(alpha: 0.1), blurRadius: 20, spreadRadius: 5)
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.textSecondary.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Text('Discussions', style: AppTextStyles.heading2),
          const Divider(color: AppColors.divider, height: 32),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.electricCyan))
                : comments.isEmpty
                    ? Center(child: Text('Be the first to comment.', style: AppTextStyles.body))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        itemCount: comments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (_, index) {
                          return CommentTile(
                            comment: comments[index],
                            currentUserId: 'current_user',
                            onEdit: (text) {
                              SocialService.editComment(comments[index].id, text);
                            },
                            onDelete: () {
                              SocialService.deleteComment(comments[index].id);
                              setState(() {
                                comments.removeAt(index);
                              });
                            },
                          );
                        },
                      ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _commentController,
              style: AppTextStyles.bodyStrong,
              decoration: InputDecoration(
                hintText: 'Add a glowing comment...',
                hintStyle: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                filled: true,
                fillColor: Colors.black.withValues(alpha: 0.3),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: AppColors.electricCyan, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.electricCyan.withValues(alpha: 0.1),
              boxShadow: [
                BoxShadow(color: AppColors.electricCyan.withValues(alpha: 0.3), blurRadius: 10)
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: AppColors.electricCyan),
              onPressed: _submitComment,
            ),
          ),
        ],
      ),
    );
  }
}
