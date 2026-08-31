class ContentRepository {

  static Future<List<Map<String, dynamic>>> loadPosts() async {
    return [
      {
        'id': 'mock-post-1',
        'seriesId': 'system-design',
        'seriesTitle': 'System Design',
        'title': 'Distributed Caching Strategies',
        'content': '''# Distributed Caching Strategies

In large-scale systems, caching is essential. We use memory layers like Redis or Memcached to prevent DB hits.

## The Cache Aside Pattern
1. Check Cache
2. If hit, return
3. If miss, fetch DB, populate cache

```python
def get_user(id):
    val = cache.get(id)
    if val: return val
    val = db.get(id)
    cache.set(id, val)
    return val
```

> Stay tuned for cache invalidation strategies!
''',
        'sourceReference': 'DDoS Internal Mock',
        'sourceUrl': 'https://ddos.app/docs',
        'positionInSeries': 1,
        'readTimeMinutes': 5,
        'likes': 420,
        'comments': 69,
      }
    ];
  }

  static Future<Map<String, dynamic>> loadPost(String id) async {
    final posts = await loadPosts();
    return posts.firstWhere(
      (post) => post['id'] == id,
      orElse: () => posts.first,
    );
  }
}
