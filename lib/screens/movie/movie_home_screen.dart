import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/iwire_logo.dart';
import 'movie_details_screen.dart';

class MovieHomeScreen extends StatefulWidget {
  const MovieHomeScreen({super.key});

  @override
  State<MovieHomeScreen> createState() => _MovieHomeScreenState();
}

class _MovieHomeScreenState extends State<MovieHomeScreen> {
  int _selectedFilterIndex = 0;
  final List<String> _filters = ['For You', 'New', 'Trending', 'Genre'];

  late final PageController _bannerPageController;
  int _currentBannerIndex = 0;
  Timer? _bannerTimer;

  // Hero Featured Carousel Slides
  final List<Map<String, dynamic>> _heroBanners = [
    {
      'title': 'Stranger Worlds',
      'subtitle': 'A new universe awaits you.',
      'poster': 'assets/images/stranger_worlds_hero.jpg',
      'isAsset': true,
      'year': '2025',
      'genre': 'Sci-Fi • Adventure • Thriller',
      'plot': 'When a cosmic distortion bridges alternate dimensions, a team of explorers must navigate uncharted stellar realms to safeguard humanity.',
    },
    {
      'title': 'Furiosa',
      'subtitle': 'A Mad Max Saga',
      'poster': 'https://image.tmdb.org/t/p/w500/iADOJ8Zymht2JPMoy3R7xUMZ51.jpg',
      'isAsset': false,
      'year': '2024',
      'genre': 'Action • Sci-Fi • Adventure',
      'plot': 'As the world fell, young Furiosa is snatched from the Green Place of Many Mothers and falls into the hands of a great Biker Horde led by the Warlord Dementus.',
    },
    {
      'title': 'Dune: Part Two',
      'subtitle': 'Long live the fighters.',
      'poster': 'https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg',
      'isAsset': false,
      'year': '2024',
      'genre': 'Sci-Fi • Adventure • Drama',
      'plot': 'Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.',
    },
    {
      'title': 'Deadpool & Wolverine',
      'subtitle': 'Come together.',
      'poster': 'https://image.tmdb.org/t/p/w500/8cdWjvZQUExUUTzyp4t6EDMubfO.jpg',
      'isAsset': false,
      'year': '2024',
      'genre': 'Action • Comedy • Sci-Fi',
      'plot': 'A listless Wade Wilson toils away in civilian life until a threat to his home world sends him reluctantly teaming up with an even more reluctant Wolverine.',
    },
  ];

  final List<Map<String, dynamic>> _continueWatching = [
    {
      'title': 'Furiosa',
      'poster': 'https://image.tmdb.org/t/p/w500/iADOJ8Zymht2JPMoy3R7xUMZ51.jpg',
      'progress': 0.65,
      'year': '2024',
      'genre': 'Action • Sci-Fi',
      'plot': 'As the world fell, young Furiosa is snatched from the Green Place of Many Mothers and falls into the hands of a great Biker Horde led by the Warlord Dementus.',
    },
    {
      'title': 'The Batman',
      'poster': 'https://image.tmdb.org/t/p/w500/74xTEgt7R36Fpooo50r9T25onhq.jpg',
      'progress': 0.40,
      'year': '2022',
      'genre': 'Action • Crime • Mystery',
      'plot': 'When a sadistic serial killer begins murdering key political figures in Gotham, Batman is forced to investigate the city hidden corruption.',
    },
    {
      'title': 'Joker',
      'poster': 'https://image.tmdb.org/t/p/w500/udDclJoHjfjb8Ekgsd4FDteOkCU.jpg',
      'progress': 0.85,
      'year': '2019',
      'genre': 'Drama • Crime • Thriller',
      'plot': 'During the 1980s, a failed stand-up comedian is driven to insanity and turns to a life of crime and chaos in Gotham City.',
    },
    {
      'title': 'Interstellar',
      'poster': 'https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
      'progress': 0.50,
      'year': '2014',
      'genre': 'Sci-Fi • Adventure • Drama',
      'plot': 'A team of explorers travel through a wormhole in space in an attempt to ensure humanity survival.',
    },
  ];

 final List<Map<String, dynamic>> _trendingMovies = [
  {
    'title': 'Deadpool & Wolverine',
    'poster': 'https://image.tmdb.org/t/p/w500/8cdWjvZQUExUUTzyp4t6EDMubfO.jpg',
    'year': '2024',
    'genre': 'Action • Comedy • Sci-Fi',
    'plot':
        'A listless Wade Wilson toils away in civilian life until a threat to his universe sends him teaming up with Wolverine.',
  },
  {
    'title': 'Fast X',
    'poster': 'https://image.tmdb.org/t/p/w500/fiVW06jE7z9YnO4trhaMEdclSiC.jpg',
    'year': '2023',
    'genre': 'Action • Racing',
    'plot':
        'Dom Toretto and his family are targeted by the vengeful son of drug kingpin Hernan Reyes.',
  },
  {
    'title': 'Dune: Part Two',
    'poster': 'https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg',
    'year': '2024',
    'genre': 'Sci-Fi • Adventure',
    'plot':
        'Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.',
  },
  {
    'title': 'Oppenheimer',
    'poster': 'https://image.tmdb.org/t/p/w500/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg',
    'year': '2023',
    'genre': 'Biography • Drama • History',
    'plot':
        'The story of American scientist J. Robert Oppenheimer and his role in the development of the atomic bomb.',
  },
];

