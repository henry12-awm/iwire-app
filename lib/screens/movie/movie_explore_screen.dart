import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MovieExploreScreen extends StatelessWidget {
  const MovieExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> featuredGenres = [
      {
        'title': 'Sci-Fi Universe',
        'subtitle': '45 Movies',
        'color1': const Color(0xFF0077B6),
        'color2': const Color(0xFF023E8A),
        'icon': Icons.rocket_launch_rounded,
      },
      {
        'title': 'Action & Thrillers',
        'subtitle': '82 Movies',
        'color1': const Color(0xFFD90429),
        'color2': const Color(0xFF7A0012),
        'icon': Icons.bolt_rounded,
      },
      {
        'title': 'Blockbuster 4K',
        'subtitle': '30 Movies',
        'color1': const Color(0xFF6B4EE6),
        'color2': const Color(0xFF381A8F),
        'icon': Icons.high_quality_rounded,
      },
      {
        'title': 'Oscar Winners',
        'subtitle': '24 Movies',
        'color1': const Color(0xFFFFB703),
        'color2': const Color(0xFFFB8500),
        'icon': Icons.emoji_events_rounded,
      },
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Text(
              'Explore & Genres',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.4,
              ),
            ),
          ),

          // Live Premieres Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F3A6E), Color(0xFF071B38)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFF2C4A75), width: 1.2),
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xFF00A3FF), borderRadius: BorderRadius.circular(8)),
                          child: Text('LIVE PREMIERES', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'iWire Cinema 4K',
                          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Stream world premieres and exclusive film festivals',
                          style: GoogleFonts.inter(fontSize: 11.5, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.movie_filter_rounded, size: 54, color: Color(0xFF00A3FF)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Popular Categories',
              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: featuredGenres.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.4,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemBuilder: (context, index) {
                final item = featuredGenres[index];
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [item['color1'] as Color, item['color2'] as Color],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: (item['color1'] as Color).withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(item['icon'] as IconData, color: Colors.white, size: 26),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'] as String,
                            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                          Text(
                            item['subtitle'] as String,
                            style: GoogleFonts.inter(fontSize: 11, color: Colors.white70),
                          ),
                        ],
                      ),
                    ],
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
