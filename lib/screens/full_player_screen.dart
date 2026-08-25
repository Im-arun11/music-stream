import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/song.dart';
import '../services/player_controller.dart';
import '../theme/app_theme.dart';
import '../utils/duration_utils.dart';

/// Full-screen music player.
///
/// Reads exclusively from the shared [PlayerController] — does NOT own any
/// AudioPlayer instance. Opening this screen and the mini player always show
/// the same [PlayerController.currentSong].
class FullPlayerScreen extends StatelessWidget {
  const FullPlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerController>(
      builder: (context, controller, _) {
        final song = controller.currentSong;

        // If navigated to while no song is selected (edge case), go back.
        if (song == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) Navigator.of(context).pop();
          });
          return const Scaffold(
            backgroundColor: AppTheme.backgroundDark,
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.primaryPink),
            ),
          );
        }

        return _FullPlayerContent(controller: controller, song: song);
      },
    );
  }
}

class _FullPlayerContent extends StatelessWidget {
  final PlayerController controller;
  final Song song;

  const _FullPlayerContent({
    required this.controller,
    required this.song,
  });

  @override
  Widget build(BuildContext context) {
    final isUnavailable = controller.errorMessage != null;
    final progress = _safeProgress(controller.position, controller.duration);

    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0A0A0F),
              Color(0xFF12121E),
              Color(0xFF0A0A0F),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header bar ──
              _buildHeader(context),

              const SizedBox(height: 28),

              // ── Artwork ──
              _buildArtwork(song),

              const SizedBox(height: 32),

              // ── Song info ──
              _buildSongInfo(song, isUnavailable),

              const SizedBox(height: 28),

              // ── Progress / Seekbar ──
              _buildProgressSection(context, controller, progress, isUnavailable),

              const SizedBox(height: 32),

              // ── Playback controls ──
              _buildControls(context, controller, isUnavailable),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ──

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Back / collapse
          IconButton(
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppTheme.textPrimary,
              size: 32,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
          const Expanded(
            child: Column(
              children: [
                Text(
                  'NOW PLAYING',
                  style: TextStyle(
                    color: AppTheme.textTertiary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          // Options placeholder
          IconButton(
            icon: const Icon(
              Icons.more_horiz_rounded,
              color: AppTheme.textPrimary,
              size: 28,
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  // ── Artwork ──

  Widget _buildArtwork(Song song) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryPink.withValues(alpha: 0.25),
                blurRadius: 50,
                spreadRadius: 2,
                offset: const Offset(0, 20),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: song.artworkUrl != null
                ? Image.network(
                    song.artworkUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _artworkPlaceholder(),
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return _artworkPlaceholder();
                    },
                  )
                : _artworkPlaceholder(),
          ),
        ),
      ),
    );
  }

  Widget _artworkPlaceholder() {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
      child: const Center(
        child: Icon(
          Icons.music_note_rounded,
          color: Colors.white,
          size: 80,
        ),
      ),
    );
  }

  // ── Song info ──

  Widget _buildSongInfo(Song song, bool isUnavailable) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.title,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  song.artistName,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                // Unavailability notice
                if (isUnavailable) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryPink.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.primaryPink.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Text(
                      'Playback coming soon',
                      style: TextStyle(
                        color: AppTheme.primaryPink,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Like button placeholder
          IconButton(
            icon: const Icon(
              Icons.favorite_border_rounded,
              color: AppTheme.textSecondary,
              size: 26,
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  // ── Progress / Seekbar ──

  Widget _buildProgressSection(
    BuildContext context,
    PlayerController controller,
    double progress,
    bool isUnavailable,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Slider
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              activeTrackColor: AppTheme.primaryPink,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
              thumbColor: Colors.white,
              overlayColor: AppTheme.primaryPink.withValues(alpha: 0.2),
              disabledActiveTrackColor:
                  Colors.white.withValues(alpha: 0.15),
              disabledInactiveTrackColor:
                  Colors.white.withValues(alpha: 0.06),
              disabledThumbColor: Colors.white.withValues(alpha: 0.3),
            ),
            child: Slider(
              value: progress,
              // Non-interactive when no real playback (null disables slider).
              onChanged: isUnavailable || controller.duration == Duration.zero
                  ? null
                  : (value) {
                      final newPosition = Duration(
                        milliseconds:
                            (value * controller.duration.inMilliseconds)
                                .round(),
                      );
                      controller.seek(newPosition);
                    },
            ),
          ),
          // Time labels
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatDuration(controller.position),
                  style: const TextStyle(
                    color: AppTheme.textTertiary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  formatDuration(controller.duration),
                  style: const TextStyle(
                    color: AppTheme.textTertiary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Controls ──

  Widget _buildControls(
    BuildContext context,
    PlayerController controller,
    bool isUnavailable,
  ) {
    final controlOpacity = isUnavailable ? 0.4 : 1.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Previous
          Opacity(
            opacity: controlOpacity,
            child: IconButton(
              icon: const Icon(
                Icons.skip_previous_rounded,
                color: AppTheme.textPrimary,
                size: 38,
              ),
              onPressed: isUnavailable
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      controller.previous();
                    },
            ),
          ),

          // Play / Pause — large circle
          Opacity(
            opacity: controlOpacity,
            child: GestureDetector(
              onTap: isUnavailable
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      controller.togglePlayPause();
                    },
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isUnavailable
                      ? const LinearGradient(
                          colors: [Color(0xFF555555), Color(0xFF333333)],
                        )
                      : AppTheme.primaryGradient,
                  boxShadow: isUnavailable
                      ? []
                      : [
                          BoxShadow(
                            color: AppTheme.primaryPink.withValues(alpha: 0.4),
                            blurRadius: 24,
                            spreadRadius: 1,
                            offset: const Offset(0, 8),
                          ),
                        ],
                ),
                child: Center(
                  child: controller.isLoading
                      ? const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          controller.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                ),
              ),
            ),
          ),

          // Next
          Opacity(
            opacity: controlOpacity,
            child: IconButton(
              icon: const Icon(
                Icons.skip_next_rounded,
                color: AppTheme.textPrimary,
                size: 38,
              ),
              onPressed: isUnavailable
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      controller.next();
                    },
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──

  static double _safeProgress(Duration position, Duration duration) {
    if (duration.inMilliseconds <= 0) return 0.0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
  }
}
