import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/music_player_service.dart';
import '../../services/user_profile_service.dart';
import '../../widgets/equalizer_visualizer.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final ScrollController _lyricsScrollController = ScrollController();
  bool _isDraggingSlider = false;
  double _dragValue = 0.0;
  bool _showArtworkBox = false; // Hidden by default, toggles on click of the artwork button
  bool _showLyrics = true; // Shows live Apple Music style lyrics by default

  final Map<String, List<String>> _trackLyrics = {
    'Around the World': [
      "Baby, can't you see I'm calling?",
      "A guy like you should wear a warning",
      "It's dangerous, I'm falling",
      "There's no escape, I can't wait",
      "I need a hit, baby, give me more",
      "Around the world, around the world",
      "Feel the electric beat on the floor",
      "Around the world, around the world",
      "Under neon lights we want some more",
      "Around the world, around the world",
      "The synthesizers rise and soar",
      "Around the world, around the world",
    ],
    'Love (Just Like Heaven)': [
      "Show me, show me, show me how you do that trick",
      "The one that makes me scream she said",
      "The one that makes me laugh she said",
      "And threw her arms around my neck",
      "Show me how you do it",
      "And I promise you I promise that",
      "I'll run away with you",
      "Spinning on that dizzy edge",
      "I kissed her face and kissed her head",
      "And dreamed of all the different ways I had",
      "To make her glow just like heaven",
    ],
    'Starboy': [
      "I'm tryna put you in the worst mood, ah",
      "P1 cleaner than your church shoes, ah",
      "Milli point two just to hurt you, ah",
      "All red Lamb' just to tease you, ah",
      "None of these toys on lease too, ah",
      "Made your whole year in a week too, yah",
      "Main bitch out your league too, ah",
      "Side bitch out of your league too, yah",
      "Look what you've done",
      "I'm a motherfuckin' starboy",
      "Every day a star is born",
      "Look what you've done",
      "I'm a motherfuckin' starboy",
    ],
    'Lonely': [
      "Everybody knows my name now",
      "But somethin' 'bout it still feels strange",
      "Like lookin' in a mirror, tryna steady yourself",
      "And seein' somebody else",
      "And everything is not the same now",
      "It feels like I'm falling in slow motion",
      "What if you had it all but nobody to call?",
      "Maybe then you'd know me",
      "'Cause I've had everything, but no one's listening",
      "And that's just lonely",
      "I'm so lonely, lonely",
    ],
    'Cruel Summer': [
      "Baby, can't you see I'm calling?",
      "A guy like you should wear a warning",
      "It's dangerous, I'm falling",
      "There's no escape, I can't wait",
      "Fever dream high in the quiet of the night",
      "You know that I caught it",
      "Bad, bad boy, shiny toy with a price",
      "You know that I bought it",
      "Killing me slow, out the window",
      "Devils roll the dice, angels roll their eyes",
      "What doesn't kill me makes me want you more",
      "And it's new, the shape of your body",
      "It's blue, the feeling I've got",
      "It's a cruel summer with you",
    ],
    'Blank Space': [
      "Nice to meet you, where you been?",
      "I could show you incredible things",
      "Magic, madness, heaven, sin",
      "Saw you there and I thought",
      "Oh, my God, look at that face",
      "You look like my next mistake",
      "Love's a game, wanna play?",
      "New money, suit and tie",
      "I can read you like a magazine",
      "'Cause we're young and we're reckless",
      "We'll take this way too far",
      "It'll leave you breathless, or with a nasty scar",
    ],
    'Anti-Hero': [
      "I have this thing where I get older but just never wiser",
      "Midnights become my afternoons",
      "When my depression works the graveyard shift",
      "All of the people I've ghosted stand there in the room",
      "I should not be left to my own devices",
      "They come with prices and vices",
      "I end up in crisis",
      "It's me, hi, I'm the problem, it's me",
      "At tea time, everybody agrees",
      "I'll stare directly at the sun but never in the mirror",
      "It must be exhausting always rooting for the anti-hero",
    ],
    'Shake It Off': [
      "I stay out too late, got nothin' in my brain",
      "That's what people say, mm-mm",
      "That's what people say, mm-mm",
      "I go on too many dates, but I can't make 'em stay",
      "At least that's what people say, mm-mm",
      "But I keep cruising, can't stop, won't stop moving",
      "It's like I got this music in my mind saying it's gonna be alright",
      "'Cause the players gonna play, play, play, play, play",
      "And the haters gonna hate, hate, hate, hate, hate",
      "Baby, I'm just gonna shake, shake, shake, shake, shake",
      "I shake it off, I shake it off",
    ],
    'We The Best': [
      "We The Best Music!",
      "Another one!",
      "DJ Khaled!",
      "All I do is win, win, win no matter what",
      "Got money on my mind, I can never get enough",
      "And every time I step up in the building",
      "Everybody hands go up!",
      "And they stay there, and they say yeah!",
      "Up down, up down, up down",
      "'Cause all I do is win!",
    ],
    'Levitating': [
      "If you wanna run away with me, I know a galaxy",
      "And I can take you for a ride",
      "I had a premonition that we fell into a rhythm",
      "Where the music don't stop for life",
      "Glitter in the sky, glitter in our eyes",
      "Shining just the way we are",
      "I feel it in our bones, like the stars align",
      "You want me, I want you, baby",
      "My sugarboo, I'm levitating",
      "The Milky Way, we're renegading",
      "Yeah, yeah, yeah, yeah, yeah",
    ],
    'As It Was': [
      "Hold on, as it was",
      "You know it's not the same as it was",
      "In this world, it's just us",
      "You know it's not the same as it was",
      "As it was, as it was",
      "Answer the phone",
      "Harry, you're no good alone",
      "Why are you sitting at home on the floor?",
      "What kind of pills are you on?",
      "Ringin' the bell",
      "And nobody's coming to help",
      "Your daddy lives by himself",
      "He just wants to know that you're well",
    ],
  };

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _lyricsScrollController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString();
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  List<String> _getLyricsForTrack(String title) {
    return _trackLyrics[title] ?? _trackLyrics['Around the World']!;
  }

  int _getActiveLyricIndex(int positionSec, int lineCount) {
    if (lineCount == 0) return 0;
    final index = (positionSec ~/ 4) % lineCount;
    return index;
  }

  void _scrollToActiveLyric(int activeIndex) {
    if (!_lyricsScrollController.hasClients) return;
    const itemHeight = 65.0;
    final targetOffset = (activeIndex * itemHeight) - 80.0;
    _lyricsScrollController.animateTo(
      targetOffset.clamp(0.0, _lyricsScrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _showQueueSheet(BuildContext context, MusicPlayerService playerService) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.65,
        decoration: const BoxDecoration(
          color: Color(0xFF0B1728),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: Color(0xFF2C4A75), width: 1.2)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white30,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Up Next Queue',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${playerService.tracks.length} tracks',
                  style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF00A3FF)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.separated(
                itemCount: playerService.tracks.length,
                separatorBuilder: (context, index) => const Divider(color: Colors.white10),
                itemBuilder: (context, index) {
                  final track = playerService.tracks[index];
                  final isCurrent = index == playerService.currentIndex;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        track.cover,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      track.title,
                      style: GoogleFonts.inter(
                        color: isCurrent ? const Color(0xFF00A3FF) : Colors.white,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      track.artist,
                      style: GoogleFonts.inter(color: Colors.white54, fontSize: 12),
                    ),
                    trailing: isCurrent
                        ? const EqualizerVisualizer(isPlaying: true, barCount: 4, height: 16)
                        : Text(
                            '${track.duration.inMinutes}:${(track.duration.inSeconds % 60).toString().padLeft(2, '0')}',
                            style: GoogleFonts.inter(color: Colors.white38, fontSize: 12),
                          ),
                    onTap: () {
                      playerService.playTrack(index);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerService = MusicPlayerService.instance;
    final profileService = UserProfileService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([playerService, profileService]),
      builder: (context, _) {
        final track = playerService.currentTrack;
        final isPlaying = playerService.isPlaying;
        final isFavorite = profileService.isFavorite(playerService.currentIndex);

        final totalSeconds = playerService.duration.inSeconds > 0 ? playerService.duration.inSeconds.toDouble() : 180.0;
        final currentSeconds = _isDraggingSlider
            ? (_dragValue * totalSeconds)
            : playerService.position.inSeconds.toDouble().clamp(0.0, totalSeconds);
        final sliderValue = (currentSeconds / totalSeconds).clamp(0.0, 1.0);

        final lyrics = _getLyricsForTrack(track.title);
        final activeLyricIndex = _getActiveLyricIndex(playerService.position.inSeconds, lyrics.length);

        if (_showLyrics && isPlaying && !_isDraggingSlider) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToActiveLyric(activeLyricIndex);
          });
        }

        return Scaffold(
          backgroundColor: const Color(0xFF132F4C),
          body: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Full Bleed Artwork Background
              Image.network(
                track.cover,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xFF1E3A5F),
                  child: const Center(
                    child: Icon(Icons.music_note_rounded, size: 80, color: Colors.white70),
                  ),
                ),
              ),

              // 2. High-Tech Glassmorphic & Ocean Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: _showLyrics ? 0.55 : 0.20),
                      const Color(0xFF0C243B).withValues(alpha: _showLyrics ? 0.80 : 0.45),
                      const Color(0xFF091C30).withValues(alpha: _showLyrics ? 0.92 : 0.75),
                      const Color(0xFF061424),
                    ],
                    stops: const [0.0, 0.40, 0.70, 1.0],
                  ),
                ),
              ),

              // 3. Foreground Interactive UI
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // Top Back Button Header
                      Row(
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
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.black.withValues(alpha: 0.35),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.25),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.20),
                                width: 1.0,
                              ),
                            ),
                            child: Text(
                              'NOW PLAYING',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.0,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _showQueueSheet(context, playerService),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.black.withValues(alpha: 0.35),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.25),
                                      width: 1.0,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.queue_music_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // CENTER CONTENT: Full Screen Lyrics when enabled, or clean background artwork view when unselected
                      Expanded(
                        child: Stack(
                          children: [
                            // Full Screen Lyrics View (Only when lyrics button is active)
                            if (_showLyrics)
                              _buildFullScreenLyricsView(lyrics, activeLyricIndex, playerService),

                            // Optional Floating Artwork Card (Popup on user toggle)
                            if (_showArtworkBox)
                              Center(
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final cardSize = (constraints.maxHeight * 0.6).clamp(160.0, 250.0);
                                    return GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        setState(() {
                                          _showArtworkBox = false;
                                        });
                                      },
                                      child: AnimatedBuilder(
                                        animation: _pulseController,
                                        builder: (context, child) {
                                          final scale = isPlaying ? 1.0 + (_pulseController.value * 0.03) : 1.0;
                                          return Transform.scale(
                                            scale: scale,
                                            child: Container(
                                              width: cardSize,
                                              height: cardSize,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(32),
                                                border: Border.all(
                                                  color: const Color(0xFF00A3FF).withValues(alpha: 0.6),
                                                  width: 2.0,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: const Color(0xFF00A3FF).withValues(alpha: 0.4),
                                                    blurRadius: 32,
                                                    spreadRadius: 4,
                                                    offset: const Offset(0, 10),
                                                  ),
                                                  BoxShadow(
                                                    color: Colors.black.withValues(alpha: 0.7),
                                                    blurRadius: 24,
                                                    offset: const Offset(0, 12),
                                                  ),
                                                ],
                                              ),
                                              child: Stack(
                                                children: [
                                                  ClipRRect(
                                                    borderRadius: BorderRadius.circular(30),
                                                    child: Image.network(
                                                      track.cover,
                                                      width: cardSize,
                                                      height: cardSize,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                  Positioned(
                                                    top: 12,
                                                    right: 12,
                                                    child: Container(
                                                      padding: const EdgeInsets.all(6),
                                                      decoration: BoxDecoration(
                                                        color: Colors.black.withValues(alpha: 0.65),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.close_rounded,
                                                        color: Colors.white,
                                                        size: 16,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),

                      // QUICK ACTION BUTTONS / CAPSULE ROW
                      _buildBottomActionRow(
                        playerService: playerService,
                        profileService: profileService,
                        isFavorite: isFavorite,
                        track: track,
                      ),

                      const SizedBox(height: 16),

                      // Interactive Seekbar Slider
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 4.0,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7.0),
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 14.0),
                          activeTrackColor: const Color(0xFF00A3FF),
                          inactiveTrackColor: Colors.white.withValues(alpha: 0.25),
                          thumbColor: Colors.white,
                          overlayColor: const Color(0xFF00A3FF).withValues(alpha: 0.25),
                        ),
                        child: Slider(
                          value: sliderValue,
                          onChanged: (val) {
                            setState(() {
                              _isDraggingSlider = true;
                              _dragValue = val;
                            });
                          },
                          onChangeEnd: (val) {
                            final targetSec = (val * totalSeconds).toInt();
                            playerService.seek(Duration(seconds: targetSec));
                            setState(() {
                              _isDraggingSlider = false;
                            });
                          },
                        ),
                      ),

                      // Timestamps
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(
                                _isDraggingSlider
                                    ? Duration(seconds: (sliderValue * totalSeconds).toInt())
                                    : playerService.position,
                              ),
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                            Text(
                              _formatDuration(playerService.duration),
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Playback Controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.fast_rewind_rounded, size: 40, color: Color(0xFFCBEBFF)),
                            onPressed: () => playerService.prevTrack(),
                          ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => playerService.togglePlayPause(),
                            child: Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF00A3FF), Color(0xFF0077B6)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00A3FF).withValues(alpha: 0.4),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: playerService.isLoading
                                    ? const SizedBox(
                                        width: 28,
                                        height: 28,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                        size: 42,
                                        color: Colors.white,
                                      ),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.fast_forward_rounded, size: 40, color: Color(0xFFCBEBFF)),
                            onPressed: () => playerService.nextTrack(),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // FULL SCREEN DYNAMIC LYRICS VIEW (Exact Apple Music style)
  // ==========================================
  Widget _buildFullScreenLyricsView(List<String> lyrics, int activeLyricIndex, MusicPlayerService playerService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Expanded(
          child: ShaderMask(
            shaderCallback: (Rect bounds) {
              return const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black,
                  Colors.black,
                  Colors.transparent,
                ],
                stops: [0.0, 0.08, 0.88, 1.0],
              ).createShader(bounds);
            },
            blendMode: BlendMode.dstIn,
            child: ListView.builder(
              controller: _lyricsScrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
              itemCount: lyrics.length,
              itemBuilder: (context, index) {
                final isCurrent = index == activeLyricIndex;
                final lyricText = lyrics[index];

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    final targetSec = index * 4;
                    playerService.seek(Duration(seconds: targetSec));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 300),
                      style: GoogleFonts.inter(
                        fontSize: isCurrent ? 28 : 22,
                        fontWeight: isCurrent ? FontWeight.w900 : FontWeight.w700,
                        color: isCurrent
                            ? Colors.white
                            : Colors.white.withValues(alpha: (index < activeLyricIndex) ? 0.35 : 0.45),
                        height: 1.3,
                        letterSpacing: -0.5,
                        shadows: isCurrent
                            ? [
                                Shadow(
                                  color: const Color(0xFF00A3FF).withValues(alpha: 0.6),
                                  blurRadius: 20,
                                ),
                              ]
                            : null,
                      ),
                      child: Text(lyricText),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // ==========================================
  // BOTTOM ACTION ROW (Responsive for all screen sizes)
  // ==========================================
  Widget _buildBottomActionRow({
    required MusicPlayerService playerService,
    required UserProfileService profileService,
    required bool isFavorite,
    required dynamic track,
  }) {
    return Row(
      children: [
        // 1. Lyrics Toggle Button (Chat Bubble)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _showLyrics = !_showLyrics;
            });
          },
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _showLyrics ? const Color(0xFF8AE0FF) : Colors.white.withValues(alpha: 0.12),
              border: Border.all(
                color: _showLyrics ? const Color(0xFF8AE0FF) : Colors.white.withValues(alpha: 0.20),
                width: 1.0,
              ),
              boxShadow: _showLyrics
                  ? [
                      BoxShadow(
                        color: const Color(0xFF8AE0FF).withValues(alpha: 0.4),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              Icons.chat_bubble_rounded,
              color: _showLyrics ? const Color(0xFF091C30) : Colors.white,
              size: 20,
            ),
          ),
        ),

        const SizedBox(width: 8),

        // 2. Middle Capsule: Clean Track Pill + Favorite Star + Album Artwork Box Toggle!
        Expanded(
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(
                color: _showArtworkBox ? const Color(0xFF00A3FF) : Colors.white.withValues(alpha: 0.20),
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                // Favorite Star
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    profileService.toggleFavorite(playerService.currentIndex);
                  },
                  child: Icon(
                    isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                    color: isFavorite ? const Color(0xFFFFD700) : Colors.white,
                    size: 22,
                  ),
                ),

                const SizedBox(width: 8),

                // Song Title Pill (Takes available space and clips smoothly if long)
                Expanded(
                  child: Text(
                    '${track.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Toggle Artwork Box Icon Button (Shows/Hides the center artwork card!)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    setState(() {
                      _showArtworkBox = !_showArtworkBox;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: _showArtworkBox ? const Color(0xFF00A3FF) : Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _showArtworkBox ? Icons.image_rounded : Icons.image_outlined,
                      color: _showArtworkBox ? Colors.white : const Color(0xFF8AE0FF),
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 8),

        // 3. Queue Button
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _showQueueSheet(context, playerService),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.20),
                width: 1.0,
              ),
            ),
            child: const Icon(
              Icons.format_list_bulleted_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
