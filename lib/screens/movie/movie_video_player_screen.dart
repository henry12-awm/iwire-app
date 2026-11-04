import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import '../../services/music_player_service.dart';

class MovieVideoPlayerScreen extends StatefulWidget {
  final String title;
  final String videoUrl;

  const MovieVideoPlayerScreen({
    super.key,
    required this.title,
    required this.videoUrl,
  });

  @override
  State<MovieVideoPlayerScreen> createState() => _MovieVideoPlayerScreenState();
}

class _MovieVideoPlayerScreenState extends State<MovieVideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _showControls = true;
  bool _isFullscreen = false;
  Timer? _controlsTimer;
  late String _activeUrl;
  bool _isUsingFallback = false;

  // Netflix-style features
  bool _isLocked = false;
  double _playbackSpeed = 1.0;
  String _aspectRatioMode = 'Fit'; // 'Fit', '16:9', 'Fill'
  String _selectedAudio = 'English [Original] (Dolby Atmos 5.1)';
  String _selectedSubtitle = 'Off';

  // Double tap feedback
  bool _showRewindIndicator = false;
  bool _showForwardIndicator = false;
  Timer? _rewindTimer;
  Timer? _forwardTimer;

  // High-speed CDN fallback streams
  static const String _fallbackStream1 = 'https://vjs.zencdn.net/v/oceans.mp4';
  static const String _fallbackStream2 = 'https://s3b-assets-bucket.s3.amazonaws.com/test-videos/TearsOfSteel.mp4';

  @override
  void initState() {
    super.initState();
    _activeUrl = widget.videoUrl;
    _pauseBackgroundMusicIfPlaying();
    _initializePlayer();
  }

  void _pauseBackgroundMusicIfPlaying() {
    try {
      if (MusicPlayerService.instance.isPlaying) {
        MusicPlayerService.instance.pause();
      }
    } catch (_) {}
  }

  Future<void> _initializePlayer({String? urlToTry}) async {
    if (urlToTry != null) {
      _activeUrl = urlToTry;
    }

    setState(() {
      _isInitialized = false;
      _hasError = false;
      _errorMessage = '';
    });

    try {
      if (_controller != null) {
        _controller!.removeListener(_videoListener);
        await _controller!.dispose();
        _controller = null;
      }

      if (_activeUrl.startsWith('assets/')) {
        _controller = VideoPlayerController.asset(_activeUrl);
      } else {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(_activeUrl),
        );
      }

      await _controller!.initialize().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Stream connection timed out.');
        },
      );

      _controller!.addListener(_videoListener);
      await _controller!.setPlaybackSpeed(_playbackSpeed);
      await _controller!.play();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _resetControlsTimer();
      }
    } catch (e) {
      if (!_isUsingFallback && _activeUrl != _fallbackStream1) {
        _isUsingFallback = true;
        _activeUrl = _fallbackStream1;
        await _initializePlayer(urlToTry: _fallbackStream1);
        return;
      }

      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Could not load stream from server. Please tap below to retry.';
        });
      }
    }
  }

  void _videoListener() {
    if (mounted) {
      setState(() {});
    }
  }

  void _togglePlayPause() {
    if (!_isInitialized || _controller == null) return;
    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
    });
    _resetControlsTimer();
  }

  void _seekRelative(int seconds) {
    if (!_isInitialized || _controller == null) return;
    final currentPos = _controller!.value.position;
    final newPos = currentPos + Duration(seconds: seconds);
    final totalDuration = _controller!.value.duration;

    if (newPos < Duration.zero) {
      _controller!.seekTo(Duration.zero);
    } else if (newPos > totalDuration) {
      _controller!.seekTo(totalDuration);
    } else {
      _controller!.seekTo(newPos);
    }
    _resetControlsTimer();
  }

  void _performDoubleTapSeek(int seconds) {
    if (_isLocked) return;
    _seekRelative(seconds);
    if (seconds < 0) {
      setState(() => _showRewindIndicator = true);
      _rewindTimer?.cancel();
      _rewindTimer = Timer(const Duration(milliseconds: 650), () {
        if (mounted) setState(() => _showRewindIndicator = false);
      });
    } else {
      setState(() => _showForwardIndicator = true);
      _forwardTimer?.cancel();
      _forwardTimer = Timer(const Duration(milliseconds: 650), () {
        if (mounted) setState(() => _showForwardIndicator = false);
      });
    }
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    if (_showControls) {
      _resetControlsTimer();
    } else {
      _controlsTimer?.cancel();
    }
  }

  void _resetControlsTimer() {
    _controlsTimer?.cancel();
    _controlsTimer = Timer(const Duration(milliseconds: 4000), () {
      if (mounted && _controller != null && _controller!.value.isPlaying) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });

    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
  }

  void _cycleAspectRatio() {
    setState(() {
      if (_aspectRatioMode == 'Fit') {
        _aspectRatioMode = '16:9';
      } else if (_aspectRatioMode == '16:9') {
        _aspectRatioMode = 'Fill';
      } else {
        _aspectRatioMode = 'Fit';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Aspect Ratio: $_aspectRatioMode'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showSpeedSelector() {
    final speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F1E33),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Playback Speed',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                ...speeds.map((s) {
                  final isSelected = _playbackSpeed == s;
                  return ListTile(
                    title: Text(
                      '${s}x ${s == 1.0 ? "(Normal)" : ""}',
                      style: GoogleFonts.inter(
                        color: isSelected ? const Color(0xFF00A3FF) : Colors.white,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_rounded, color: Color(0xFF00A3FF))
                        : null,
                    onTap: () {
                      setState(() {
                        _playbackSpeed = s;
                        _controller?.setPlaybackSpeed(s);
                      });
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAudioSubtitleSheet() {
    final audios = [
      'English [Original] (Dolby Atmos 5.1)',
      'Hindi (Dolby Digital Plus 5.1)',
      'Spanish (Stereo)',
    ];
    final subtitles = ['Off', 'English [CC]', 'Spanish', 'Arabic'];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F1E33),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Audio & Subtitles',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Audio',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF00A3FF),
                  ),
                ),
                ...audios.map((a) {
                  final isSelected = _selectedAudio == a;
                  return InkWell(
                    onTap: () {
                      setState(() => _selectedAudio = a);
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(a, style: GoogleFonts.inter(color: Colors.white, fontSize: 13)),
                          if (isSelected)
                            const Icon(Icons.check_rounded, color: Color(0xFF00A3FF), size: 18),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 14),
                Text(
                  'Subtitles',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF00A3FF),
                  ),
                ),
                ...subtitles.map((sub) {
                  final isSelected = _selectedSubtitle == sub;
                  return InkWell(
                    onTap: () {
                      setState(() => _selectedSubtitle = sub);
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(sub, style: GoogleFonts.inter(color: Colors.white, fontSize: 13)),
                          if (isSelected)
                            const Icon(Icons.check_rounded, color: Color(0xFF00A3FF), size: 18),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  @override
  void dispose() {
    _controlsTimer?.cancel();
    _rewindTimer?.cancel();
    _forwardTimer?.cancel();
    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: !_isFullscreen,
        bottom: !_isFullscreen,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Video Player Area with Aspect Ratio Control
            Center(
              child: _buildVideoContent(),
            ),

            // 2. Gesture Detector for Single Tap (Toggle controls) & Double Tap Seek
            Positioned.fill(
              child: Row(
                children: [
                  // Left Half: Double tap -10s
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: _toggleControls,
                      onDoubleTap: () => _performDoubleTapSeek(-10),
                      child: Container(),
                    ),
                  ),
                  // Right Half: Double tap +10s
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: _toggleControls,
                      onDoubleTap: () => _performDoubleTapSeek(10),
                      child: Container(),
                    ),
                  ),
                ],
              ),
            ),

            // 3. Double Tap Animated Seek Indicators
            if (_showRewindIndicator)
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.65),
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.fast_rewind_rounded, color: Colors.white, size: 36),
                          Text('-10s', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            if (_showForwardIndicator)
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.65),
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.fast_forward_rounded, color: Colors.white, size: 36),
                          Text('+10s', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // 4. Buffering / Loading Indicator
            if (_isInitialized && _controller != null && _controller!.value.isBuffering)
              const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00A3FF)),
                ),
              ),

            // 5. Ambient Vignette / Full Controls Overlay
            if (_showControls || !_isInitialized || _hasError)
              _buildControlsOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoContent() {
    if (_hasError) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, color: Colors.redAccent, size: 54),
            const SizedBox(height: 16),
            Text(
              'Playback Error',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A3FF),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  ),
                  onPressed: () => _initializePlayer(),
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                  label: Text(
                    'Retry Stream',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFF00A3FF), width: 1.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  ),
                  onPressed: () {
                    final nextBackup = (_activeUrl == _fallbackStream1) ? _fallbackStream2 : _fallbackStream1;
                    _initializePlayer(urlToTry: nextBackup);
                  },
                  icon: const Icon(Icons.swap_calls_rounded, color: Color(0xFF00A3FF), size: 18),
                  label: Text(
                    'Backup CDN Stream',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (!_isInitialized || _controller == null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00A3FF)),
          ),
          const SizedBox(height: 16),
          Text(
            'Connecting to 4K Stream...',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white70,
            ),
          ),
        ],
      );
    }

    if (_aspectRatioMode == 'Fill') {
      return SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _controller!.value.size.width,
            height: _controller!.value.size.height,
            child: VideoPlayer(_controller!),
          ),
        ),
      );
    }

    final ratio = _aspectRatioMode == '16:9'
        ? (16 / 9)
        : (_controller!.value.aspectRatio > 0 ? _controller!.value.aspectRatio : 16 / 9);

    return AspectRatio(
      aspectRatio: ratio,
      child: VideoPlayer(_controller!),
    );
  }

  Widget _buildControlsOverlay() {
    final position = (_isInitialized && _controller != null) ? _controller!.value.position : Duration.zero;
    final duration = (_isInitialized && _controller != null) ? _controller!.value.duration : Duration.zero;
    final isPlaying = (_isInitialized && _controller != null) && _controller!.value.isPlaying;

    // When locked, show only the Lock/Unlock floating toggle
    if (_isLocked) {
      return AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 250),
        child: Container(
          color: Colors.black.withValues(alpha: 0.35),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  iconSize: 48,
                  icon: const Icon(Icons.lock_rounded, color: Color(0xFF00A3FF)),
                  onPressed: () {
                    setState(() => _isLocked = false);
                    _resetControlsTimer();
                  },
                ),
                Text(
                  'Screen Locked (Tap to Unlock)',
                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AnimatedOpacity(
      opacity: _showControls ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 250),
      child: Container(
        color: Colors.black.withValues(alpha: 0.50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '4K UHD • Dolby Atmos',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF00A3FF),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Aspect Ratio Button
                  IconButton(
                    tooltip: 'Aspect Ratio',
                    icon: const Icon(Icons.aspect_ratio_rounded, color: Colors.white, size: 22),
                    onPressed: _cycleAspectRatio,
                  ),

                  // Audio & Subtitles
                  IconButton(
                    tooltip: 'Audio & Subtitles',
                    icon: const Icon(Icons.subtitles_rounded, color: Colors.white, size: 22),
                    onPressed: _showAudioSubtitleSheet,
                  ),

                  // Fullscreen Button
                  IconButton(
                    tooltip: 'Fullscreen',
                    icon: Icon(
                      _isFullscreen ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                    onPressed: _toggleFullscreen,
                  ),
                ],
              ),
            ),

            // Center Controls (Rewind 10, Play/Pause, Forward 10)
            if (_isInitialized)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    iconSize: 42,
                    icon: const Icon(Icons.replay_10_rounded, color: Colors.white),
                    onPressed: () => _seekRelative(-10),
                  ),
                  const SizedBox(width: 32),
                  GestureDetector(
                    onTap: _togglePlayPause,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF00A3FF).withValues(alpha: 0.85),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00A3FF).withValues(alpha: 0.4),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Icon(
                        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),
                  IconButton(
                    iconSize: 42,
                    icon: const Icon(Icons.forward_10_rounded, color: Colors.white),
                    onPressed: () => _seekRelative(10),
                  ),
                ],
              )
            else
              const SizedBox.shrink(),

            // Bottom Bar: Speed, Lock, Scrub bar, Time
            if (_isInitialized)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Slider
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3.5,
                        activeTrackColor: const Color(0xFF00A3FF),
                        inactiveTrackColor: Colors.white24,
                        thumbColor: const Color(0xFF00A3FF),
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                      ),
                      child: Slider(
                        value: position.inMilliseconds.toDouble().clamp(
                              0.0,
                              duration.inMilliseconds.toDouble() > 0
                                  ? duration.inMilliseconds.toDouble()
                                  : 0.0,
                            ),
                        min: 0.0,
                        max: duration.inMilliseconds.toDouble() > 0
                            ? duration.inMilliseconds.toDouble()
                            : 1.0,
                        onChanged: (val) {
                          _controller?.seekTo(Duration(milliseconds: val.toInt()));
                          _resetControlsTimer();
                        },
                      ),
                    ),

                    // Timestamp & Action Buttons (Speed & Screen Lock)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        children: [
                          Text(
                            _formatDuration(position),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Text(' / ', style: TextStyle(color: Colors.white38, fontSize: 12)),
                          Text(
                            _formatDuration(duration),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),

                          // Speed Selector Button
                          TextButton(
                            onPressed: _showSpeedSelector,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              '${_playbackSpeed}x',
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF00A3FF),
                              ),
                            ),
                          ),

                          const SizedBox(width: 14),

                          // Screen Lock Button
                          GestureDetector(
                            onTap: () {
                              setState(() => _isLocked = true);
                              _resetControlsTimer();
                            },
                            child: const Row(
                              children: [
                                Icon(Icons.lock_outline_rounded, color: Colors.white70, size: 18),
                                SizedBox(width: 4),
                                Text(
                                  'Lock',
                                  style: TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