  @override
  void initState() {
    super.initState();
    _bannerPageController = PageController();
    _startBannerAutoSlide();
  }

  void _startBannerAutoSlide() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;
      if (_bannerPageController.hasClients) {
        final nextPage = (_currentBannerIndex + 1) % _heroBanners.length;
        _bannerPageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerPageController.dispose();
    super.dispose();
  }

  void _openMovieDetails(Map<String, dynamic> movie) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => MovieDetailsScreen(movie: movie),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  Widget _buildPosterImage(String posterUrl, {bool isAsset = false, BoxFit fit = BoxFit.cover}) {
    if (isAsset || posterUrl.startsWith('assets/')) {
      return Image.asset(
        posterUrl,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFF172C48),
          child: const Center(
            child: Icon(Icons.movie_rounded, color: Color(0xFF00A3FF), size: 36),
          ),
        ),
      );
    }
    return Image.network(
      posterUrl,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: const Color(0xFF13243A),
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00A3FF)),
              ),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFF182A42),
        child: const Center(
          child: Icon(Icons.broken_image_rounded, color: Colors.white38, size: 28),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Header (Home + iWire Films Logo)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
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
                      'iWire Films',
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

          // 2. Top Filter Capsule Chips [ For You, New, Trending, Genre ]
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF102035).withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFF2C4A75).withValues(alpha: 0.4),
                  width: 1.0,
                ),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: List.generate(_filters.length, (index) {
                  final isSelected = _selectedFilterIndex == index;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _selectedFilterIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF1D3B63) : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Text(
                            _filters[index],
                            style: GoogleFonts.inter(
                              fontSize: 12.5,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.white : Colors.white60,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          const SizedBox(height: 18),

          // 3. Hero Featured Sliding Banner (Stranger Worlds & Featured Movies)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 195,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF172C48), Color(0xFF0F1E33)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: const Color(0xFF335580).withValues(alpha: 0.4),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    // PageView Banner Slider
                    PageView.builder(
                      controller: _bannerPageController,
                      itemCount: _heroBanners.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentBannerIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        final banner = _heroBanners[index];
                        final isAsset = banner['isAsset'] as bool? ?? false;
                        final posterPath = banner['poster'] as String;

                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _openMovieDetails(banner),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Full Card Hero Artwork
                              _buildPosterImage(
                                posterPath,
                                isAsset: isAsset,
                                fit: BoxFit.cover,
                              ),

                              // Dark Gradient Fade from left to keep typography ultra-clear
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      const Color(0xFF071424).withValues(alpha: 0.95),
                                      const Color(0xFF071424).withValues(alpha: 0.70),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.52, 0.90],
                                  ),
                                ),
                              ),

                              // Left Content Info
                              Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      banner['title'] as String,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      banner['subtitle'] as String,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.white70,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    Row(
                                      children: [
                                        // Play Button (Cyan)
                                        GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () => _openMovieDetails(banner),
                                          child: Container(
                                            height: 36,
                                            padding: const EdgeInsets.symmetric(horizontal: 16),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF00A3FF),
                                              borderRadius: BorderRadius.circular(18),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(0xFF00A3FF).withValues(alpha: 0.4),
                                                  blurRadius: 8,
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Play',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),

                                        // + My List Button (Glass)
                                        Container(
                                          height: 36,
                                          padding: const EdgeInsets.symmetric(horizontal: 14),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(18),
                                            border: Border.all(color: Colors.white24, width: 1.0),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.add, color: Colors.white, size: 16),
                                              const SizedBox(width: 4),
                                              Text(
                                                'My List',
                                                style: GoogleFonts.inter(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                ),
                                              ),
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
                      },
                    ),

                    // Pagination Dots on Bottom Right
                    Positioned(
                      bottom: 14,
                      right: 18,
                      child: Row(
                        children: List.generate(_heroBanners.length, (index) {
                          final isSelected = _currentBannerIndex == index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(left: 4),
                            width: isSelected ? 16 : 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF00A3FF) : Colors.white38,
                              borderRadius: BorderRadius.circular(2.5),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),

          // 4. Section: Continue Watching
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Continue Watching',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 145,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _continueWatching.length,
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final movie = _continueWatching[index];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openMovieDetails(movie),
                  child: SizedBox(
                    width: 130,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 95,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                _buildPosterImage(movie['poster'] as String),
                                // Dark overlay
                                Container(color: Colors.black.withValues(alpha: 0.25)),
                                // Play Icon
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                                  ),
                                ),
                                // Red Progress Bar at Bottom
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: LinearProgressIndicator(
                                    value: movie['progress'] as double,
                                    minHeight: 3.5,
                                    backgroundColor: Colors.white24,
                                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE63946)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          movie['title'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 18),

          // 5. Section: Trending Now
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Trending Now',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _trendingMovies.length,
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final movie = _trendingMovies[index];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openMovieDetails(movie),
                  child: SizedBox(
                    width: 120,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 140,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: _buildPosterImage(movie['poster'] as String),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          movie['title'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: 110 + MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
