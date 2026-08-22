import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  final List<Map<String, dynamic>> _categories = [
    {'title': 'Pop', 'icon': Icons.star_rounded, 'colors': [const Color(0xFFFA2D48), const Color(0xFFFF6B81)]},
    {'title': 'Hip-Hop', 'icon': Icons.headphones_rounded, 'colors': [const Color(0xFFF59E0B), const Color(0xFFEF4444)]},
    {'title': 'R&B', 'icon': Icons.nightlife_rounded, 'colors': [const Color(0xFF8B5CF6), const Color(0xFFEC4899)]},
    {'title': 'Rock', 'icon': Icons.electric_bolt_rounded, 'colors': [const Color(0xFFEF4444), const Color(0xFFDC2626)]},
    {'title': 'Electronic', 'icon': Icons.graphic_eq_rounded, 'colors': [const Color(0xFF0EA5E9), const Color(0xFF6366F1)]},
    {'title': 'Jazz', 'icon': Icons.piano_rounded, 'colors': [const Color(0xFF14B8A6), const Color(0xFF059669)]},
    {'title': 'Classical', 'icon': Icons.music_note_rounded, 'colors': [const Color(0xFF6366F1), const Color(0xFF8B5CF6)]},
    {'title': 'Latin', 'icon': Icons.local_fire_department_rounded, 'colors': [const Color(0xFFF59E0B), const Color(0xFFEF4444)]},
    {'title': 'Country', 'icon': Icons.landscape_rounded, 'colors': [const Color(0xFF059669), const Color(0xFF14B8A6)]},
    {'title': 'Indie', 'icon': Icons.album_rounded, 'colors': [const Color(0xFFEC4899), const Color(0xFF8B5CF6)]},
    {'title': 'K-Pop', 'icon': Icons.favorite_rounded, 'colors': [const Color(0xFFFA2D48), const Color(0xFF8B5CF6)]},
    {'title': 'Podcasts', 'icon': Icons.mic_rounded, 'colors': [const Color(0xFF2563EB), const Color(0xFF0EA5E9)]},
  ];

  final List<Map<String, String>> _topSearches = [
    {'title': 'Taylor Swift - Karma', 'type': 'Song'},
    {'title': 'Bad Bunny', 'type': 'Artist'},
    {'title': 'Midnights Album', 'type': 'Album'},
    {'title': 'SZA - Kill Bill', 'type': 'Song'},
    {'title': 'Today\'s Top Hits', 'type': 'Playlist'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── App Bar ──
        SliverAppBar(
          floating: true,
          backgroundColor: AppTheme.backgroundDark.withValues(alpha: 0.9),
          title: const Text('Search'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'Artists, Songs, Lyrics, and More',
                    hintStyle: TextStyle(
                      color: AppTheme.textTertiary,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textTertiary, size: 22),
                    suffixIcon: _isSearching
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, color: AppTheme.textTertiary, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _isSearching = false);
                            },
                          )
                        : const Icon(Icons.mic_none_rounded, color: AppTheme.textTertiary, size: 22),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onChanged: (value) {
                    setState(() => _isSearching = value.isNotEmpty);
                  },
                ),
              ),
            ),
          ),
        ),

        // ── Top Searches ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Top Searches',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildTopSearches()),

        // ── Browse Categories ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 12),
            child: Text(
              'Browse Categories',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.7,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final category = _categories[index];
                return _buildCategoryCard(category);
              },
              childCount: _categories.length,
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildTopSearches() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: _topSearches.map((search) {
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: AppTheme.primaryGradient,
                        ),
                        child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          search['title']!,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          search['type']!,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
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

  Widget _buildCategoryCard(Map<String, dynamic> category) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: category['colors'] as List<Color>,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: (category['colors'] as List<Color>)[0].withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {},
          child: Stack(
            children: [
              Positioned(
                right: -8,
                bottom: -8,
                child: Icon(
                  category['icon'] as IconData,
                  size: 60,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  category['title'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
