import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/song.dart';
import '../models/artist.dart';
import '../models/album.dart';
import '../models/search_response.dart';
import '../services/api_service.dart';
import '../services/player_controller.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isSearching = false;

  // ── Search state ──
  SearchResponse? _searchResults;
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _debounceTimer;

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
    _debounceTimer?.cancel();
    _apiService.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    // Cancel any pending search
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = null;
        _isLoading = false;
        _errorMessage = null;
      });
      return;
    }

    setState(() => _isSearching = true);

    // Debounce: wait 500ms after user stops typing
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await _apiService.search(query);
      if (!mounted) return;
      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
        _isLoading = false;
      });
    }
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
                              _onSearchChanged('');
                            },
                          )
                        : const Icon(Icons.mic_none_rounded, color: AppTheme.textTertiary, size: 22),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onChanged: _onSearchChanged,
                ),
              ),
            ),
          ),
        ),

        // ── Content: either search results or browse view ──
        if (_isSearching) ..._buildSearchResultsView() else ..._buildBrowseView(),

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  // ──────────────────────────────────────────────
  // Browse view (default — unchanged from original)
  // ──────────────────────────────────────────────

  List<Widget> _buildBrowseView() {
    return [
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
    ];
  }

  // ──────────────────────────────────────────────
  // Search results view (new — API-driven)
  // ──────────────────────────────────────────────

  List<Widget> _buildSearchResultsView() {
    // Loading state
    if (_isLoading) {
      return [
        SliverToBoxAdapter(child: _buildLoadingShimmer()),
      ];
    }

    // Error state
    if (_errorMessage != null) {
      return [
        SliverToBoxAdapter(child: _buildErrorView()),
      ];
    }

    // No results
    if (_searchResults != null && _searchResults!.isEmpty) {
      return [
        SliverToBoxAdapter(child: _buildNoResultsView()),
      ];
    }

    // Results
    if (_searchResults != null && _searchResults!.isNotEmpty) {
      return [
        // Artists section
        if (_searchResults!.artists.isNotEmpty) ...[
          SliverToBoxAdapter(child: _buildResultsSectionHeader('Artists')),
          SliverToBoxAdapter(child: _buildArtistResults()),
        ],

        // Songs section
        if (_searchResults!.songs.isNotEmpty) ...[
          SliverToBoxAdapter(child: _buildResultsSectionHeader('Songs')),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildSongTile(_searchResults!.songs[index]),
              childCount: _searchResults!.songs.length,
            ),
          ),
        ],

        // Albums section
        if (_searchResults!.albums.isNotEmpty) ...[
          SliverToBoxAdapter(child: _buildResultsSectionHeader('Albums')),
          SliverToBoxAdapter(child: _buildAlbumResults()),
        ],
      ];
    }

    // Typing but no search fired yet (debounce window)
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Center(
            child: Text(
              'Type to search…',
              style: TextStyle(
                color: AppTheme.textTertiary,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildResultsSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
    );
  }

  // ── Song result tile ──

  Widget _buildSongTile(Song song) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
            onTap: () {
              // Tap a search result → load all visible songs as queue.
              final songs = _searchResults?.songs ?? [];
              if (songs.isEmpty) return;
              final index = songs.indexOf(song);
              context
                  .read<PlayerController>()
                  .playQueue(songs, startIndex: index >= 0 ? index : 0);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  // Artwork
                  _buildArtwork(song.artworkUrl, size: 50, borderRadius: 10),
                  const SizedBox(width: 14),
                  // Song info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${song.artistName}${song.albumName != null ? ' • ${song.albumName}' : ''}',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // Duration
                  if (song.duration != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        song.duration!,
                        style: const TextStyle(
                          color: AppTheme.textTertiary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                  const Icon(Icons.more_vert_rounded, color: AppTheme.textTertiary, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Artist results (horizontal scroll) ──

  Widget _buildArtistResults() {
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _searchResults!.artists.length,
        itemBuilder: (context, index) {
          final Artist artist = _searchResults!.artists[index];
          return Padding(
            padding: const EdgeInsets.only(right: 18),
            child: GestureDetector(
              onTap: () {
                // TODO: navigate to artist page
              },
              child: Column(
                children: [
                  // Circular avatar
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryPink.withValues(alpha: 0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: artist.thumbnailUrl != null
                          ? Image.network(
                              artist.thumbnailUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _buildArtistPlaceholder(artist.name),
                            )
                          : _buildArtistPlaceholder(artist.name),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 88,
                    child: Text(
                      artist.name,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (artist.subscribers != null)
                    SizedBox(
                      width: 88,
                      child: Text(
                        artist.subscribers!,
                        style: const TextStyle(
                          color: AppTheme.textTertiary,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildArtistPlaceholder(String name) {
    final initials = name.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase();
    return Container(
      width: 88,
      height: 88,
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // ── Album results (horizontal scroll) ──

  Widget _buildAlbumResults() {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _searchResults!.albums.length,
        itemBuilder: (context, index) {
          final Album album = _searchResults!.albums[index];
          return Padding(
            padding: const EdgeInsets.only(right: 14),
            child: GestureDetector(
              onTap: () {
                // TODO: navigate to album page
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Album artwork
                  _buildArtwork(album.artworkUrl, size: 145, borderRadius: 14),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 145,
                    child: Text(
                      album.title,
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
                    width: 145,
                    child: Text(
                      '${album.artistName ?? "Unknown"}${album.year != null ? ' • ${album.year}' : ''}',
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
            ),
          );
        },
      ),
    );
  }

  // ── Shared artwork widget ──

  Widget _buildArtwork(String? url, {required double size, required double borderRadius}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: AppTheme.surfaceLight,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: url != null
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _artworkPlaceholder(size),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return _artworkLoadingPlaceholder(size);
                },
              )
            : _artworkPlaceholder(size),
      ),
    );
  }

  Widget _artworkPlaceholder(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
      child: Icon(
        Icons.music_note_rounded,
        color: Colors.white.withValues(alpha: 0.6),
        size: size * 0.4,
      ),
    );
  }

  Widget _artworkLoadingPlaceholder(double size) {
    return Container(
      width: size,
      height: size,
      color: AppTheme.surfaceLight,
      child: Center(
        child: SizedBox(
          width: size * 0.3,
          height: size * 0.3,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryPink),
          ),
        ),
      ),
    );
  }

  // ── Loading shimmer ──

  Widget _buildLoadingShimmer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(6, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppTheme.surfaceLight,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 140,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 100,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── Error view ──

  Widget _buildErrorView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 60),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.primaryPink.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.wifi_off_rounded, color: AppTheme.primaryPink, size: 32),
          ),
          const SizedBox(height: 16),
          const Text(
            'Connection Error',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage ?? 'Could not connect to the server.',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              if (_searchController.text.isNotEmpty) {
                _performSearch(_searchController.text);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.primaryPink,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── No results view ──

  Widget _buildNoResultsView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 60),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.search_off_rounded, color: AppTheme.textTertiary, size: 32),
          ),
          const SizedBox(height: 16),
          const Text(
            'No Results Found',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching for something else.',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  // Original browse widgets (preserved exactly)
  // ──────────────────────────────────────────────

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
                onTap: () {
                  // Tap a top search → fill the text field and search
                  final query = search['title'] ?? '';
                  _searchController.text = query;
                  _onSearchChanged(query);
                },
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
