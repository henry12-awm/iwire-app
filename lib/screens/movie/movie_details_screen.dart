import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'movie_video_player_screen.dart';

class MovieDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> movie;

  const MovieDetailsScreen({
    super.key,
    required this.movie,
  });

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen>
    with SingleTickerProviderStateMixin {
  bool _isBookmarked = false;
  bool _isLiked = false;
  bool _isPlotExpanded = false;
  String _downloadState = 'idle'; // 'idle', 'downloading', 'downloaded'
  double _downloadPercent = 0.0;

  late TabController _tabController;
  String _selectedAudio = 'English [Original] (Dolby Atmos 5.1)';
  String _selectedSubtitle = 'English [CC]';

  // Fallback casts if none provided in map
  final List<Map<String, String>> _defaultCasts = [
    {
      'name': 'Leonardo DiCaprio',
      'role': 'Jack Dawson',
      'image':
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&auto=format&fit=crop&q=80',
    },
    {
      'name': 'Kate Winslet',
      'role': 'Rose DeWitt Bukater',
      'image':
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&auto=format&fit=crop&q=80',
    },
    {
      'name': 'Billy Zane',
      'role': 'Caledon Hockley',
      'image':
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
    },
    {
      'name': 'James Cameron',
      'role': 'Director',
      'image':
          'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200&auto=format&fit=crop&q=80',
    },
  ];

  // More Like This movie suggestions library
  final List<Map<String, dynamic>> _moreLikeThisMovies = [
    {
      'title': 'Titanic: 4K Remaster',
      'poster': 'assets/images/MovieImages/titanic.jpg',
      'videoUrl':
          'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'year': '1997',
      'duration': '3h 14m',
      'ageRating': 'PG-13',
      'matchScore': '99% Match',
      'quality': '4K Ultra HD',
      'genre': 'Romance • Drama',
      'genreList': ['Romance', 'Drama', 'Historical'],
      'plot':
          '84 years later, Rose tells the story to her granddaughter about her life set in April 1912 on the ship Titanic and her tragic love affair with Jack Dawson.',
    },
    {
      'title': 'The Dark Knight',
      'poster': 'assets/images/MovieImages/the_dark_knight.jpg',
      'videoUrl':
          'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'year': '2008',
      'duration': '2h 32m',
      'ageRating': 'PG-13',
      'matchScore': '98% Match',
      'quality': '4K Ultra HD',
      'genre': 'Action • Crime • Thriller',
      'genreList': ['Action', 'Crime', 'Thriller'],
      'plot':
          'When the Joker wreaks havoc and chaos on the people of Gotham, Batman must accept one of the greatest psychological and physical tests of his ability to fight injustice.',
    },
    {
      'title': 'Tears of Steel',
      'poster': 'assets/images/MovieImages/tears_of_steel.jpg',
      'videoUrl':
          'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4',
      'isAsset': true,
      'year': '2024',
      'duration': '1h 48m',
      'ageRating': 'PG-13',
      'matchScore': '96% Match',
      'quality': '4K Ultra HD',
      'genre': 'Sci-Fi • Cyberpunk',
      'genreList': ['Sci-Fi', 'Cyberpunk', 'Action'],
      'plot':
          'In a dystopian future Amsterdam, a courageous team of scientists and fighters attempts to rescue humanity from robotic destruction.',
    },
    {
      'title': 'Sintel: Dragon Saga',
      'poster': 'assets/images/MovieImages/sintel.jpg',
      'videoUrl':
          'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/Sintel.mp4',
      'isAsset': true,
      'year': '2024',
      'duration': '1h 15m',
      'ageRating': 'PG',
      'matchScore': '94% Match',
      'quality': '1080p Full HD',
      'genre': 'Animation • Fantasy',
      'genreList': ['Animation', 'Fantasy', 'Action'],
      'plot':
          'A lonely young warrior named Sintel embarks on a treacherous journey across freezing mountain peaks to rescue her beloved baby dragon.',
    },
    {
      'title': 'Big Buck Bunny',
      'poster': 'assets/images/MovieImages/big_buck_bunny.jpg',
      'videoUrl':
          'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/BigBuckBunny.mp4',
      'isAsset': true,
      'year': '2024',
      'duration': '1h 05m',
      'ageRating': 'All Ages',
      'matchScore': '92% Match',
      'quality': '1080p Full HD',
      'genre': 'Animation • Comedy',
      'genreList': ['Animation', 'Comedy', 'Adventure'],
      'plot':
          'A gentle giant rabbit devises hilarious traps to teach forest bullies a lesson.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _playMovie(String title, String? videoUrl) {
    if (videoUrl != null && videoUrl.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => MovieVideoPlayerScreen(
            title: title,
            videoUrl: videoUrl,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Streaming link coming soon for $title'),
          backgroundColor: const Color(0xFF0F3A6E),
        ),
      );
    }
  }

  void _startDownload() {
    if (_downloadState == 'downloaded') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Movie is already downloaded to offline library.'),
          backgroundColor: Color(0xFF10893E),
        ),
      );
      return;
    }

    if (_downloadState == 'downloading') return;

    setState(() {
      _downloadState = 'downloading';
      _downloadPercent = 0.15;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Starting high-speed 4K UHD download...'),
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _downloadPercent = 0.58);
    });

    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          _downloadPercent = 1.0;
          _downloadState = 'downloaded';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 20),
                SizedBox(width: 8),
                Text('Download Complete! Available offline in 4K UHD.'),
              ],
            ),
            backgroundColor: Color(0xFF0F2C4E),
          ),
        );
      }
    });
  }

  void _showShareModal(String title) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0E1A2C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Share "$title"',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF1B3252),
                    child: Icon(Icons.link_rounded, color: Color(0xFF00A3FF)),
                  ),
                  title: Text(
                    'Copy Stream Link',
                    style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'https://iwire.tv/watch/${title.replaceAll(' ', '-').toLowerCase()}',
                    style: GoogleFonts.inter(color: Colors.white54, fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Stream link copied to clipboard!')),
                    );
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF1B3252),
                    child: Icon(Icons.send_rounded, color: Colors.greenAccent),
                  ),
                  title: Text(
                    'Share to WhatsApp / Telegram',
                    style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Opening messenger share...')),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPosterImage(String posterUrl, {bool isAsset = false, BoxFit fit = BoxFit.cover}) {
    if (isAsset || posterUrl.startsWith('assets/')) {
      return Image.asset(
        posterUrl,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFF0B1728),
          child: const Center(
            child: Icon(Icons.movie_rounded, color: Color(0xFF00A3FF), size: 48),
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
          color: const Color(0xFF0B1728),
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00A3FF)),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFF0B1728),
        child: const Center(
          child: Icon(Icons.broken_image_rounded, color: Colors.white38, size: 40),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.movie['title'] ?? 'Titanic: 4K Remaster';
    final poster = (widget.movie['poster'] ??
            widget.movie['image'] ??
            'assets/images/MovieImages/titanic.jpg')
        .toString();
    final isAsset = widget.movie['isAsset'] == true || poster.startsWith('assets/');
    final year = widget.movie['year'] ?? '1997';
    final duration = widget.movie['duration'] ?? '3h 14m';
    final ageRating = widget.movie['ageRating'] ?? 'PG-13';
    final matchScore = widget.movie['matchScore'] ?? '99% Match';
    final quality = widget.movie['quality'] ?? '4K Ultra HD • HDR10 • Dolby Atmos';
    final director = widget.movie['director'] ?? 'James Cameron';
    final plot = widget.movie['plot'] ??
        '84 years later, Rose tells the story to her granddaughter about her life set in April 1912 on the ship Titanic and her romance with artist Jack Dawson.';
    final videoUrl = widget.movie['videoUrl'] as String?;
    final genreList = (widget.movie['genreList'] as List<dynamic>?)?.cast<String>() ??
        ['Romance', 'Drama', 'Historical', 'Blockbuster'];

    final castList = (widget.movie['casts'] as List<dynamic>?)
            ?.map((c) => Map<String, String>.from(c as Map))
            .toList() ??
        _defaultCasts;

    return Scaffold(
      backgroundColor: const Color(0xFF071426),
      body: Stack(
        children: [
          // Main Scrollable Content
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Cinematic Hero Poster Backdrop with Dark Fade & Play Icon
                Stack(
                  children: [
                    SizedBox(
                      height: 420,
                      width: double.infinity,
                      child: _buildPosterImage(
                        poster,
                        isAsset: isAsset,
                        fit: BoxFit.cover,
                      ),
                    ),

                    // Multi-stop Gradient Fade
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.45),
                              Colors.transparent,
                              const Color(0xFF071426).withValues(alpha: 0.60),
                              const Color(0xFF071426).withValues(alpha: 0.95),
                              const Color(0xFF071426),
                            ],
                            stops: const [0.0, 0.35, 0.65, 0.88, 1.0],
                          ),
                        ),
                      ),
                    ),

                    // Large Center Quick Play Button Overlay
                    Positioned.fill(
                      child: Center(
                        child: GestureDetector(
                          onTap: () => _playMovie(title, videoUrl),
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF00A3FF).withValues(alpha: 0.90),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00A3FF).withValues(alpha: 0.55),
                                  blurRadius: 22,
                                  spreadRadius: 3,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Title & Badges positioned at bottom of hero
                    Positioned(
                      bottom: 12,
                      left: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top 10 / Trending Badge
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE50914),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'TOP 10',
                                  style: GoogleFonts.inter(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '#1 in Movies Today',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withValues(alpha: 0.8),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),

                          // Large Title
                          Text(
                            title,
                            style: GoogleFonts.inter(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.5,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // 2. Netflix Meta Badges Strip (Match, Year, Age, Duration, 4K UHD, HDR)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      // Match %
                      Text(
                        matchScore,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF46D369), // Netflix Match Green
                        ),
                      ),
                      Text('•', style: GoogleFonts.inter(color: Colors.white38)),
                      // Release Year
                      Text(
                        year,
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                      Text('•', style: GoogleFonts.inter(color: Colors.white38)),
                      // Age Rating Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.white24, width: 0.8),
                        ),
                        child: Text(
                          ageRating,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Text('•', style: GoogleFonts.inter(color: Colors.white38)),
                      // Duration
                      Text(
                        duration,
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                      // 4K Ultra HD Pill Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00A3FF).withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFF00A3FF).withValues(alpha: 0.6)),
                        ),
                        child: Text(
                          '4K UHD',
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF64B5F6),
                          ),
                        ),
                      ),
                      // HDR / Atmos Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.white24, width: 0.8),
                        ),
                        child: Text(
                          'HDR10',
                          style: GoogleFonts.inter(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 3. Dual Main Buttons: Play (Big White) & Download (Dark Glass)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // White Play Button (Netflix Style)
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () => _playMovie(title, videoUrl),
                          icon: const Icon(Icons.play_arrow_rounded, color: Colors.black, size: 28),
                          label: Text(
                            'Play',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Dark Download Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E2D42),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: _downloadState == 'downloaded'
                                    ? Colors.greenAccent.withValues(alpha: 0.6)
                                    : Colors.white12,
                              ),
                            ),
                          ),
                          onPressed: _startDownload,
                          icon: _downloadState == 'downloading'
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00A3FF)),
                                  ),
                                )
                              : Icon(
                                  _downloadState == 'downloaded'
                                      ? Icons.check_circle_rounded
                                      : Icons.download_rounded,
                                  color: _downloadState == 'downloaded'
                                      ? Colors.greenAccent
                                      : Colors.white,
                                  size: 22,
                                ),
                          label: Text(
                            _downloadState == 'downloading'
                                ? 'Downloading (${(_downloadPercent * 100).toInt()}%)...'
                                : _downloadState == 'downloaded'
                                    ? 'Downloaded (4K UHD)'
                                    : 'Download',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _downloadState == 'downloaded'
                                  ? Colors.greenAccent
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 4. Synopsis / Plot with Expandable "More"
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plot,
                        maxLines: _isPlotExpanded ? 15 : 3,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          height: 1.5,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      if (plot.length > 120) ...[
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () => setState(() => _isPlotExpanded = !_isPlotExpanded),
                          child: Text(
                            _isPlotExpanded ? 'Show less' : '...more',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF00A3FF),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Genre Pills
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: genreList.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF13243A),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF233E63), width: 0.8),
                        ),
                        child: Text(
                          genreList[index],
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white70,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // 5. Netflix 4-Action Strip: [My List, Rate, Share, Trailer]
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // My List
                      GestureDetector(
                        onTap: () {
                          setState(() => _isBookmarked = !_isBookmarked);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(_isBookmarked
                                  ? 'Added "$title" to My List'
                                  : 'Removed from My List'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Icon(
                              _isBookmarked ? Icons.check_rounded : Icons.add_rounded,
                              color: _isBookmarked ? const Color(0xFF00A3FF) : Colors.white,
                              size: 26,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'My List',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: _isBookmarked ? const Color(0xFF00A3FF) : Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Rate
                      GestureDetector(
                        onTap: () {
                          setState(() => _isLiked = !_isLiked);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  _isLiked ? 'Rated "$title" (Liked)' : 'Rating removed'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Icon(
                              _isLiked ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
                              color: _isLiked ? const Color(0xFF00A3FF) : Colors.white,
                              size: 24,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Rate',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: _isLiked ? const Color(0xFF00A3FF) : Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Share
                      GestureDetector(
                        onTap: () => _showShareModal(title),
                        child: Column(
                          children: [
                            const Icon(Icons.share_outlined, color: Colors.white, size: 24),
                            const SizedBox(height: 5),
                            Text(
                              'Share',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Trailer
                      GestureDetector(
                        onTap: () => _playMovie('$title (Trailer)', videoUrl),
                        child: Column(
                          children: [
                            const Icon(Icons.movie_filter_outlined, color: Colors.white, size: 24),
                            const SizedBox(height: 5),
                            Text(
                              'Trailer',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // 6. Modern Tab Strip: [ OVERVIEW & CAST | MORE LIKE THIS | AUDIO & SUBS ]
                Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0xFF1E2D42), width: 1),
                      bottom: BorderSide(color: Color(0xFF1E2D42), width: 1),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: const Color(0xFF00A3FF),
                    indicatorWeight: 3,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white54,
                    labelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
                    unselectedLabelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
                    tabs: const [
                      Tab(text: 'Cast & Crew'),
                      Tab(text: 'More Like This'),
                      Tab(text: 'Audio & Subs'),
                    ],
                  ),
                ),

                // Tab Content View
                AnimatedBuilder(
                  animation: _tabController,
                  builder: (context, child) {
                    final tabIndex = _tabController.index;
                    if (tabIndex == 0) {
                      return _buildCastAndCrewTab(castList, director, quality);
                    } else if (tabIndex == 1) {
                      return _buildMoreLikeThisTab();
                    } else {
                      return _buildAudioAndSubsTab();
                    }
                  },
                ),

                const SizedBox(height: 48),
              ],
            ),
          ),

          // Floating Top Navigation Bar (Back Button & Favorite)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(context),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.50),
                            border: Border.all(color: Colors.white24, width: 1.0),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() => _isBookmarked = !_isBookmarked);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              _isBookmarked ? 'Saved to My List' : 'Removed from My List'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.50),
                            border: Border.all(color: Colors.white24, width: 1.0),
                          ),
                          child: Icon(
                            _isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: _isBookmarked ? const Color(0xFF00A3FF) : Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TAB 1: Cast & Crew
  Widget _buildCastAndCrewTab(
      List<Map<String, String>> castList, String director, String quality) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Director: ',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white54,
                ),
              ),
              Text(
                director,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'Master Quality: ',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white54,
                ),
              ),
              Expanded(
                child: Text(
                  quality,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF00A3FF),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Starring Cast',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: castList.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final cast = castList[index];
                final name = cast['name'] ?? 'Actor';
                final role = cast['role'] ?? 'Role';
                final image = cast['image'] ?? '';

                return Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF00A3FF).withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: Image.network(
                          image,
                          width: 54,
                          height: 54,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 54,
                            height: 54,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFF172C48), Color(0xFF00A3FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                name.isNotEmpty ? name[0] : '?',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: 76,
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 76,
                      child: Text(
                        role,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // TAB 2: More Like This (Netflix 3-Column Poster Grid)
  Widget _buildMoreLikeThisTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 14,
          childAspectRatio: 0.65,
        ),
        itemCount: _moreLikeThisMovies.length,
        itemBuilder: (context, index) {
          final item = _moreLikeThisMovies[index];
          final poster = item['poster'] as String;
          final isAsset = item['isAsset'] == true;
          final score = item['matchScore'] ?? '95% Match';

          return GestureDetector(
            onTap: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => MovieDetailsScreen(movie: item),
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildPosterImage(poster, isAsset: isAsset),
                          // Match Tag at top
                          Positioned(
                            top: 4,
                            left: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                score,
                                style: GoogleFonts.inter(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF46D369),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  item['title'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // TAB 3: Audio & Subtitles selector
  Widget _buildAudioAndSubsTab() {
    final audios = [
      'English [Original] (Dolby Atmos 5.1)',
      'Hindi (Dolby Digital Plus 5.1)',
      'Spanish (Stereo)',
      'French (Stereo)',
    ];

    final subtitles = [
      'Off',
      'English [CC]',
      'Spanish',
      'Arabic',
      'Hindi',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Audio Streams',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF00A3FF),
            ),
          ),
          const SizedBox(height: 8),
          ...audios.map((audio) {
            final isSelected = _selectedAudio == audio;
            return InkWell(
              onTap: () => setState(() => _selectedAudio = audio),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      audio,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: isSelected ? Colors.white : Colors.white70,
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_rounded, color: Color(0xFF00A3FF), size: 18),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 18),
          Text(
            'Subtitles',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF00A3FF),
            ),
          ),
          const SizedBox(height: 8),
          ...subtitles.map((sub) {
            final isSelected = _selectedSubtitle == sub;
            return InkWell(
              onTap: () => setState(() => _selectedSubtitle = sub),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      sub,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: isSelected ? Colors.white : Colors.white70,
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_rounded, color: Color(0xFF00A3FF), size: 18),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
