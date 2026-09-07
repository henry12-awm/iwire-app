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
      'title': 'Titanic',
      'poster': 'https://image.tmdb.org/t/p/w500/9xjZS2rlVxm8SFx8kPC3aIGCOYQ.jpg',
      'desc': 'A seventeen-year-old aristocrat falls in love with a kind but poor artist aboard the luxurious, ill-fated R.M.S. Titanic.',
      'rating': '9.5 / 10',
      'year': '1997',
      'genre': 'Romance • Drama • History',
      'plot': 'A seventeen-year-old aristocrat falls in love with a kind but poor artist aboard the luxurious, ill-fated R.M.S. Titanic.',
    },
    {
      'title': 'The Dark Knight',
      'poster': 'https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg',
      'desc': 'Batman raises the stakes in his war on crime with the help of Lt. Jim Gordon and District Attorney Harvey Dent.',
      'rating': '9.0 / 10',
      'year': '2008',
      'genre': 'Action • Crime • Drama',
      'plot': 'When the menace known as the Joker wreaks havoc and chaos on the people of Gotham, Batman must accept one of the greatest psychological tests.',
    },
    {
      'title': 'Inception',
      'poster': 'https://image.tmdb.org/t/p/w500/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg',
      'desc': 'A thief who steals corporate secrets through dream-sharing technology is given the inverse task of planting an idea.',
      'rating': '8.8 / 10',
      'year': '2010',
      'genre': 'Action • Sci-Fi • Adventure',
      'plot': 'Dom Cobb is a skilled thief who commits corporate espionage by infiltrating the subconscious of his targets.',
    },
    {
      'title': 'Get Out',
      'poster': 'https://image.tmdb.org/t/p/w500/tFXcEccSQMf3lfhfXKSU9iRBpa3.jpg',
      'desc': 'A young African-American visits his white girlfriend’s parents for the weekend, where his simmering uneasiness turns into terror.',
      'rating': '8.5 / 10',
      'year': '2017',
      'genre': 'Mystery • Thriller • Horror',
      'plot': 'A young African-American visits his white girlfriend’s parents for the weekend, where his simmering uneasiness turns into nightmare reality.',
    },
    {
      'title': 'The Batman',
      'poster': 'https://image.tmdb.org/t/p/w500/74xTEgt7R36Fpooo50r9T25onhq.jpg',
      'desc': 'When a sadistic serial killer begins murdering key political figures in Gotham, Batman is forced to investigate.',
      'rating': '8.2 / 10',
      'year': '2022',
      'genre': 'Action • Crime • Mystery',
      'plot': 'When a sadistic serial killer begins murdering key political figures in Gotham, Batman is forced to investigate the city hidden corruption.',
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
      setState(() {
        _searchResults = _allMovies.where((m) {
          final title = (m['title'] as String).toLowerCase();
          final genre = (m['genre'] as String).toLowerCase();
          return title.contains(query.toLowerCase()) || genre.contains(query.toLowerCase());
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
                              child: Image.network(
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
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 68,
                                  height: 76,
                                  color: const Color(0xFF1B2E48),
                                  child: const Icon(Icons.movie, color: Colors.white),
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
