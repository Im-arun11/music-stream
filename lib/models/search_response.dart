import 'song.dart';
import 'artist.dart';
import 'album.dart';

/// Search response envelope — mirrors the backend SearchResponse schema.
class SearchResponse {
  final String query;
  final List<Song> songs;
  final List<Artist> artists;
  final List<Album> albums;

  const SearchResponse({
    required this.query,
    this.songs = const [],
    this.artists = const [],
    this.albums = const [],
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    return SearchResponse(
      query: json['query'] as String? ?? '',
      songs: (json['songs'] as List<dynamic>?)
              ?.map((e) => Song.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      artists: (json['artists'] as List<dynamic>?)
              ?.map((e) => Artist.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      albums: (json['albums'] as List<dynamic>?)
              ?.map((e) => Album.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Returns true if all result lists are empty.
  bool get isEmpty => songs.isEmpty && artists.isEmpty && albums.isEmpty;

  /// Returns true if any result list has items.
  bool get isNotEmpty => !isEmpty;
}
