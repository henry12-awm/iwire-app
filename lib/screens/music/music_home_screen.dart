import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/iwire_logo.dart';
import '../../widgets/equalizer_visualizer.dart';

class MusicHomeScreen extends StatelessWidget {
  final List<Map<String, dynamic>> tracks;
  final Function(int) onPlayTrack;
  final int currentPlayingIndex;
  final bool isPlaying;

  const MusicHomeScreen({
    super.key,
    required this.tracks,
    required this.onPlayTrack,
    this.currentPlayingIndex = 0,
    this.isPlaying = false,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Home',
                  style: GoogleFonts.inter(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                Row(
                  children: [
                    const IWireLogo(size: 26),
                    const SizedBox(width: 8),
                    Text(
                      'iWire Music',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF00A3FF),
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Section 1: Find Your Mood
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              'Find Your Mood',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(
            height: 255,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              itemCount: tracks.length >= 3 ? 3 : tracks.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final track = tracks[index];
                return _buildMoodCard(track, index);
              },
            ),
          ),

          const SizedBox(height: 12),

          // Section 2: Top Pick's
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              "Top Pick's",
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(
            height: 255,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              itemCount: tracks.length >= 6 ? 3 : (tracks.length - 2).clamp(0, 3),
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final realIndex = (index + 2) % tracks.length;
                final track = tracks[realIndex];
                return _buildMoodCard(track, realIndex);
              },
            ),
          ),

          const SizedBox(height: 12),

          // Section 3: World of Metallica
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'World of Metallica',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, color: Colors.white.withValues(alpha: 0.6), size: 16),
              ],
            ),
          ),
          SizedBox(
            height: 185,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              itemCount: tracks.length >= 8 ? 3 : (tracks.length - 5).clamp(0, 3),
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final realIndex = (index + 5) % tracks.length;
                final track = tracks[realIndex];
                return _buildSquareArtistCard(track, realIndex);
              },
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildMoodCard(Map<String, dynamic> track, int index) {
    final isThisPlaying = (currentPlayingIndex == index && isPlaying);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        onPlayTrack(index);
      },
      child: Container(
        width: 145,
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: isThisPlaying
                    ? Border.all(color: const Color(0xFF00A3FF), width: 2.0)
                    : Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: isThisPlaying
                        ? const Color(0xFF00A3FF).withValues(alpha: 0.4)
                        : Colors.black.withValues(alpha: 0.55),
                    blurRadius: isThisPlaying ? 18 : 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    Image.network(
                      track['cover'],
                      width: 145,
                      height: 145,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 145,
                        height: 145,
                        color: const Color(0xFF1B2E4B),
                        child: const Icon(Icons.music_note, color: Colors.white, size: 40),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: isThisPlaying ? const Color(0xFF00A3FF) : Colors.black.withValues(alpha: 0.70),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: isThisPlaying
                            ? const EqualizerVisualizer(isPlaying: true, barCount: 3, height: 12, color: Colors.white)
                            : const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              track['title'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isThisPlaying ? const Color(0xFF00A3FF) : Colors.white,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              track['desc'] ?? track['artist'],
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.55),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSquareArtistCard(Map<String, dynamic> track, int index) {
    final isThisPlaying = (currentPlayingIndex == index && isPlaying);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        onPlayTrack(index);
      },
      child: Container(
        width: 120,
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: isThisPlaying
                    ? Border.all(color: const Color(0xFF00A3FF), width: 2.0)
                    : Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: isThisPlaying
                        ? const Color(0xFF00A3FF).withValues(alpha: 0.4)
                        : Colors.black.withValues(alpha: 0.5),
                    blurRadius: isThisPlaying ? 16 : 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  children: [
                    Image.network(
                      track['cover'],
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 120,
                        height: 120,
                        color: const Color(0xFF1B2E4B),
                        child: const Icon(Icons.music_note, color: Colors.white),
                      ),
                    ),
                    if (isThisPlaying)
                      Positioned(
                        bottom: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFF00A3FF),
                            shape: BoxShape.circle,
                          ),
                          child: const EqualizerVisualizer(isPlaying: true, barCount: 3, height: 10, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              track['title'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isThisPlaying ? const Color(0xFF00A3FF) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
