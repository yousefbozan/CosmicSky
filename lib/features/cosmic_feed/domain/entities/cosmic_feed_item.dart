class CosmicFeedItem {
  final String id;
  final String title;
  final String category;
  final String imageUrl;
  final String summary;
  final String whyItMatters;
  final DateTime? publishedAt;
  final String sourceName;
  final String? sourceUrl;

  const CosmicFeedItem({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    required this.summary,
    required this.whyItMatters,
    this.publishedAt,
    this.sourceName = 'CosmicSyk',
    this.sourceUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'imageUrl': imageUrl,
    'summary': summary,
    'whyItMatters': whyItMatters,
    'publishedAt': publishedAt?.toIso8601String(),
    'sourceName': sourceName,
    'sourceUrl': sourceUrl,
  };
  factory CosmicFeedItem.fromJson(Map<String, dynamic> j) => CosmicFeedItem(
    id: j['id'] as String,
    title: j['title'] as String,
    category: j['category'] as String,
    imageUrl: j['imageUrl'] as String? ?? '',
    summary: j['summary'] as String,
    whyItMatters: j['whyItMatters'] as String,
    publishedAt: DateTime.tryParse(j['publishedAt'] as String? ?? ''),
    sourceName: j['sourceName'] as String? ?? 'CosmicSyk',
    sourceUrl: j['sourceUrl'] as String?,
  );
}
