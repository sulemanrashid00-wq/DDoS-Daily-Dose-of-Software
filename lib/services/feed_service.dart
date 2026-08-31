import '../models/series.dart';
import '../models/repost.dart';
import '../features/home/models/progress_stats.dart';
import 'dio_client.dart';

class FeedService {
  final DioClient _dioClient = DioClient();

  /// Fetch all series (T6 Endpoint: GET /series)
  Future<List<Series>> getSeries() async {
    try {
      final response = await _dioClient.get('/series');
      final List<dynamic> data = response.data;
      return data.map((json) => Series.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return [
        Series(id: 1, title: 'System Design', description: 'Architecting at scale', category: 'Architecture'),
        Series(id: 2, title: 'Microservices', description: 'Decoupling monoliths', category: 'Engineering'),
        Series(id: 3, title: 'Algorithms', description: 'Daily problem solving', category: 'Quality'),
      ];
    }
  }

  Future<bool> toggleFollow(int seriesId) async {
    try {
      final response = await _dioClient.post('/series/$seriesId/follow');
      if (response.data is Map<String, dynamic> && response.data['following'] != null) {
        return response.data['following'] as bool;
      }
      return true;
    } catch (e) {
      return true; // Mock success
    }
  }

  Future<List<SeriesPost>> getTodayFeed() async {
    try {
      final response = await _dioClient.get('/feed/today');
      final body = response.data;
      final items = body is Map && body['posts'] is List ? body['posts'] as List : <dynamic>[];
      return items.map(_toSeriesPost).toList();
    } catch (_) {
      return [
        SeriesPost(id: 'mock1', seriesTitle: 'System Design', postTitle: 'Distributed Caching Strategies', readTimeLabel: '5 min read', difficultyLabel: 'Intermediate'),
        SeriesPost(id: 'mock2', seriesTitle: 'Microservices', postTitle: 'Saga Pattern for Transactions', readTimeLabel: '7 min read', difficultyLabel: 'Advanced'),
        SeriesPost(id: 'mock3', seriesTitle: 'Algorithms', postTitle: 'Dynamic Programming Patterns', readTimeLabel: '4 min read', difficultyLabel: 'Beginner'),
        SeriesPost(id: 'mock4', seriesTitle: 'DevOps', postTitle: 'Zero-Downtime Deployments', readTimeLabel: '6 min read', difficultyLabel: 'Intermediate'),
      ];
    }
  }

  SeriesPost _toSeriesPost(dynamic item) {
    final post = item as Map<String, dynamic>;
    return SeriesPost(
      id: (post['postId'] ?? post['id'])?.toString() ?? '',
      seriesTitle: post['seriesTitle']?.toString() ?? 'Daily Dose',
      postTitle: post['title']?.toString() ?? 'Untitled post',
      readTimeLabel: '${post['readTimeMinutes'] ?? post['read_time_minutes'] ?? 5} min read',
      difficultyLabel: 'Curated',
    );
  }

  Future<List<Map<String, dynamic>>> getSavedPosts() async {
    try {
      final response = await _dioClient.get('/posts/saved');
      final body = response.data;
      final items = body is Map && body['posts'] is List ? body['posts'] as List : <dynamic>[];
      return items.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [
        {
          'id': 'mock-post-1',
          'title': 'The Future of AI in Software Engineering',
          'seriesTitle': 'Tech Trends',
          'readTimeMinutes': 8,
        },
        {
          'id': 'mock-post-2',
          'title': 'Advanced Flutter State Management',
          'seriesTitle': 'Flutter Mastery',
          'readTimeMinutes': 12,
        },
      ];
    }
  }

  Future<List<Repost>> getReposts() async {
    try {
      final response = await _dioClient.get('/feed/reposts');
      final dynamic rawData = response.data;
      final List<dynamic> data = rawData is List
          ? rawData
          : (rawData is Map && rawData['reposts'] is List ? rawData['reposts'] : []);
      return data.map((json) => Repost.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return [
        Repost(
          id: 1,
          authorName: 'Guest Hacker',
          authorInitials: 'GH',
          time: '2h ago',
          isRepost: true,
          commentary: 'Fascinating breakdown of caching architectures. The decision to use Redis for pub/sub while keeping Memcached for raw throughput is brilliant.',
          originalPostId: 101,
          originalTitle: 'Redis vs Memcached in High Scale',
          originalText: 'A deep dive into distributed caching...',
          likes: 42,
          reposts: 12,
        ),
        Repost(
          id: 2,
          authorName: 'DevRel Engineer',
          authorInitials: 'DE',
          time: '5h ago',
          isRepost: true,
          commentary: 'I used to struggle with event sourcing until I read this. Kafka is powerful, but RabbitMQ still wins for simple task queues.',
          originalPostId: 102,
          originalTitle: 'Why Kafka beats RabbitMQ',
          originalText: 'Understanding event-driven architecture...',
          likes: 89,
          reposts: 34,
        ),
        Repost(
          id: 3,
          authorName: 'Senior Architect',
          authorInitials: 'SA',
          time: '1d ago',
          isRepost: true,
          commentary: 'This is the best mock interview guide I have seen. The emphasis on requirements gathering before drawing boxes is so accurate.',
          originalPostId: 103,
          originalTitle: 'System Design Mock Interview',
          originalText: 'How to ace your next distributed systems interview...',
          likes: 156,
          reposts: 45,
        ),
        Repost(
          id: 4,
          authorName: 'DB Perf Tuner',
          authorInitials: 'DP',
          time: '2d ago',
          isRepost: true,
          commentary: 'Reminder that a composite index column order matters more than adding more indexes. EXPLAIN ANALYZE before you ship.',
          originalPostId: 104,
          originalTitle: 'PostgreSQL Indexing Strategies',
          originalText: 'B-tree, GIN and BRIN indexes explained with real query plans...',
          likes: 73,
          reposts: 21,
        ),
      ];
    }
  }

  Future<Repost?> createRepost({required int postId, String? commentary}) async {
    try {
      final response = await _dioClient.post(
        '/posts/$postId/repost',
        data: {'commentary': commentary ?? ''},
      );
      if (response.data is Map<String, dynamic>) {
        return Repost.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
