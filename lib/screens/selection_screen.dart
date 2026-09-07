import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'movie/movie_screen.dart';
import 'music_screen.dart';

class SelectionScreen extends StatefulWidget {
  const SelectionScreen({super.key});

  @override
  State<SelectionScreen> createState() => _SelectionScreenState();
}

class _SelectionScreenState extends State<SelectionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOutSine,
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _navigateToMusic() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MusicScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, -1.0); // slides down from top
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: Curves.easeOutCubic),
          );
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  void _navigateToFilms() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MovieScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0); // slides up from bottom
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: Curves.easeOutCubic),
          );
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  Widget _buildCrystalArrowButton({required bool isDown}) {
    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, isDown ? _bounceAnimation.value : -_bounceAnimation.value),
          child: child,
        );
      },
      child: Icon(
        isDown
            ? Icons.keyboard_double_arrow_down_rounded
            : Icons.keyboard_double_arrow_up_rounded,
        color: Colors.white,
        size: 38,
        shadows: [
          Shadow(
            color: Colors.black.withValues(alpha: 0.9),
            blurRadius: 12,
          ),
          Shadow(
            color: const Color(0xFF00A3FF).withValues(alpha: 0.8),
            blurRadius: 16,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Column(
        children: [
          // TOP HALF: iWire Music (Slide Down For Music)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragUpdate: (details) {
                if (details.primaryDelta != null && details.primaryDelta! > 12) {
                  _navigateToMusic();
                }
              },
              onVerticalDragEnd: (details) {
                if (details.primaryVelocity != null &&
                    details.primaryVelocity! > 50) {
                  _navigateToMusic();
                }
              },
              onTap: _navigateToMusic,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Top Image (High visibility, vibrant & crystal clear)
                  Image.asset(
                    'assets/images/selectiontop.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFF0A192F),
                        child: const Center(
                          child: Icon(Icons.music_note_rounded,
                              size: 80, color: AppColors.primaryCyan),
                        ),
                      );
                    },
                  ),

                  // Soft minimal gradient overlay for maximum picture clarity
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.25),
                        ],
                        stops: const [0.0, 0.6, 1.0],
                      ),
                    ),
                  ),

                  // Content (Text + Crystal Double Arrow)
                  Positioned(
                    bottom: 26,
                    left: 20,
                    right: 20,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // "Slide Down For Music"
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.3,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.9),
                                  blurRadius: 12,
                                ),
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            children: const [
                              TextSpan(text: 'Slide Down For '),
                              TextSpan(
                                text: 'Music',
                                style: TextStyle(
                                  color: Color(0xFF00A3FF),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Crystal Glassmorphic Double Arrow
                        _buildCrystalArrowButton(isDown: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // MIDDLE WHITE DIVIDER LINE (Exact reference image)
          Container(
            width: double.infinity,
            height: 1.5,
            color: Colors.white.withValues(alpha: 0.9),
          ),

          // BOTTOM HALF: iWire Films (Slide Up For Films)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragUpdate: (details) {
                if (details.primaryDelta != null && details.primaryDelta! < -12) {
                  _navigateToFilms();
                }
              },
              onVerticalDragEnd: (details) {
                if (details.primaryVelocity != null &&
                    details.primaryVelocity! < -50) {
                  _navigateToFilms();
                }
              },
              onTap: _navigateToFilms,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Bottom Image (High visibility, vibrant & crystal clear)
                  Image.asset(
                    'assets/images/selectionbottom.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFF071224),
                        child: const Center(
                          child: Icon(Icons.movie_rounded,
                              size: 80, color: AppColors.primaryCyan),
                        ),
                      );
                    },
                  ),

                  // Soft minimal gradient overlay for maximum picture clarity
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.transparent,
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.4, 1.0],
                      ),
                    ),
                  ),

                  // Content (Crystal Double Arrow + Text)
                  Positioned(
                    top: 26,
                    left: 20,
                    right: 20,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Crystal Glassmorphic Double Arrow
                        _buildCrystalArrowButton(isDown: false),

                        const SizedBox(height: 14),

                        // "Slide Up For Films"
                        RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.3,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.9),
                                  blurRadius: 12,
                                ),
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            children: const [
                              TextSpan(text: 'Slide Up For '),
                              TextSpan(
                                text: 'Films',
                                style: TextStyle(
                                  color: Color(0xFF00A3FF),
                                  fontWeight: FontWeight.w800,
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
          ),
        ],
      ),
    );
  }
}
