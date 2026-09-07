import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/equalizer_visualizer.dart';

class MusicSearchScreen extends StatefulWidget {
  final List<Map<String, dynamic>> tracks;
  final int selectedTrackIndex;
  final Function(int) onPlayTrack;

  const MusicSearchScreen({
    super.key,
    required this.tracks,
    required this.selectedTrackIndex,
    required this.onPlayTrack,
  });

  @override
  State<MusicSearchScreen> createState() => _MusicSearchScreenState();
}

class _MusicSearchScreenState extends State<MusicSearchScreen> {
  String _selectedSearchFilter = 'All Results';
  final TextEditingController _searchController = TextEditingController(text: 'Taylor Swift');

  final List<String> _searchFilters = ['All Results', 'Library', 'Artists', 'Album'];

  final List<Map<String, String>> _allArtists = [
    {
      'name': 'Taylor Swift',
      'image': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&auto=format&fit=crop&q=80',
    },
    {
      'name': 'The Weeknd',
      'image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
    },
    {
      'name': 'Daft Punk',
      'image': 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=200&auto=format&fit=crop&q=80',
    },
    {
      'name': 'Akon',
      'image': 'https://images.unsplash.com/photo-1499364615650-ec38552f4f34?w=200&auto=format&fit=crop&q=80',
    },
    {
      'name': 'DJ Khaled',
      'image': 'https://images.unsplash.com/photo-1516280440614-37939bbacd81?w=200&auto=format&fit=crop&q=80',
    },
  ];

  late List<Map<String, dynamic>> _filteredSongs;

  @override
  void initState() {
    super.initState();
    _filterSongs(_searchController.text);
  }

