import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RecommendationScreen extends StatefulWidget {
  const RecommendationScreen({super.key});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  int _selectedChipIndex = 0;
  final List<String> _filterChips = ['All', 'For You', 'New Releases', 'Charts', 'Moods'];

  final List<Map<String, dynamic>> _dailyMixes = [
    {
      'title': 'Daily Mix 1',
      'subtitle': 'The Weeknd, Dua Lipa, SZA & more',
      'colors': [const Color(0xFFFA2D48), const Color(0xFF8B5CF6)],
    },
    {
      'title': 'Daily Mix 2',
      'subtitle': 'Drake, Travis Scott, Future & more',
      'colors': [const Color(0xFFF59E0B), const Color(0xFFEF4444)],
    },
    {
      'title': 'Daily Mix 3',
      'subtitle': 'Billie Eilish, Lorde, Lana & more',
      'colors': [const Color(0xFF0EA5E9), const Color(0xFF6366F1)],
    },
    {
      'title': 'Daily Mix 4',
      'subtitle': 'Bad Bunny, Shakira, J Balvin & more',
      'colors': [const Color(0xFF14B8A6), const Color(0xFF059669)],
    },
  ];

  final List<Map<String, dynamic>> _forYouAlbums = [
    {'title': 'Midnights', 'artist': 'Taylor Swift', 'year': '2022', 'color': const Color(0xFF1E3A5F)},
    {'title': 'SOS', 'artist': 'SZA', 'year': '2022', 'color': const Color(0xFF7C3AED)},
    {'title': 'Renaissance', 'artist': 'Beyoncé', 'year': '2022', 'color': const Color(0xFFDB2777)},
    {'title': 'Un Verano Sin Ti', 'artist': 'Bad Bunny', 'year': '2022', 'color': const Color(0xFF059669)},
    {'title': 'Harry\'s House', 'artist': 'Harry Styles', 'year': '2022', 'color': const Color(0xFFF59E0B)},
    {'title': 'Dawn FM', 'artist': 'The Weeknd', 'year': '2022', 'color': const Color(0xFFDC2626)},
  ];

  final List<Map<String, dynamic>> _newReleases = [
    {'title': 'Vampire', 'artist': 'Olivia Rodrigo', 'isNew': true, 'color': const Color(0xFFDC2626)},
    {'title': 'Paint The Town Red', 'artist': 'Doja Cat', 'isNew': true, 'color': const Color(0xFFEF4444)},
    {'title': 'Greedy', 'artist': 'Tate McRae', 'isNew': true, 'color': const Color(0xFF8B5CF6)},
    {'title': 'Water', 'artist': 'Tyla', 'isNew': false, 'color': const Color(0xFF0EA5E9)},
    {'title': 'Lovin On Me', 'artist': 'Jack Harlow', 'isNew': false, 'color': const Color(0xFFF59E0B)},
  ];

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── App Bar ──
        SliverAppBar(
          floating: true,
          backgroundColor: AppTheme.backgroundDark.withValues(alpha: 0.9),
          title: const Text('For You'),
          actions: [
            IconButton(
              icon: const Icon(Icons.tune_rounded, color: AppTheme.textPrimary),
              onPressed: () {},
            ),
            const SizedBox(width: 8),
          ],
        ),

        // ── Filter Chips ──
        SliverToBoxAdapter(child: _buildFilterChips()),

        // ── Featured Recommendation ──
        SliverToBoxAdapter(child: _buildFeaturedCard()),

        // ── Daily Mixes ──
        SliverToBoxAdapter(
          child: _buildSectionHeader('Your Daily Mixes', 'Made fresh for you'),
        ),
        SliverToBoxAdapter(child: _buildDailyMixes()),

        // ── Recommended Albums ──
        SliverToBoxAdapter(
          child: _buildSectionHeader('Recommended Albums', 'Based on your taste'),
        ),
        SliverToBoxAdapter(child: _buildRecommendedAlbums()),

        // ── New Releases ──
        SliverToBoxAdapter(
          child: _buildSectionHeader('New Releases', 'Fresh from the studio'),
        ),
        SliverToBoxAdapter(child: _buildNewReleases()),

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filterChips.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedChipIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedChipIndex = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primaryPink : AppTheme.surfaceDark,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isSelected ? AppTheme.primaryPink : Colors.white.withValues(alpha: 0.08),
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: AppTheme.primaryPink.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))]
                      : [],
                ),
                child: Text(
                  _filterChips[index],
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A3E), Color(0xFF0F0F2E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative gradient circles
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF8B5CF6).withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -40,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primaryPink.withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '🎵 PERSONALIZED',
                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Your 2024\nRewind Mix',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryPink,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                          SizedBox(width: 6),
                          Text('Play', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.shuffle_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 6),
                          Text('Shuffle', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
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
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            ],
          ),
          TextButton(
            onPressed: () {},
            child: const Text('See All', style: TextStyle(color: AppTheme.primaryPink, fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyMixes() {
    return SizedBox(
      height: 170,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _dailyMixes.length,
        itemBuilder: (context, index) {
          final mix = _dailyMixes[index];
          return Container(
            width: 150,
            margin: const EdgeInsets.only(right: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 115,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: mix['colors'] as List<Color>,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (mix['colors'] as List<Color>)[0].withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: Icon(Icons.music_note_rounded, size: 40, color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
                            const Spacer(),
                            Text(
                              mix['title'] as String,
                              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  mix['subtitle'] as String,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecommendedAlbums() {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _forYouAlbums.length,
        itemBuilder: (context, index) {
          final album = _forYouAlbums[index];
          return Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 145,
                  height: 145,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: album['color'] as Color,
                    boxShadow: [
                      BoxShadow(
                        color: (album['color'] as Color).withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Icon(Icons.album_rounded, size: 50, color: Colors.white.withValues(alpha: 0.4)),
                      ),
                      Positioned(
                        left: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            album['year'] as String,
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 145,
                  child: Text(
                    album['title'] as String,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: 145,
                  child: Text(
                    album['artist'] as String,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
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

  Widget _buildNewReleases() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: _newReleases.map((song) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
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
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: song['color'] as Color,
                        ),
                        child: Icon(Icons.music_note_rounded, color: Colors.white.withValues(alpha: 0.7), size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    song['title'] as String,
                                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (song['isNew'] == true) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryPink,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text('NEW', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(song['artist'] as String, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                          ],
                        ),
                      ),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryPink.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow_rounded, color: AppTheme.primaryPink, size: 22),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
