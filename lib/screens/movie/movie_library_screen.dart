import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'movie_details_screen.dart';

class MovieLibraryScreen extends StatelessWidget {
  final VoidCallback onBackToHome;

  const MovieLibraryScreen({
    super.key,
    required this.onBackToHome,
  });

  void _openDetails(BuildContext context, Map<String, dynamic> movie) {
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
    final List<Map<String, dynamic>> pins = [
      {
        'title': 'The Eras Tour',
        'subtitle': 'Taylor Swift',
        'poster': 'https://image.tmdb.org/t/p/w500/kfAae8U4HkWz0q5W6rGv3Q9b9c9.jpg',
        'year': '2023',
        'genre': 'Pop • Musical • Concert Film',
        'plot': 'An electrifying cinematic celebration of the record-breaking global phenomenon tour.',
      },
      {
        'title': 'Interstellar',
        'subtitle': 'Christopher Nolan',
        'poster': 'https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
        'year': '2014',
        'genre': 'Sci-Fi • Space Thriller',
        'plot': 'A crew travels through a wormhole beyond Jupiter in an interstellar search for humanity new home.',
      },
      {
        'title': 'The Batman',
        'subtitle': 'Matt Reeves',
        'poster': 'https://image.tmdb.org/t/p/w500/74xTEgt7R36Fpooo50r9T25onhq.jpg',
        'year': '2022',
        'genre': 'Noir • Crime • Action',
        'plot': 'A detective in Gotham searches for a ruthless serial killer across shadows of corruption.',
      },
    ];

    final List<Map<String, dynamic>> playlists = [
      {
        'title': 'Alien: Romulus',
        'subtitle': 'Sci-Fi Horror',
        'poster': 'https://image.tmdb.org/t/p/w500/b33nnKl1GSvbao8l3Tue4R3052s.jpg',
        'year': '2024',
        'genre': 'Horror • Sci-Fi',
        'plot': 'Young space scavengers confront the terrifying life-form in the universe aboard a derelict research station.',
      },
      {
        'title': 'Oppenheimer',
        'subtitle': 'Biographical Drama',
        'poster': 'https://image.tmdb.org/t/p/w500/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg',
        'year': '2023',
        'genre': 'Drama • History',
        'plot': 'The story of American scientist J. Robert Oppenheimer and his role in the development of the atomic bomb.',
      },
      {
        'title': 'Dune: Part Two',
        'subtitle': 'Sci-Fi Epic',
        'poster': 'https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg',
        'year': '2024',
        'genre': 'Sci-Fi • Adventure',
        'plot': 'Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.',
      },
    ];

    Widget buildImage(String url) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: const Color(0xFF13243A),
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
          color: const Color(0xFF172C48),
          child: const Center(
            child: Icon(Icons.movie_rounded, color: Colors.white38, size: 28),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header (Back Arrow + Library Title + Action Icons)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onBackToHome,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Library',
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.swap_vert_rounded, color: Colors.white, size: 22),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.segment_rounded, color: Colors.white, size: 22),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  child: const Icon(Icons.search_rounded, color: Colors.white, size: 22),
                ),
              ],
            ),
          ),

          // Section 1: "Pins"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pins',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18),
                ),
              ],
            ),
          ),

          // Pins Horizontal List
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              itemCount: pins.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final movie = pins[index];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openDetails(context, movie),
                  child: SizedBox(
                    width: 135,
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
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: buildImage(movie['poster']),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          movie['title'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          movie['subtitle'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 11, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Section 2: "Playlists >"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Playlists',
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
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18),
                ),
              ],
            ),
          ),

          // Playlists Horizontal List (Madman, Oppenheimer, Dune)
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              itemCount: playlists.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final movie = playlists[index];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openDetails(context, movie),
                  child: SizedBox(
                    width: 135,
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
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: buildImage(movie['poster']),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          movie['title'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          movie['subtitle'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(fontSize: 11, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Section 3: "Recently Added >"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Recently Added',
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
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18),
                ),
              ],
            ),
          ),

          SizedBox(height: 110 + MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
