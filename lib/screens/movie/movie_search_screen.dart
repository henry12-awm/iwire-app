import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'movie_details_screen.dart';

class MovieSearchScreen extends StatefulWidget {
  const MovieSearchScreen({super.key});

  @override
  State<MovieSearchScreen> createState() => _MovieSearchScreenState();
}

class _MovieSearchScreenState extends State<MovieSearchScreen> {
  final TextEditingController _searchController = TextEditingController(text: 'T');

  final List<Map<String, dynamic>> _allMovies = [
    {
      'title': 'Titanic: 4K Remaster',
      'poster': 'assets/images/MovieImages/titanic.jpg',
      'isAsset': true,
      'desc': 'Winner of 11 Oscars. Nothing on earth could come between them on the maiden voyage.',
      'rating': '9.9 / 10',
      'year': '1997',
      'duration': '3h 14m',
      'ageRating': 'PG-13',
      'matchScore': '99% Match',
      'quality': '4K Ultra HD • HDR10',
      'director': 'James Cameron',
      'genre': 'Romance • Drama • Historical',
      'genreList': ['Romance', 'Drama', 'Historical', 'Blockbuster'],
      'plot': '84 years later, a 100-year-old woman named Rose tells the story to her granddaughter about her life set in April 1912 on the ship Titanic and her tragic love affair with Jack Dawson.',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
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
          'name': 'James Cameron',
          'role': 'Director',
          'image': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200&auto=format&fit=crop&q=80',
        },
      ],
    },
    {
      'title': 'The Dark Knight',
      'poster': 'assets/images/MovieImages/the_dark_knight.jpg',
      'isAsset': true,
      'desc': 'Batman battles the criminal mastermind Joker who seeks to plunge Gotham into chaos.',
      'rating': '9.8 / 10',
      'year': '2008',
      'duration': '2h 32m',
      'ageRating': 'PG-13',
      'matchScore': '98% Match',
      'quality': '4K Ultra HD • IMAX',
      'director': 'Christopher Nolan',
      'genre': 'Action • Crime • Thriller',
      'genreList': ['Action', 'Crime', 'Thriller', 'Drama'],
      'plot': 'When the menace known as the Joker wreaks havoc and chaos on the people of Gotham, Batman must accept one of the greatest psychological and physical tests of his ability to fight injustice.',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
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
          'name': 'Christopher Nolan',
          'role': 'Director',
          'image': 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=200&auto=format&fit=crop&q=80',
        },
      ],
    },
    {
      'title': 'Tears of Steel',
      'poster': 'assets/images/MovieImages/tears_of_steel.jpg',
      'isAsset': true,
      'desc': 'In a dystopian future Amsterdam, a team of scientists and fighters attempts to rescue humanity.',
      'rating': '9.3 / 10',
      'year': '2024',
      'duration': '1h 48m',
      'ageRating': 'PG-13',
      'matchScore': '96% Match',
      'quality': '4K Ultra HD',
      'director': 'Ian Hubert',
      'genre': 'Sci-Fi • Cyberpunk • Action',
      'genreList': ['Sci-Fi', 'Cyberpunk', 'Action', 'Thriller'],
      'plot': 'In a dystopian future Amsterdam, a courageous team of scientists and fighters attempts to rescue humanity from robotic destruction by altering a crucial memory.',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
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
      'poster': 'assets/images/MovieImages/sintel.jpg',
      'isAsset': true,
      'desc': 'A fearless journey across perilous snowy lands in search of a lost baby dragon companion.',
      'rating': '9.5 / 10',
      'year': '2024',
      'duration': '1h 15m',
      'ageRating': 'PG',
      'matchScore': '94% Match',
      'quality': '1080p Full HD',
      'director': 'Colin Levy',
      'genre': 'Animation • Fantasy • Action',
      'genreList': ['Animation', 'Fantasy', 'Action', 'Drama'],
      'plot': 'A lonely young warrior named Sintel embarks on a treacherous journey across freezing mountain peaks and barren deserts to rescue her beloved baby dragon companion.',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/Sintel.mp4',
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
      'poster': 'assets/images/MovieImages/big_buck_bunny.jpg',
      'isAsset': true,
      'desc': 'A gentle giant rabbit devises hilarious traps to teach forest bullies a lesson.',
      'rating': '9.1 / 10',
      'year': '2024',
      'duration': '1h 05m',
      'ageRating': 'All Ages',
      'matchScore': '92% Match',
      'quality': '1080p Full HD',
      'director': 'Sacha Goedegebure',
      'genre': 'Animation • Comedy • Adventure',
      'genreList': ['Animation', 'Comedy', 'Adventure', 'Family'],
      'plot': 'When a gentle giant rabbit has his peaceful sunny morning disrupted by three mischievous forest bullies, he devises brilliant and hilarious traps.',
      'videoUrl': 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/BigBuckBunny.mp4',
      'casts': [
        {
          'name': 'Sacha Goedegebure',
          'role': 'Director',
          'image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
        },
      ],
    },
  ];

  late List<Map<String, dynamic>> _searchResults;

  @override
  void initState() {
    super.initState();
    _searchResults = List.from(_allMovies);
    _filterResults(_searchController.text);
  }

  void _filterResults(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = List.from(_allMovies);
      });
    } else {
      final q = query.toLowerCase().trim();
      setState(() {
        _searchResults = _allMovies.where((m) {
          final title = (m['title'] as String? ?? '').toLowerCase();
          final genre = (m['genre'] as String? ?? '').toLowerCase();
          final director = (m['director'] as String? ?? '').toLowerCase();
          final casts = (m['casts'] as List<dynamic>?)
                  ?.map((c) => (c['name'] as String? ?? '').toLowerCase())
                  .join(' ') ??
              '';
          return title.contains(q) ||
              genre.contains(q) ||
              director.contains(q) ||
              casts.contains(q);
        }).toList();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetails(Map<String, dynamic> movie) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => MovieDetailsScreen(movie: movie),
        transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 300),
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
          const SizedBox(height: 12),

          // 1. Search Input Field + Sort/Filter Icon (Exact Figma Screen 3)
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
                            onChanged: _filterResults,
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                            decoration: InputDecoration(
                              hintText: 'Search movies, actors, genres...',
                              hintStyle: GoogleFonts.inter(color: Colors.white38),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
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

          const SizedBox(height: 18),

          // 2. Search Results List (Exact Figma Screen 3)
          _searchResults.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(Icons.search_off_rounded, color: Colors.white38, size: 48),
                        const SizedBox(height: 12),
                        Text(
                          'No movies found matching "${_searchController.text}"',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(color: Colors.white60, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _searchResults.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final movie = _searchResults[index];
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _openDetails(movie),
                      child: Container(
                        height: 96,
                        decoration: BoxDecoration(
                          color: const Color(0xFF112034).withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF2C4A75).withValues(alpha: 0.3),
                            width: 1.0,
                          ),
                        ),
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            // Movie Poster Thumbnail
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: (movie['isAsset'] == true || (movie['poster'] as String).startsWith('assets/'))
                                  ? Image.asset(
                                      movie['poster'] as String,
                                      width: 68,
                                      height: 76,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Image.asset(
                                        'assets/images/stranger_worlds_hero.jpg',
                                        width: 68,
                                        height: 76,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Image.network(
                                      movie['poster'] as String,
                                      width: 68,
                                      height: 76,
                                      fit: BoxFit.cover,
                                      loadingBuilder: (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return Container(
                                          width: 68,
                                          height: 76,
                                          color: const Color(0xFF1B2E48),
                                          child: const Center(
                                            child: SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF00A3FF)),
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder: (context, error, stackTrace) => Image.asset(
                                        'assets/images/stranger_worlds_hero.jpg',
                                        width: 68,
                                        height: 76,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 14),

                            // Movie Info (Title, Description, Rating)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    movie['title'] as String,
                                    style: GoogleFonts.inter(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    movie['desc'] as String,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: Colors.white.withValues(alpha: 0.6),
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  RichText(
                                    text: TextSpan(
                                      style: GoogleFonts.inter(fontSize: 11, color: Colors.white60),
                                      children: [
                                        const TextSpan(text: 'Rating '),
                                        TextSpan(
                                          text: movie['rating'] as String,
                                          style: const TextStyle(
                                            color: Color(0xFF00A3FF),
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

          SizedBox(height: 110 + MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
