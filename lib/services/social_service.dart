import 'package:flutter/foundation.dart';
import '../models/comment.dart';
import 'dio_client.dart';

class SocialService {
  static final DioClient _dioClient = DioClient();

  static Future<bool> markPostAsRead(String postId) async {
    try {
      await _dioClient.post('/posts/$postId/read');
      return true;
    } catch (e) {
      debugPrint("❌ Read-receipt sync error: $e");
      return false;
    }
  }

  static Future<List<Comment>> getComments(String postId) async {
    try {
      final response = await _dioClient.get('/posts/$postId/comments');
      final data = response.data is Map ? response.data['data'] : response.data;
      if (data is List) {
        return data.map((json) => Comment.fromJson(json)).toList();
      }
      return _mockComments(postId);
    } catch (e) {
      debugPrint("❌ Get comments error: $e");
      return _mockComments(postId);
    }
  }

  static List<Comment> _mockComments(String postId) {
    return [
      Comment(id: 'c1', postId: postId, userId: 'u1', userName: 'Alice', body: 'This is brilliant!', createdAt: DateTime.now().subtract(const Duration(hours: 1))),
      Comment(id: 'c2', postId: postId, userId: 'u2', userName: 'Bob', body: 'I struggled with caching before, this makes it clear.', createdAt: DateTime.now().subtract(const Duration(minutes: 30))),
      Comment(id: 'c3', postId: postId, userId: 'u3', userName: 'Charlie', body: 'Wait, what about race conditions?', createdAt: DateTime.now().subtract(const Duration(minutes: 5))),
    ];
  }

  static Future<bool> toggleLike(String postId, bool currentStatus) async {
    try {
      final response = await _dioClient.post('/posts/$postId/like');
      return (response.data as Map<String, dynamic>)['liked'] as bool? ?? !currentStatus;
    } catch (e) {
      debugPrint("❌ Like API error: $e");
      return currentStatus;
    }
  }

  static Future<bool> toggleSave(String postId, bool currentStatus) async {
    try {
      final response = await _dioClient.post('/posts/$postId/save');
      return (response.data as Map<String, dynamic>)['saved'] as bool? ?? !currentStatus;
    } catch (e) {
      debugPrint("❌ Save API error: $e");
      return currentStatus;
    }
  }

  static Future<Comment?> addComment({
    required String postId,
    required String body,
    required String userId,
    required String userName,
  }) async {
    try {
      final response = await _dioClient.post(
        '/posts/$postId/comments',
        data: {'content': body},
      );
      final data = response.data is Map && response.data['data'] is Map
          ? response.data['data'] as Map<String, dynamic>
          : response.data as Map<String, dynamic>;
      return Comment.fromJson(data);
    } catch (e) {
      debugPrint("❌ Add comment error: $e");
      return null;
    }
  }

  static Future<bool> editComment(String commentId, String updatedBody) async {
    try {
      await _dioClient.instance.patch('/comments/$commentId', data: {'content': updatedBody});
      return true;
    } catch (e) {
      debugPrint("❌ Edit comment error: $e");
      return false;
    }
  }

  static Future<bool> deleteComment(String commentId) async {
    try {
      await _dioClient.delete('/comments/$commentId');
      return true;
    } catch (e) {
      debugPrint("❌ Delete comment error: $e");
      return false;
    }
  }
}