  void _filterSongs(String query) {
    final cleanQuery = query.trim().toLowerCase();
    setState(() {
      if (cleanQuery.isEmpty) {
        _filteredSongs = List.generate(widget.tracks.length, (index) {
          final t = Map<String, dynamic>.from(widget.tracks[index]);
          t['globalIndex'] = index;
          return t;
        });
      } else {
        final results = <Map<String, dynamic>>[];
        for (int i = 0; i < widget.tracks.length; i++) {
          final t = widget.tracks[i];
          final title = (t['title'] ?? '').toString().toLowerCase();
          final artist = (t['artist'] ?? '').toString().toLowerCase();
          final album = (t['album'] ?? '').toString().toLowerCase();
          final desc = (t['desc'] ?? '').toString().toLowerCase();

          bool matches = title.contains(cleanQuery) ||
              artist.contains(cleanQuery) ||
              album.contains(cleanQuery) ||
              desc.contains(cleanQuery);

          if (_selectedSearchFilter == 'Artists') {
            matches = artist.contains(cleanQuery);
          } else if (_selectedSearchFilter == 'Album') {
            matches = album.contains(cleanQuery);
          }

          if (matches) {
            final song = Map<String, dynamic>.from(t);
            song['globalIndex'] = i;
            results.add(song);
          }
        }
        _filteredSongs = results;
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          // 1. Search Input Field + Clear / Filter/Sort Icon
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF14243B).withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFF335580).withValues(alpha: 0.45),
                        width: 1.0,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, color: Colors.white.withValues(alpha: 0.8), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: _filterSongs,
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                            decoration: InputDecoration(
                              hintText: 'Search songs, artists, albums...',
                              hintStyle: GoogleFonts.inter(color: Colors.white38),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              _searchController.clear();
                              _filterSongs('');
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Icon(Icons.close_rounded, color: Colors.white60, size: 18),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF14243B).withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF335580).withValues(alpha: 0.45),
                      width: 1.0,
                    ),
                  ),
                  child: const Icon(Icons.swap_vert_rounded, color: Colors.white, size: 22),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 2. Filter Chips (All Results, Library, Artists, Album)
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _searchFilters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final filter = _searchFilters[index];
                final isSelected = _selectedSearchFilter == filter;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      _selectedSearchFilter = filter;
                    });
                    _filterSongs(_searchController.text);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF1D375B).withValues(alpha: 0.85)
                          : const Color(0xFF0F1E33).withValues(alpha: 0.50),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF00A3FF)
                            : Colors.white.withValues(alpha: 0.12),
                        width: 1.2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        filter,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.70),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // 3. Search Results Glassmorphic Container
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF223654).withValues(alpha: 0.65),
                        const Color(0xFF142236).withValues(alpha: 0.55),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF4A729E).withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF00A3FF),
                            ),
                            child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _searchController.text.isEmpty
                                      ? 'All Music Tracks'
                                      : 'Results for "${_searchController.text}"',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '${_filteredSongs.length} tracks found',
                                  style: GoogleFonts.inter(fontSize: 11, color: Colors.white54),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.more_horiz_rounded, color: Colors.white.withValues(alpha: 0.75), size: 24),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Songs List
                      if (_filteredSongs.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Column(
                              children: [
                                const Icon(Icons.search_off_rounded, color: Colors.white38, size: 40),
                                const SizedBox(height: 8),
                                Text(
                                  'No matching songs found',
                                  style: GoogleFonts.inter(color: Colors.white60, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _filteredSongs.length,
                          separatorBuilder: (context, index) => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: SizedBox(height: 10),
                          ),
                          itemBuilder: (context, index) {
                            final song = _filteredSongs[index];
                            final trackGlobalIndex = song['globalIndex'] as int;
                            final isCurrentTrack = widget.selectedTrackIndex == trackGlobalIndex;

                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => widget.onPlayTrack(trackGlobalIndex),
                              child: Container(
                                color: Colors.transparent,
                                child: Row(
                                  children: [
                                    // Album Art Thumbnail with active indicator
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.network(
                                            (song['cover'] ?? '').toString(),
                                            width: 48,
                                            height: 48,
                                            fit: BoxFit.cover,
                                            loadingBuilder: (context, child, loadingProgress) {
                                              if (loadingProgress == null) return child;
                                              return Container(
                                                width: 48,
                                                height: 48,
                                                color: const Color(0xFF1D324E),
                                                child: const Center(
                                                  child: SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF00A3FF)),
                                                  ),
                                                ),
                                              );
                                            },
                                            errorBuilder: (context, error, stackTrace) => Container(
                                              width: 48,
                                              height: 48,
                                              color: const Color(0xFF1D324E),
                                              child: const Icon(Icons.music_note, color: Colors.white, size: 22),
                                            ),
                                          ),
                                        ),
                                        if (isCurrentTrack)
                                          Positioned.fill(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(alpha: 0.45),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: const Center(
                                                child: EqualizerVisualizer(barCount: 3, isPlaying: true, height: 16),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            (song['title'] ?? '').toString(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(
                                              fontSize: 14.5,
                                              fontWeight: isCurrentTrack ? FontWeight.w700 : FontWeight.w600,
                                              color: isCurrentTrack ? const Color(0xFF00A3FF) : Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${song['artist'] ?? ''} • ${song['album'] ?? ''}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                              color: isCurrentTrack ? const Color(0xFF00A3FF).withValues(alpha: 0.8) : const Color(0xFF8F9FA8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Action Icons
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Downloading ${(song['title'] ?? '')}...')),
                                        );
                                      },
                                      child: const Icon(Icons.arrow_downward_rounded, color: Color(0xFF8F9FA8), size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Added ${(song['title'] ?? '')} to Favorites!')),
                                        );
                                      },
                                      child: const Icon(Icons.star_border_rounded, color: Color(0xFF8F9FA8), size: 18),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),

          // 4. "Artists >" Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Artists',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Horizontal Artists circular portraits
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _allArtists.length,
              separatorBuilder: (context, index) => const SizedBox(width: 18),
              itemBuilder: (context, index) {
                final artist = _allArtists[index];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    _searchController.text = artist['name']!;
                    _filterSongs(artist['name']!);
                  },
                  child: _buildArtistCircle(artist['name']!, artist['image']!),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildArtistCircle(String name, String image) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: Image.network(
              image,
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 70,
                height: 70,
                color: const Color(0xFF1B2E4B),
                child: const Icon(Icons.person, color: Colors.white),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
