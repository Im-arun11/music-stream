import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/song.dart';
import 'playback_provider.dart';

/// The single source of truth for all playback state in the Measure app.
///
/// Created once at the root of the widget tree (via Provider) and shared
/// across every screen — Search, Home, Library, For You, Mini Player, and
/// Full Player all read from the same instance.
///
/// Architecture:
///   UI → PlayerController → PlaybackProvider → (future: real audio source)
///                         ↘ AudioPlayer (just_audio)
///
/// The [PlaybackProvider] is injected, so swapping audio sources later
/// requires no changes inside this class.
class PlayerController extends ChangeNotifier {
  // ── Dependencies ──
  final PlaybackProvider _playbackProvider;
  late final AudioPlayer _audioPlayer;

  // ── Playback state ──
  Song? _currentSong;
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  List<Song> _queue = const [];
  int _currentIndex = -1;
  String? _errorMessage;

  // ── just_audio stream subscriptions ──
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;

  // ─────────────────────────────────────────────────
  // Construction
  // ─────────────────────────────────────────────────

  PlayerController({PlaybackProvider? playbackProvider})
      : _playbackProvider =
            playbackProvider ?? const UnavailablePlaybackProvider() {
    _audioPlayer = AudioPlayer();
    _attachAudioPlayerListeners();
  }

  // ─────────────────────────────────────────────────
  // Public getters
  // ─────────────────────────────────────────────────

  /// The song currently loaded or selected in the player.
  Song? get currentSong => _currentSong;

  /// Whether just_audio is actively playing audio.
  bool get isPlaying => _isPlaying;

  /// Whether the audio source is being loaded or buffered.
  bool get isLoading => _isLoading;

  /// Current playback position (updates frequently from stream).
  Duration get position => _position;

  /// Total duration of the loaded track (zero if unavailable/not loaded).
  Duration get duration => _duration;

  /// Immutable view of the current playback queue.
  List<Song> get queue => List.unmodifiable(_queue);

  /// Index of [currentSong] within [queue]. -1 if no queue is set.
  int get currentIndex => _currentIndex;

  /// User-facing error message, or null if everything is fine.
  String? get errorMessage => _errorMessage;

  /// Whether any queue has been loaded.
  bool get hasQueue => _queue.isNotEmpty;

  /// True if there is a next track available.
  bool get hasNext =>
      _queue.isNotEmpty && _currentIndex < _queue.length - 1;

  /// True if there is a previous track available.
  bool get hasPrevious => _queue.isNotEmpty && _currentIndex > 0;

  // ─────────────────────────────────────────────────
  // Public API
  // ─────────────────────────────────────────────────

  /// Load and play a single song.
  ///
  /// Updates [currentSong] immediately so the UI reflects the selection
  /// even while the URL is being resolved (or when the provider is
  /// unavailable). Does NOT pretend to play when no URL is available.
  Future<void> playSong(Song song) async {
    // Immediately update UI with selected song — this is the "intent".
    _currentSong = song;
    _isLoading = true;
    _isPlaying = false;
    _errorMessage = null;
    _position = Duration.zero;
    _duration = Duration.zero;
    notifyListeners();

    try {
      final url = await _playbackProvider.getAudioUrl(song);

      if (url == null) {
        // Provider not configured — show song info, no audio.
        _isLoading = false;
        _isPlaying = false;
        _errorMessage = 'Playback not available yet.';
        notifyListeners();
        return;
      }

      // A real URL was returned — load it and begin playback.
      await _audioPlayer.setUrl(url);
      await _audioPlayer.play();
      _errorMessage = null;
      // Remaining state updates arrive via stream listeners below.
    } on PlaybackUnavailableException catch (e) {
      _isLoading = false;
      _isPlaying = false;
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _isPlaying = false;
      _errorMessage = 'Could not load audio. Please try again.';
      notifyListeners();
    }
  }

  /// Replace the queue with [songs] and begin playing from [startIndex].
  ///
  /// This is the entry point when tapping a song in Search results so that
  /// the full search result list becomes the queue.
  Future<void> playQueue(List<Song> songs, {int startIndex = 0}) async {
    if (songs.isEmpty) return;
    _queue = List.of(songs);
    _currentIndex = startIndex.clamp(0, songs.length - 1);
    await playSong(_queue[_currentIndex]);
  }

  /// Pause playback (no-op if already paused or no audio loaded).
  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
    } catch (_) {}
  }

  /// Resume playback if a song is loaded and the provider was available.
  /// Does nothing when in an error state (e.g. no provider configured).
  Future<void> resume() async {
    if (_currentSong == null) return;
    if (_errorMessage != null) return; // Graceful no-op.
    try {
      await _audioPlayer.play();
    } catch (_) {}
  }

  /// Toggle between play and pause.
  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await pause();
    } else {
      await resume();
    }
  }

  /// Advance to the next track in the queue.
  /// Does nothing when at the end of the queue.
  Future<void> next() async {
    if (_queue.isEmpty) return;
    final nextIndex = _currentIndex + 1;
    if (nextIndex >= _queue.length) return;
    _currentIndex = nextIndex;
    await playSong(_queue[_currentIndex]);
  }

  /// Go to the previous track, or restart the current track if more than
  /// [seekBackThreshold] seconds have elapsed.
  Future<void> previous({Duration seekBackThreshold = const Duration(seconds: 3)}) async {
    if (_position > seekBackThreshold) {
      // Restart current track rather than going back.
      await seek(Duration.zero);
      return;
    }
    if (_queue.isEmpty) return;
    final prevIndex = _currentIndex - 1;
    if (prevIndex < 0) {
      // Already at start — restart.
      await seek(Duration.zero);
      return;
    }
    _currentIndex = prevIndex;
    await playSong(_queue[_currentIndex]);
  }

  /// Seek to an absolute position within the current track.
  Future<void> seek(Duration position) async {
    try {
      await _audioPlayer.seek(position);
    } catch (_) {}
  }

  /// Stop playback and reset position.
  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    _isPlaying = false;
    _position = Duration.zero;
    notifyListeners();
  }

  // ─────────────────────────────────────────────────
  // Internal — just_audio listener wiring
  // ─────────────────────────────────────────────────

  void _attachAudioPlayerListeners() {
    // Player state: playing boolean + processing state (idle/loading/buffering/ready/completed).
    _playerStateSub = _audioPlayer.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isLoading = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      if (state.processingState == ProcessingState.completed) {
        _onTrackCompleted();
      }
      notifyListeners();
    });

    // Position stream — fires frequently (every ~200 ms).
    _positionSub = _audioPlayer.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });

    // Duration stream — fires once when a source is loaded.
    _durationSub = _audioPlayer.durationStream.listen((dur) {
      if (dur != null && dur != _duration) {
        _duration = dur;
        notifyListeners();
      }
    });
  }

  void _onTrackCompleted() {
    if (hasNext) {
      next();
    } else {
      // End of queue — reset position, keep current song visible.
      _isPlaying = false;
      _position = Duration.zero;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────
  // Lifecycle
  // ─────────────────────────────────────────────────

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
