import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ReadReceiptService {
  static final ReadReceiptService _instance = ReadReceiptService._internal();
  factory ReadReceiptService() => _instance;
  ReadReceiptService._internal();

  final Set<String> _readPosts = {};

  void checkAndDispatchReceipt(String postId, double scrollPercentage) {
    if (scrollPercentage >= 0.9 && !_readPosts.contains(postId)) {
      _readPosts.add(postId);
      debugPrint('[ReadReceiptService] Article completed: $postId. Dispatching read receipt.');
      // Here you would typically fire an API call to log completion
      // DioClient().post('/analytics/read', data: {'postId': postId});
    }
  }
}

