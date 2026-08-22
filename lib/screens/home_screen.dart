import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  // Mock data
  final List<Map<String, dynamic>> _recentlyPlayed = [
    {'title': 'Blinding Lights', 'artist': 'The Weeknd', 'color': const Color(0xFFE63946)},
    {'title': 'Levitating', 'artist': 'Dua Lipa', 'color': const Color(0xFF8B5CF6)},
    {'title': 'Stay', 'artist': 'Kid Laroi & JB', 'color': const Color(0xFF14B8A6)},
    {'title': 'Peaches', 'artist': 'Justin Bieber', 'color': const Color(0xFFF59E0B)},
    {'title': 'Good 4 U', 'artist': 'Olivia Rodrigo', 'color': const Color(0xFFEC4899)},
    {'title': 'Montero', 'artist': 'Lil Nas X', 'color': const Color(0xFF6366F1)},
  ];

  final List<Map<String, dynamic>> _trendingNow = [
    {'title': 'Anti-Hero', 'artist': 'Taylor Swift', 'plays': '2.1B', 'color': const Color(0xFF7C3AED)},
    {'title': 'Flowers', 'artist': 'Miley Cyrus', 'plays': '1.8B', 'color': const Color(0xFFDB2777)},
    {'title': 'Calm Down', 'artist': 'Rema & Selena', 'plays': '1.5B', 'color': const Color(0xFF059669)},
    {'title': 'Kill Bill', 'artist': 'SZA', 'plays': '1.3B', 'color': const Color(0xFFDC2626)},
    {'title': 'Creepin\'', 'artist': 'Metro Boomin', 'plays': '1.1B', 'color': const Color(0xFF2563EB)},
  ];

  final List<Map<String, dynamic>> _topArtists = [
    {'name': 'Taylor Swift', 'genre': 'Pop', 'color': const Color(0xFF8B5CF6)},
    {'name': 'Drake', 'genre': 'Hip-Hop', 'color': const Color(0xFFF59E0B)},
    {'name': 'The Weeknd', 'genre': 'R&B', 'color': const Color(0xFFE63946)},
    {'name': 'Bad Bunny', 'genre': 'Latin', 'color': const Color(0xFF14B8A6)},
    {'name': 'Billie Eilish', 'genre': 'Alt-Pop', 'color': const Color(0xFF6366F1)},
    {'name': 'Ed Sheeran', 'genre': 'Pop', 'color': const Color(0xFFEC4899)},
  ];

  final List<Map<String, dynamic>> _moodMixes = [
    {'title': 'Chill Vibes', 'subtitle': 'Relax & Unwind', 'icon': Icons.spa_rounded, 'colors': [const Color(0xFF0EA5E9), const Color(0xFF6366F1)]},
    {'title': 'Workout', 'subtitle': 'Push Your Limits', 'icon': Icons.fitness_center_rounded, 'colors': [const Color(0xFFEF4444), const Color(0xFFF59E0B)]},
    {'title': 'Focus', 'subtitle': 'Deep Concentration', 'icon': Icons.psychology_rounded, 'colors': [const Color(0xFF8B5CF6), const Color(0xFFEC4899)]},
    {'title': 'Party', 'subtitle': 'Turn It Up', 'icon': Icons.celebration_rounded, 'colors': [const Color(0xFFF59E0B), const Color(0xFFEF4444)]},
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── App Bar ──
          SliverAppBar(
            floating: true,
            backgroundColor: AppTheme.backgroundDark.withValues(alpha: 0.9),
            title: const Text('Listen Now'),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.textPrimary),
                onPressed: () {},
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppTheme.primaryPink,
                  child: const Text('A', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                ),
              ),
            ],
          ),

          // ── Hero Banner ──
          SliverToBoxAdapter(child: _buildHeroBanner()),

          // ── Mood Mixes ──
          SliverToBoxAdapter(child: _buildSectionHeader('Mood Mixes', 'Your vibe, your music')),
          SliverToBoxAdapter(child: _buildMoodMixes()),

          // ── Recently Played ──
          SliverToBoxAdapter(child: _buildSectionHeader('Recently Played', 'Jump back in')),
          SliverToBoxAdapter(child: _buildRecentlyPlayed()),

          // ── Trending Now ──
          SliverToBoxAdapter(child: _buildSectionHeader('Trending Now', '🔥 Hot tracks worldwide')),
          SliverToBoxAdapter(child: _buildTrendingList()),

          // ── Top Artists ──
          SliverToBoxAdapter(child: _buildSectionHeader('Top Artists', 'Artists you\'ll love')),
          SliverToBoxAdapter(child: _buildTopArtists()),

          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: AppTheme.heroGradient,
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPink.withValues(alpha: 0.3),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          // Music note icon
          Positioned(
            right: 30,
            bottom: 30,
            child: Icon(
              Icons.music_note_rounded,
              size: 80,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '✨ NEW RELEASE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Your Weekly\nDiscover Mix',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '30 fresh songs picked just for you',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'See All',
              style: TextStyle(
                color: AppTheme.primaryPink,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodMixes() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _moodMixes.length,
        itemBuilder: (context, index) {
          final mix = _moodMixes[index];
          return Container(
            width: 160,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: mix['colors'] as List<Color>,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(mix['icon'] as IconData, color: Colors.white, size: 28),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mix['title'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            mix['subtitle'] as String,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentlyPlayed() {
    return SizedBox(
      height: 190,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _recentlyPlayed.length,
        itemBuilder: (context, index) {
          final song = _recentlyPlayed[index];
          return Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Album art placeholder
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: [
                        song['color'] as Color,
                        (song['color'] as Color).withValues(alpha: 0.6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (song['color'] as Color).withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Icon(
                          Icons.music_note_rounded,
                          size: 44,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                      // Play button overlay
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 140,
                  child: Text(
                    song['title'] as String,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 140,
                  child: Text(
                    song['artist'] as String,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrendingList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: List.generate(_trendingNow.length, (index) {
          final song = _trendingNow[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.05),
                width: 1,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      // Rank number
                      SizedBox(
                        width: 28,
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: index < 3 ? AppTheme.primaryPink : AppTheme.textTertiary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Album art
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LinearGradient(
                            colors: [
                              song['color'] as Color,
                              (song['color'] as Color).withValues(alpha: 0.5),
                            ],
                          ),
                        ),
                        child: Icon(Icons.music_note_rounded, color: Colors.white.withValues(alpha: 0.7), size: 24),
                      ),
                      const SizedBox(width: 14),
                      // Song info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              song['title'] as String,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              song['artist'] as String,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Play count
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryPink.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          song['plays'] as String,
                          style: const TextStyle(
                            color: AppTheme.primaryPink,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.more_vert_rounded, color: AppTheme.textTertiary, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTopArtists() {
    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _topArtists.length,
        itemBuilder: (context, index) {
          final artist = _topArtists[index];
          return Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Column(
              children: [
                // Circular avatar with gradient border
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        artist['color'] as Color,
                        (artist['color'] as Color).withValues(alpha: 0.4),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (artist['color'] as Color).withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      (artist['name'] as String).split(' ').map((w) => w[0]).take(2).join(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  artist['name'] as String,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  artist['genre'] as String,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
