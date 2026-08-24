/// Artist model — mirrors the backend Artist schema.
class Artist {
  final String id;
  final String name;
  final String? thumbnailUrl;
  final String? subscribers;
  final String source;

  const Artist({
    required this.id,
    required this.name,
    this.thumbnailUrl,
    this.subscribers,
    this.source = 'youtube_music',
  });

  factory Artist.fromJson(Map<String, dynamic> json) {
    return Artist(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown',
      thumbnailUrl: json['thumbnail_url'] as String?,
      subscribers: json['subscribers'] as String?,
      source: json['source'] as String? ?? 'youtube_music',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'thumbnail_url': thumbnailUrl,
      'subscribers': subscribers,
      'source': source,
    };
  }
}
