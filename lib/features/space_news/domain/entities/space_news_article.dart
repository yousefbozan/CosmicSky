class SpaceNewsArticle {
  final String id;
  final String title;
  final String summary;
  final String source; // e.g. "NASA", "ESA", "SpaceX"
  final String url;
  final String imageUrl;
  final DateTime publishedAt;
  final bool isBookmarked;

  SpaceNewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.source,
    required this.url,
    required this.imageUrl,
    required this.publishedAt,
    this.isBookmarked = false,
  });

  SpaceNewsArticle copyWith({
    String? id,
    String? title,
    String? summary,
    String? source,
    String? url,
    String? imageUrl,
    DateTime? publishedAt,
    bool? isBookmarked,
  }) {
    return SpaceNewsArticle(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      source: source ?? this.source,
      url: url ?? this.url,
      imageUrl: imageUrl ?? this.imageUrl,
      publishedAt: publishedAt ?? this.publishedAt,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'summary': summary,
      'source': source,
      'url': url,
      'imageUrl': imageUrl,
      'publishedAt': publishedAt.toIso8601String(),
    };
  }

  factory SpaceNewsArticle.fromJson(Map<String, dynamic> json) {
    return SpaceNewsArticle(
      id: json['id'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      source: json['source'] as String,
      url: json['url'] as String,
      imageUrl: json['imageUrl'] as String,
      publishedAt: DateTime.parse(json['publishedAt'] as String),
    );
  }
}
