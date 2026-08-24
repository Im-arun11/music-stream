/// Album model — mirrors the backend Album schema.
class Album {
  final String id;
  final String title;
  final String? artistName;
  final String? artworkUrl;
  final String? year;
  final String source;

  const Album({
    required this.id,
    required this.title,
    this.artistName,
    this.artworkUrl,
    this.year,
    this.source = 'youtube_music',
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Unknown',
      artistName: json['artist_name'] as String?,
      artworkUrl: json['artwork_url'] as String?,
      year: json['year'] as String?,
      source: json['source'] as String? ?? 'youtube_music',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist_name': artistName,
      'artwork_url': artworkUrl,
      'year': year,
      'source': source,
    };
  }
}
