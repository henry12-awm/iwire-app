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
      'title': 'Titanic: 4K Remaster',
      'subtitle': 'Nothing on earth could come between them • Winner of 11 Oscars',
      'poster': 'assets/images/MovieImages/titanic.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'year': '1997',
      'duration': '3h 14m',
      'ageRating': 'PG-13',
      'matchScore': '99% Match',
      'quality': '4K Ultra HD • HDR10 • Dolby Atmos',
      'director': 'James Cameron',
      'genre': 'Romance • Drama • Historical',
      'genreList': ['Romance', 'Drama', 'Historical', 'Blockbuster'],
      'plot': '84 years later, a 100-year-old woman named Rose DeWitt Bukater tells the story to her granddaughter about her life set in April 10th 1912, on a ship called Titanic when young Rose boards the departing ship with the upper-class passengers and her mother and fiancé. Meanwhile, a drifter and artist named Jack Dawson and his best friend Fabrizio win third-class tickets to the ship in a game. And she explains the whole story from departure until the tragic sinking of Titanic on its first and last voyage.',
      'casts': [
        {
          'name': 'Leonardo DiCaprio',
          'role': 'Jack Dawson',
          'image': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Kate Winslet',
          'role': 'Rose DeWitt Bukater',
          'image': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Billy Zane',
          'role': 'Caledon Hockley',
          'image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Kathy Bates',
          'role': 'Molly Brown',
          'image': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'James Cameron',
          'role': 'Director & Screenplay',
          'image': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200&auto=format&fit=crop&q=80',
        },
      ],
    },
    {
      'title': 'The Dark Knight',
      'subtitle': 'Why So Serious? • Christopher Nolan Masterpiece',
      'poster': 'assets/images/MovieImages/the_dark_knight.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'year': '2008',
      'duration': '2h 32m',
      'ageRating': 'PG-13',
      'matchScore': '98% Match',
      'quality': '4K Ultra HD • IMAX • Dolby Vision',
      'director': 'Christopher Nolan',
      'genre': 'Action • Crime • Thriller',
      'genreList': ['Action', 'Crime', 'Thriller', 'Drama'],
      'plot': 'When the menace known as the Joker wreaks havoc and chaos on the people of Gotham, Batman must accept one of the greatest psychological and physical tests of his ability to fight injustice.',
      'casts': [
        {
          'name': 'Christian Bale',
          'role': 'Bruce Wayne / Batman',
          'image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Heath Ledger',
          'role': 'The Joker',
          'image': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Michael Caine',
          'role': 'Alfred Pennyworth',
          'image': 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Gary Oldman',
          'role': 'Jim Gordon',
          'image': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Christopher Nolan',
          'role': 'Director',
          'image': 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200&auto=format&fit=crop&q=80',
        },
      ],
    },
    {
      'title': 'Tears of Steel',
      'subtitle': 'Amsterdam Stands • Cyberpunk Sci-Fi (Full Movie)',
      'poster': 'assets/images/MovieImages/tears_of_steel.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'year': '2024',
      'duration': '1h 48m',
      'ageRating': 'PG-13',
      'matchScore': '96% Match',
      'quality': '4K Ultra HD • HDR10',
      'director': 'Ian Hubert',
      'genre': 'Sci-Fi • Cyberpunk • Action',
      'genreList': ['Sci-Fi', 'Cyberpunk', 'Action', 'Thriller'],
      'plot': 'In a dystopian future Amsterdam, a courageous team of scientists and fighters attempts to rescue humanity from robotic destruction by altering a crucial memory.',
      'casts': [
        {
          'name': 'Derek de Lint',
          'role': 'Old Thom',
          'image': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Vanja Rukavina',
          'role': 'Thom',
          'image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Denise Rebergen',
          'role': 'Celia',
          'image': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Ian Hubert',
          'role': 'Director',
          'image': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200&auto=format&fit=crop&q=80',
        },
      ],
    },
    {
      'title': 'Sintel: Dragon Saga',
      'subtitle': 'The Quest for Scales • Epic Fantasy (Full Movie)',
      'poster': 'assets/images/MovieImages/sintel.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/Sintel.mp4',
      'isAsset': true,
      'year': '2024',
      'duration': '1h 15m',
      'ageRating': 'PG',
      'matchScore': '94% Match',
      'quality': '1080p Full HD',
      'director': 'Colin Levy',
      'genre': 'Animation • Fantasy • Action',
      'genreList': ['Animation', 'Fantasy', 'Action', 'Drama'],
      'plot': 'A lonely young warrior named Sintel embarks on a treacherous journey across freezing mountain peaks and barren deserts to rescue her beloved baby dragon companion.',
      'casts': [
        {
          'name': 'Halina Reijn',
          'role': 'Sintel (Voice)',
          'image': 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Thom Hoffman',
          'role': 'Shaman (Voice)',
          'image': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&auto=format&fit=crop&q=80',
        },
        {
          'name': 'Colin Levy',
          'role': 'Director',
          'image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
        },
      ],
    },
    {
      'title': 'Big Buck Bunny',
      'subtitle': 'The Forest Giant • Animated Comedy (Full Movie)',
      'poster': 'assets/images/MovieImages/big_buck_bunny.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/BigBuckBunny.mp4',
      'isAsset': true,
      'year': '2024',
      'duration': '1h 05m',
      'ageRating': 'All Ages',
      'matchScore': '92% Match',
      'quality': '1080p Full HD',
      'director': 'Sacha Goedegebure',
      'genre': 'Animation • Comedy • Adventure',
      'genreList': ['Animation', 'Comedy', 'Adventure', 'Family'],
      'plot': 'When a gentle giant rabbit has his peaceful sunny morning disrupted by three mischievous forest bullies, he devises brilliant and hilarious traps.',
      'casts': [
        {
          'name': 'Sacha Goedegebure',
          'role': 'Director',
          'image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
        },
      ],
    },
  ];

  final List<Map<String, dynamic>> _continueWatching = [
    {
      'title': 'Titanic: 4K Remaster',
      'poster': 'assets/images/MovieImages/titanic.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'progress': 0.72,
      'year': '1997',
      'duration': '3h 14m',
      'ageRating': 'PG-13',
      'matchScore': '99% Match',
      'quality': '4K Ultra HD • HDR10',
      'director': 'James Cameron',
      'genre': 'Romance • Drama',
      'genreList': ['Romance', 'Drama', 'Historical'],
      'plot': 'Rose tells the story of her experience on the ill-fated Titanic and her whirlwind romance with artist Jack Dawson.',
    },
    {
      'title': 'The Dark Knight',
      'poster': 'assets/images/MovieImages/the_dark_knight.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'progress': 0.40,
      'year': '2008',
      'duration': '2h 32m',
      'ageRating': 'PG-13',
      'matchScore': '98% Match',
      'quality': '4K Ultra HD • IMAX',
      'director': 'Christopher Nolan',
      'genre': 'Action • Crime • Thriller',
      'genreList': ['Action', 'Crime', 'Thriller'],
      'plot': 'Batman faces off against the Joker, a criminal mastermind who seeks to plunge Gotham into chaos.',
    },
    {
      'title': 'Tears of Steel',
      'poster': 'assets/images/MovieImages/tears_of_steel.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'progress': 0.55,
      'year': '2024',
      'duration': '1h 48m',
      'ageRating': 'PG-13',
      'matchScore': '96% Match',
      'quality': '4K Ultra HD',
      'genre': 'Sci-Fi • Cyberpunk',
      'genreList': ['Sci-Fi', 'Cyberpunk', 'Action'],
      'plot': 'In a dystopian future Amsterdam, a team of scientists and fighters attempts to prevent a cybernetic apocalypse.',
    },
    {
      'title': 'Sintel: Dragon Saga',
      'poster': 'assets/images/MovieImages/sintel.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/Sintel.mp4',
      'isAsset': true,
      'progress': 0.60,
      'year': '2024',
      'duration': '1h 15m',
      'ageRating': 'PG',
      'matchScore': '94% Match',
      'quality': '1080p Full HD',
      'genre': 'Animation • Fantasy',
      'genreList': ['Animation', 'Fantasy', 'Action'],
      'plot': 'A lonely young warrior embarks on a dangerous journey to rescue her dragon companion.',
    },
    {
      'title': 'Big Buck Bunny',
      'poster': 'assets/images/MovieImages/big_buck_bunny.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/BigBuckBunny.mp4',
      'isAsset': true,
      'progress': 0.30,
      'year': '2024',
      'duration': '1h 05m',
      'ageRating': 'All Ages',
      'matchScore': '92% Match',
      'quality': '1080p Full HD',
      'genre': 'Animation • Comedy',
      'genreList': ['Animation', 'Comedy', 'Adventure'],
      'plot': 'A gentle giant rabbit devises hilarious traps to teach forest bullies a lesson.',
    },
  ];

  final List<Map<String, dynamic>> _trendingMovies = [
    {
      'title': 'Titanic: 4K Remaster',
      'poster': 'assets/images/MovieImages/titanic.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'year': '1997',
      'duration': '3h 14m',
      'ageRating': 'PG-13',
      'matchScore': '99% Match',
      'quality': '4K Ultra HD',
      'director': 'James Cameron',
      'genre': 'Romance • Drama • Historical',
      'genreList': ['Romance', 'Drama', 'Historical', 'Blockbuster'],
      'plot': 'The epic romance and disaster drama set on the ill-fated maiden voyage of the Titanic.',
    },
    {
      'title': 'The Dark Knight',
      'poster': 'assets/images/MovieImages/the_dark_knight.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'year': '2008',
      'duration': '2h 32m',
      'ageRating': 'PG-13',
      'matchScore': '98% Match',
      'quality': '4K Ultra HD',
      'director': 'Christopher Nolan',
      'genre': 'Action • Crime • Thriller',
      'genreList': ['Action', 'Crime', 'Thriller', 'Drama'],
      'plot': 'Batman faces off against the Joker to save Gotham City from moral and physical ruin.',
    },
    {
      'title': 'Tears of Steel',
      'poster': 'assets/images/MovieImages/tears_of_steel.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'year': '2024',
      'duration': '1h 48m',
      'ageRating': 'PG-13',
      'matchScore': '96% Match',
      'quality': '4K Ultra HD',
      'genre': 'Sci-Fi • Cyberpunk • Action',
      'genreList': ['Sci-Fi', 'Cyberpunk', 'Action', 'Thriller'],
      'plot': 'In a dystopian future Amsterdam, a courageous team of scientists and fighters attempts to prevent a cybernetic apocalypse.',
    },
    {
      'title': 'Sintel: Dragon Saga',
      'poster': 'assets/images/MovieImages/sintel.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/Sintel.mp4',
      'isAsset': true,
      'year': '2024',
      'duration': '1h 15m',
      'ageRating': 'PG',
      'matchScore': '94% Match',
      'quality': '1080p Full HD',
      'genre': 'Animation • Fantasy • Action',
      'genreList': ['Animation', 'Fantasy', 'Action', 'Drama'],
      'plot': 'A lonely young warrior named Sintel embarks on an epic journey to rescue her dragon companion.',
    },
    {
      'title': 'Big Buck Bunny',
      'poster': 'assets/images/MovieImages/big_buck_bunny.jpg',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/BigBuckBunny.mp4',
      'isAsset': true,
      'year': '2024',
      'duration': '1h 05m',
      'ageRating': 'All Ages',
      'matchScore': '92% Match',
      'quality': '1080p Full HD',
      'genre': 'Animation • Comedy • Adventure',
      'genreList': ['Animation', 'Comedy', 'Adventure'],
      'plot': 'When a gentle giant rabbit has his morning ruined by bullies, he devises hilarious traps.',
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
        errorBuilder: (context, error, stackTrace) => Image.asset(
          'assets/images/stranger_worlds_hero.jpg',
          fit: fit,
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
      errorBuilder: (context, error, stackTrace) => Image.asset(
        'assets/images/stranger_worlds_hero.jpg',
        fit: fit,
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
                                _buildPosterImage(
                                  movie['poster'] as String,
                                  isAsset: movie['isAsset'] == true,
                                ),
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
                            child: _buildPosterImage(
                              movie['poster'] as String,
                              isAsset: movie['isAsset'] == true,
                            ),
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
