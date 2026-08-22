import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key});

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  final List<Map<String, dynamic>> _playlists = [
    {
      'title': 'Liked Songs',
      'songCount': 342,
      'icon': Icons.favorite_rounded,
      'colors': [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
      'isPinned': true,
    },
    {
      'title': 'Driving Vibes',
      'songCount': 56,
      'icon': Icons.directions_car_rounded,
      'colors': [const Color(0xFFEF4444), const Color(0xFFF59E0B)],
      'isPinned': true,
    },
    {
      'title': 'Late Night Feels',
      'songCount': 28,
      'icon': Icons.nightlight_round,
      'colors': [const Color(0xFF0EA5E9), const Color(0xFF6366F1)],
      'isPinned': false,
    },
    {
      'title': 'Workout Beast',
      'songCount': 75,
      'icon': Icons.fitness_center_rounded,
      'colors': [const Color(0xFFEF4444), const Color(0xFFDC2626)],
      'isPinned': false,
    },
    {
      'title': 'Throwback Jams',
      'songCount': 112,
      'icon': Icons.replay_rounded,
      'colors': [const Color(0xFFF59E0B), const Color(0xFFEC4899)],
      'isPinned': false,
    },
    {
      'title': 'Sunday Morning',
      'songCount': 34,
      'icon': Icons.wb_sunny_rounded,
      'colors': [const Color(0xFF14B8A6), const Color(0xFF059669)],
      'isPinned': false,
    },
    {
      'title': 'Focus Flow',
      'songCount': 45,
      'icon': Icons.psychology_rounded,
      'colors': [const Color(0xFF8B5CF6), const Color(0xFF3B82F6)],
      'isPinned': false,
    },
    {
      'title': 'Party Bangers',
      'songCount': 89,
      'icon': Icons.celebration_rounded,
      'colors': [const Color(0xFFEC4899), const Color(0xFFFA2D48)],
      'isPinned': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final pinnedPlaylists = _playlists.where((p) => p['isPinned'] == true).toList();
    final otherPlaylists = _playlists.where((p) => p['isPinned'] != true).toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── App Bar ──
        SliverAppBar(
          floating: true,
          backgroundColor: AppTheme.backgroundDark.withValues(alpha: 0.9),
          title: const Text('Library'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add_rounded, color: AppTheme.primaryPink, size: 28),
              onPressed: () {},
            ),
            const SizedBox(width: 8),
          ],
        ),

        // ── Quick Stats ──
        SliverToBoxAdapter(child: _buildQuickStats()),

        // ── Pinned Playlists ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
            child: Row(
              children: [
                const Icon(Icons.push_pin_rounded, color: AppTheme.primaryPink, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'Pinned',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildPinnedPlaylists(pinnedPlaylists)),

        // ── All Playlists ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Your Playlists',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  children: [
                    _buildSortChip('Recent', true),
                    const SizedBox(width: 8),
                    _buildSortChip('A-Z', false),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildPlaylistTile(otherPlaylists[index]),
            childCount: otherPlaylists.length,
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildQuickStats() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          _buildStatCard('Playlists', '${_playlists.length}', Icons.queue_music_rounded),
          const SizedBox(width: 12),
          _buildStatCard('Songs', '781', Icons.music_note_rounded),
          const SizedBox(width: 12),
          _buildStatCard('Artists', '124', Icons.person_rounded),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.primaryPink, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortChip(String label, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primaryPink.withValues(alpha: 0.15) : AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? AppTheme.primaryPink.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? AppTheme.primaryPink : AppTheme.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPinnedPlaylists(List<Map<String, dynamic>> playlists) {
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: playlists.length,
        itemBuilder: (context, index) {
          final playlist = playlists[index];
          return Container(
            width: 170,
            margin: const EdgeInsets.only(right: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: playlist['colors'] as List<Color>,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: (playlist['colors'] as List<Color>)[0].withValues(alpha: 0.3),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {},
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(playlist['icon'] as IconData, color: Colors.white, size: 24),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            playlist['title'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${playlist['songCount']} songs',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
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

  Widget _buildPlaylistTile(Map<String, dynamic> playlist) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Container(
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
                  // Playlist icon
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: playlist['colors'] as List<Color>,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Icon(playlist['icon'] as IconData, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          playlist['title'] as String,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${playlist['songCount']} songs • Playlist',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppTheme.textTertiary, size: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
