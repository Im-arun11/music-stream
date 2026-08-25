import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/song.dart';
import '../screens/full_player_screen.dart';
import '../screens/home_screen.dart';
import '../screens/playlist_screen.dart';
import '../screens/recommendation_screen.dart';
import '../screens/search_screen.dart';
import '../services/player_controller.dart';
import '../theme/app_theme.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late final PageController _pageController;

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    PlaylistScreen(),
    RecommendationScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    HapticFeedback.lightImpact();
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watch the shared PlayerController — triggers rebuild when song changes.
    final controller = context.watch<PlayerController>();

    return Scaffold(
      body: Stack(
        children: [
          // ── Page Body ──
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: _screens,
          ),

          // ── Mini Player Bar ──
          // Shown when a song is selected; hidden when nothing is loaded.
          Positioned(
            left: 0,
            right: 0,
            bottom: 80,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOut)),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: controller.currentSong != null
                  ? _buildMiniPlayer(context, controller)
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
      // ── Bottom Navigation ──
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ─────────────────────────────────────────────────
  // Mini Player — driven by PlayerController
  // ─────────────────────────────────────────────────

  Widget _buildMiniPlayer(
      BuildContext context, PlayerController controller) {
    final song = controller.currentSong!;
    final isUnavailable = controller.errorMessage != null;

    // Progress fraction (0.0 when no real playback available).
    final double progress =
        controller.duration.inMilliseconds > 0
            ? (controller.position.inMilliseconds /
                    controller.duration.inMilliseconds)
                .clamp(0.0, 1.0)
            : 0.0;

    return GestureDetector(
      onTap: () => _openFullPlayer(context),
      child: Container(
        key: ValueKey(song.id),
        margin: const EdgeInsets.symmetric(horizontal: 12),
        height: 64,
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // ── Progress bar at top ──
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 2.5,
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isUnavailable
                        ? Colors.white.withValues(alpha: 0.15)
                        : AppTheme.primaryPink,
                  ),
                ),
              ),

              // ── Row content ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    // ── Album artwork ──
                    _buildMiniArtwork(song),
                    const SizedBox(width: 12),

                    // ── Song info ──
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isUnavailable
                                ? '${song.artistName} · ${controller.errorMessage}'
                                : song.artistName,
                            style: TextStyle(
                              color: isUnavailable
                                  ? AppTheme.primaryPink
                                      .withValues(alpha: 0.8)
                                  : AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // ── Controls ──
                    _buildMiniControls(controller, isUnavailable),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniArtwork(Song song) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: AppTheme.primaryGradient,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: song.artworkUrl != null
            ? Image.network(
                song.artworkUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.music_note_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              )
            : const Icon(
                Icons.music_note_rounded,
                color: Colors.white,
                size: 22,
              ),
      ),
    );
  }

  Widget _buildMiniControls(
      PlayerController controller, bool isUnavailable) {
    final controlColor = isUnavailable
        ? AppTheme.textPrimary.withValues(alpha: 0.3)
        : AppTheme.textPrimary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Previous
        IconButton(
          icon: Icon(Icons.skip_previous_rounded, color: controlColor, size: 26),
          onPressed: isUnavailable
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  controller.previous();
                },
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36),
        ),

        // Play / Pause
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isUnavailable
                ? Colors.white.withValues(alpha: 0.08)
                : AppTheme.primaryPink,
            shape: BoxShape.circle,
          ),
          child: controller.isLoading
              ? Padding(
                  padding: const EdgeInsets.all(10),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: isUnavailable
                        ? AppTheme.textTertiary
                        : Colors.white,
                  ),
                )
              : IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    controller.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: isUnavailable
                        ? AppTheme.textTertiary
                        : Colors.white,
                    size: 24,
                  ),
                  onPressed: isUnavailable
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          controller.togglePlayPause();
                        },
                ),
        ),

        // Next
        IconButton(
          icon: Icon(Icons.skip_next_rounded, color: controlColor, size: 26),
          onPressed: isUnavailable
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  controller.next();
                },
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────
  // Full Player navigation
  // ─────────────────────────────────────────────────

  void _openFullPlayer(BuildContext context) {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const FullPlayerScreen(),
        transitionsBuilder: (_, animation, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          ),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  // ─────────────────────────────────────────────────
  // Bottom Navigation — unchanged from original
  // ─────────────────────────────────────────────────

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E).withValues(alpha: 0.98),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.06), width: 0.5),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
              _buildNavItem(
                  1, Icons.search_rounded, Icons.search_rounded, 'Search'),
              _buildNavItem(2, Icons.library_music_rounded,
                  Icons.library_music_outlined, 'Playlist'),
              _buildNavItem(3, Icons.auto_awesome_rounded,
                  Icons.auto_awesome_outlined, 'For You'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
      int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isActive ? activeIcon : inactiveIcon,
                key: ValueKey(isActive),
                color:
                    isActive ? AppTheme.primaryPink : AppTheme.textTertiary,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppTheme.primaryPink : AppTheme.textTertiary,
                fontSize: 10,
                fontWeight:
                    isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
