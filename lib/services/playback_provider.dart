import '../models/song.dart';

/// Exception thrown when the playback provider is not configured or cannot
/// resolve an audio URL for a given song.
class PlaybackUnavailableException implements Exception {
  final String message;
  const PlaybackUnavailableException(this.message);

  @override
  String toString() => message;
}

/// Abstract contract for resolving a playable audio URL from a [Song].
///
/// To add a real audio source (e.g. Piped, SoundCloud), create a new class
/// that implements this interface and inject it into [PlayerController].
///
/// Current implementations:
///  - [UnavailablePlaybackProvider] — placeholder; always returns null.
abstract class PlaybackProvider {
  /// Returns a direct, playable audio URL for the given [song].
  ///
  /// Returns `null` if no URL can be resolved at this time.
  /// Throws [PlaybackUnavailableException] if the provider is misconfigured.
  Future<String?> getAudioUrl(Song song);
}

/// Placeholder implementation used while no real audio source is configured.
///
/// Always returns `null`, which causes [PlayerController] to display the song
/// metadata without attempting playback. Replace this with a real provider
/// (e.g. `PipedPlaybackProvider`) when the audio source is ready — no changes
/// to [PlayerController] are required.
class UnavailablePlaybackProvider implements PlaybackProvider {
  const UnavailablePlaybackProvider();

  @override
  Future<String?> getAudioUrl(Song song) async {
    // Intentionally returns null — real provider not configured yet.
    // The PlayerController interprets null as "unavailable" and updates
    // its error state accordingly, without attempting to play anything.
    return null;
  }
}
