import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/music_player_service.dart';
import '../widgets/equalizer_visualizer.dart';
import 'music/music_home_screen.dart';
import 'music/music_search_screen.dart';
import 'music/music_explore_screen.dart';
import 'music/music_library_screen.dart';
import 'music/music_profile_screen.dart';
import 'music/now_playing_screen.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  int _currentNavIndex = 0; // 0: Home, 1: Search, 2: Disc/Explore, 3: Library, 4: Profile

  void _openNowPlaying() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const NowPlayingScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0); // slides up smoothly from bottom
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: Curves.easeOutCubic),
          );
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 380),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final playerService = MusicPlayerService.instance;

    return ListenableBuilder(
      listenable: playerService,
      builder: (context, _) {
        final currentTrack = playerService.currentTrack;
        final trackMaps = playerService.trackMaps;

        return Scaffold(
          backgroundColor: const Color(0xFF061224),
          body: Stack(
            children: [
              // 1. Exact Figma Ocean-Navy & Cyan Atmospheric Gradient Background
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-0.2, -0.7),
                    radius: 1.35,
                    colors: [
                      Color(0xFF144A75),
                      Color(0xFF0E3558),
                      Color(0xFF09223D),
                      Color(0xFF061426),
                      Color(0xFF040D1A),
                    ],
                    stops: [0.0, 0.30, 0.58, 0.82, 1.0],
                  ),
                ),
              ),

              // 2. Extra Top Cyan Glow Orb
              Positioned(
                top: -80,
                left: -30,
                child: Container(
                  width: size.width * 0.95,
                  height: size.height * 0.48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF00A3FF).withValues(alpha: 0.25),
                        const Color(0xFF0077B6).withValues(alpha: 0.12),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
              ),

              // 3. Ambient Mid-Right Glow
              Positioned(
                top: size.height * 0.20,
                right: -60,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF0E3F6D).withValues(alpha: 0.30),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Main View Content with IndexedStack of individual screens
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Expanded(
                      child: IndexedStack(
                        index: _currentNavIndex,
                        children: [
                          // Tab 0: Home
                          MusicHomeScreen(
                            tracks: trackMaps,
                            currentPlayingIndex: playerService.currentIndex,
                            isPlaying: playerService.isPlaying,
                            onPlayTrack: (idx) {
                              playerService.playTrack(idx);
                              _openNowPlaying();
                            },
                          ),
                          // Tab 1: Search
                          MusicSearchScreen(
                            tracks: trackMaps,
                            selectedTrackIndex: playerService.currentIndex,
                            onPlayTrack: (idx) {
                              playerService.playTrack(idx);
                              _openNowPlaying();
                            },
                          ),
                          // Tab 2: Explore / CD
                          MusicExploreScreen(
                            tracks: trackMaps,
                            onPlayTrack: (idx) {
                              playerService.playTrack(idx);
                              _openNowPlaying();
                            },
                          ),
                          // Tab 3: Library
                          MusicLibraryScreen(
                            onPlayTrack: (idx) {
                              playerService.playTrack(idx);
                              _openNowPlaying();
                            },
                            onBackToHome: () => setState(() => _currentNavIndex = 0),
                          ),
                          // Tab 4: Profile
                          MusicProfileScreen(
                            onBack: () => setState(() => _currentNavIndex = 0),
                          ),
                        ],
                      ),
                    ),
                    // Space for floating mini player and bottom bar
                    SizedBox(height: 175 + MediaQuery.of(context).padding.bottom),
                  ],
                ),
              ),

              // Floating Mini Player (linked to NowPlayingScreen)
              Positioned(
                left: 16,
                right: 16,
                bottom: 84 + MediaQuery.of(context).padding.bottom,
                child: _buildFloatingMiniPlayer(playerService, currentTrack),
              ),

              // Floating Glassmorphic Bottom Navigation Bar (5 Items)
              Positioned(
                left: 16,
                right: 16,
                bottom: 12 + MediaQuery.of(context).padding.bottom,
                child: _buildFloatingNavBar(),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // FLOATING MINI PLAYER
  // ==========================================
  Widget _buildFloatingMiniPlayer(MusicPlayerService playerService, dynamic track) {
    final isPlaying = playerService.isPlaying;
    final progress = playerService.progress;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openNowPlaying,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF0F1A2A).withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isPlaying ? const Color(0xFF00A3FF).withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.15),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: isPlaying ? const Color(0xFF00A3FF).withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.4),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Bottom edge progress bar
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(22)),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 3,
                      backgroundColor: Colors.white10,
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00A3FF)),
                    ),
                  ),
                ),

                // Main mini player content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      // Track Cover Thumbnail
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          track.cover,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 44,
                            height: 44,
                            color: const Color(0xFF1E3048),
                            child: const Icon(Icons.music_note, color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Title & Artist
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    track.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                if (isPlaying) ...[
                                  const SizedBox(width: 6),
                                  const EqualizerVisualizer(
                                    isPlaying: true,
                                    barCount: 3,
                                    height: 12,
                                    color: Color(0xFF00A3FF),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              track.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Cast Icon
                      IconButton(
                        icon: const Icon(Icons.speaker_group_outlined, color: Colors.white70, size: 20),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Streaming on iWire AirSound connected device'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),

                      // Play / Pause Icon Button
                      GestureDetector(
                        onTap: () => playerService.togglePlayPause(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF00A3FF).withValues(alpha: 0.2),
                            border: Border.all(color: const Color(0xFF00A3FF), width: 1.2),
                          ),
                          child: Center(
                            child: playerService.isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF00A3FF),
                                    ),
                                  )
                                : Icon(
                                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                    color: const Color(0xFF00A3FF),
                                    size: 24,
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // FLOATING BOTTOM NAVBAR (5 Icons)
  // ==========================================
  Widget _buildFloatingNavBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 62,
          decoration: BoxDecoration(
            color: const Color(0xFF08101E).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1.0,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_rounded, Icons.home_outlined),
              _buildNavItem(1, Icons.search_rounded, Icons.search_rounded),
              _buildNavItem(2, Icons.album_rounded, Icons.album_outlined),
              _buildNavItem(3, Icons.queue_music_rounded, Icons.queue_music_outlined),
              _buildNavItem(4, Icons.person_rounded, Icons.person_outline_rounded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon) {
    final isSelected = _currentNavIndex == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          _currentNavIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00A3FF).withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          isSelected ? activeIcon : inactiveIcon,
          color: isSelected ? const Color(0xFF00A3FF) : Colors.white.withValues(alpha: 0.6),
          size: 24,
        ),
      ),
    );
  }
}
