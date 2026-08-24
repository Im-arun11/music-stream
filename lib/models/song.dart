/// Song model — mirrors the backend Song schema.
///
/// Used to deserialize search results from the Measure backend API.
class Song {
  final String id;
  final String title;
  final String artistName;
  final String? artistId;
  final String? albumName;
  final String? albumId;
  final String? artworkUrl;
  final String? duration;
  final String? videoId;
  final String source;

  const Song({
    required this.id,
    required this.title,
    required this.artistName,
    this.artistId,
    this.albumName,
    this.albumId,
    this.artworkUrl,
    this.duration,
    this.videoId,
    this.source = 'youtube_music',
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Unknown',
      artistName: json['artist_name'] as String? ?? 'Unknown',
      artistId: json['artist_id'] as String?,
      albumName: json['album_name'] as String?,
      albumId: json['album_id'] as String?,
      artworkUrl: json['artwork_url'] as String?,
      duration: json['duration'] as String?,
      videoId: json['video_id'] as String?,
      source: json['source'] as String? ?? 'youtube_music',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist_name': artistName,
      'artist_id': artistId,
      'album_name': albumName,
      'album_id': albumId,
      'artwork_url': artworkUrl,
      'duration': duration,
      'video_id': videoId,
      'source': source,
    };
  }
}
