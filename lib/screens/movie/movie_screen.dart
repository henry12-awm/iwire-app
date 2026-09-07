import 'dart:ui';
import 'package:flutter/material.dart';

import 'movie_home_screen.dart';
import 'movie_search_screen.dart';
import 'movie_explore_screen.dart';
import 'movie_library_screen.dart';
import 'movie_profile_screen.dart';

class MovieScreen extends StatefulWidget {
  const MovieScreen({super.key});

  @override
  State<MovieScreen> createState() => _MovieScreenState();
}

class _MovieScreenState extends State<MovieScreen> {
  int _currentNavIndex = 0; // 0: Home, 1: Search, 2: Compass/Explore, 3: Library, 4: Profile

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF061224),
      body: Stack(
        children: [
          // 1. Atmospheric Deep Ocean / Navy Background Gradient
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

          // 2. Top Cyan Ambient Glow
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
                    const Color(0xFF00A3FF).withValues(alpha: 0.20),
                    const Color(0xFF0077B6).withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),

          // Main View Tabs (IndexedStack)
          SafeArea(
            bottom: false,
            child: IndexedStack(
              index: _currentNavIndex,
              children: [
                // Tab 0: Home (Screen 1 in Figma)
                const MovieHomeScreen(),
                // Tab 1: Search (Screen 3 in Figma)
                const MovieSearchScreen(),
                // Tab 2: Explore
                const MovieExploreScreen(),
                // Tab 3: Library (Screen 4 in Figma)
                MovieLibraryScreen(
                  onBackToHome: () => setState(() => _currentNavIndex = 0),
                ),
                // Tab 4: Profile
                MovieProfileScreen(
                  onBack: () => setState(() => _currentNavIndex = 0),
                ),
              ],
            ),
          ),

          // Floating Glassmorphic Bottom Navigation Bar (5 Items matching Figma)
          Positioned(
            left: 16,
            right: 16,
            bottom: 12 + MediaQuery.of(context).padding.bottom,
            child: _buildFloatingNavBar(),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // FLOATING BOTTOM NAVBAR (5 Icons matching Figma)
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
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_rounded, Icons.home_outlined),
              _buildNavItem(1, Icons.search_rounded, Icons.search_rounded),
              _buildNavItem(2, Icons.explore_rounded, Icons.explore_outlined),
              _buildNavItem(3, Icons.video_library_rounded, Icons.video_library_outlined),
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
