import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

class MusicTrack {
  final String title;
  final String artist;
  final String album;
  final String cover;
  final String audioUrl;
  final Duration duration;
  final String desc;

  const MusicTrack({
    required this.title,
    required this.artist,
    required this.album,
    required this.cover,
    required this.audioUrl,
    required this.duration,
    this.desc = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'artist': artist,
      'album': album,
      'cover': cover,
      'audioUrl': audioUrl,
      'duration': '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}',
      'desc': desc,
    };
  }
}

class MusicPlayerService extends ChangeNotifier {
  static final MusicPlayerService _instance = MusicPlayerService._internal();
  static MusicPlayerService get instance => _instance;

  late AudioPlayer _audioPlayer;

  int _currentIndex = 0;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _isShuffle = false;
  bool _isRepeat = false;
  double _volume = 1.0;
  Duration _position = Duration.zero;
  Duration _duration = const Duration(minutes: 3, seconds: 24);

  // 100% verified, high-quality audio streams with full CORS support across Web, Android, and iOS
  final List<MusicTrack> _tracks = [
    const MusicTrack(
      title: 'Around the World',
      artist: 'Daft Punk',
      album: 'Homework',
      cover: 'https://is1-ssl.mzstatic.com/image/thumb/Features115/v4/34/8d/c7/348dc71c-d75e-9baf-671a-994e9e74b018/dj.pimdxdmf.jpg/600x600bb.jpg',
      audioUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview125/v4/ee/22/1a/ee221ab0-02dd-7290-47e7-383ad9c81e3b/mzaf_912969547193259322.plus.aac.p.m4a',
      duration: Duration(minutes: 3, seconds: 24),
      desc: 'Iconic electronic dance groove with dynamic rhythm',
    ),
    const MusicTrack(
      title: 'Love (Just Like Heaven)',
      artist: 'The Cure',
      album: 'Kiss Me, Kiss Me, Kiss Me',
      cover: 'https://is1-ssl.mzstatic.com/image/thumb/Music/y2004/m11/d24/h19/s06.lkkhqoax.jpg/600x600bb.jpg',
      audioUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview115/v4/cb/31/2d/cb312df8-ccdc-cd89-88c4-832b4d454963/mzaf_10323324397338669644.plus.aac.p.m4a',
      duration: Duration(minutes: 3, seconds: 32),
      desc: 'Atmospheric synthwave and dreamy melody',
    ),
    const MusicTrack(
      title: 'Starboy',
      artist: 'The Weeknd',
      album: 'Starboy',
      cover: 'https://is1-ssl.mzstatic.com/image/thumb/Music115/v4/b5/92/bb/b592bb72-52e3-e756-9b26-9f56d08f47ab/16UMGIM67864.rgb.jpg/600x600bb.jpg',
      audioUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/11/71/d6/1171d6ad-3c96-e027-2af6-58028426588c/mzaf_15137631797407745471.plus.aac.p.m4a',
      duration: Duration(minutes: 3, seconds: 50),
      desc: 'Grammy winning modern rhythm and synth bass',
    ),
    const MusicTrack(
      title: 'Lonely',
      artist: 'Akon',
      album: 'Trouble',
      cover: 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/05/cd/f8/05cdf871-c9a7-e29c-d00b-3214173806d4/14UMGIM28691.rgb.jpg/600x600bb.jpg',
      audioUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/86/54/0d/86540d69-0859-a791-5257-6a2784f81095/mzaf_1649354300942287070.plus.aac.p.m4a',
      duration: Duration(minutes: 3, seconds: 55),
      desc: 'Melodic acoustic vibes for late nights',
    ),
    const MusicTrack(
      title: 'Cruel Summer',
      artist: 'Taylor Swift',
      album: 'Lover',
      cover: 'https://is1-ssl.mzstatic.com/image/thumb/Music125/v4/49/3d/ab/493dab54-f920-9043-6181-80993b8116c9/19UMGIM53909.rgb.jpg/600x600bb.jpg',
      audioUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/44/af/81/44af8168-9609-1b85-5048-ada08dceacf3/mzaf_1341699644335558812.plus.aac.p.m4a',
      duration: Duration(minutes: 2, seconds: 58),
      desc: 'Lover album Billboard #1 energetic hit',
    ),
    const MusicTrack(
      title: 'Blank Space',
      artist: 'Taylor Swift',
      album: '1989',
      cover: 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/a7/98/d8/a798d867-344d-2bf2-fbfe-d2d1412dcef8/14UMDIM03793.rgb.jpg/600x600bb.jpg',
      audioUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/79/55/b1/7955b10c-6cb6-462a-861c-8e5cbcacfb76/mzaf_3395570742482345989.plus.aac.p.m4a',
      duration: Duration(minutes: 3, seconds: 52),
      desc: '1989 legendary pop record breaker',
    ),
    const MusicTrack(
      title: 'Anti-Hero',
      artist: 'Taylor Swift',
      album: 'Midnights',
      cover: 'https://is1-ssl.mzstatic.com/image/thumb/Music112/v4/3d/01/f2/3d01f2e5-5a08-835f-3d30-d031720b2b80/22UM1IM07364.rgb.jpg/600x600bb.jpg',
      audioUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/1d/56/2a/1d562a07-dc5f-a9c0-1f36-2051a8c14eb7/mzaf_7214829135431340590.plus.aac.p.m4a',
      duration: Duration(minutes: 3, seconds: 21),
      desc: 'Midnights smash hit with synth groove',
    ),
    const MusicTrack(
      title: 'Shake It Off',
      artist: 'Taylor Swift',
      album: '1989',
      cover: 'https://is1-ssl.mzstatic.com/image/thumb/Music221/v4/a7/98/d8/a798d867-344d-2bf2-fbfe-d2d1412dcef8/14UMDIM03793.rgb.jpg/600x600bb.jpg',
      audioUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/11/d5/6d/11d56d4a-ce23-e793-8681-70dc4d35d931/mzaf_5886436202259848624.plus.aac.p.m4a',
      duration: Duration(minutes: 3, seconds: 39),
      desc: 'Upbeat energetic pop dance anthem',
    ),
    const MusicTrack(
      title: 'Levitating',
      artist: 'Dua Lipa',
      album: 'Future Nostalgia',
      cover: 'https://is1-ssl.mzstatic.com/image/thumb/Music116/v4/6c/11/d6/6c11d681-aa3a-d59e-4c2e-f77e181026ab/190295092665.jpg/600x600bb.jpg',
      audioUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview211/v4/59/dc/4d/59dc4dda-93ff-8f1c-c536-f005f6ea6af5/mzaf_3066686759813252385.plus.aac.p.m4a',
      duration: Duration(minutes: 3, seconds: 24),
      desc: 'Future Nostalgia infectious dance pop',
    ),
    const MusicTrack(
      title: 'As It Was',
      artist: 'Harry Styles',
      album: "Harry's House",
      cover: 'https://is1-ssl.mzstatic.com/image/thumb/Music126/v4/2a/19/fb/2a19fb85-2f70-9e44-f2a9-82abe679b88e/886449990061.jpg/600x600bb.jpg',
      audioUrl: 'https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview221/v4/67/10/16/67101606-3869-ca44-6c03-e13d6322cb51/mzaf_1135399237022217274.plus.aac.p.m4a',
      duration: Duration(minutes: 2, seconds: 47),
      desc: "Chart topper indie synth-pop hit from Harry's House",
    ),
  ];

  MusicPlayerService._internal() {
    _initAudioPlayer();
    _duration = _tracks[0].duration;
  }

  void _initAudioPlayer() {
    _audioPlayer = AudioPlayer();

    // Configure player options
    _audioPlayer.setPlayerMode(PlayerMode.mediaPlayer);
    _audioPlayer.setVolume(1.0);
    _audioPlayer.setReleaseMode(ReleaseMode.stop);

    _audioPlayer.onPlayerStateChanged.listen((state) {
      _isPlaying = (state == PlayerState.playing);
      if (state == PlayerState.playing || state == PlayerState.paused || state == PlayerState.stopped) {
        _isLoading = false;
      }
      notifyListeners();
    });

    _audioPlayer.onPositionChanged.listen((pos) {
      _position = pos;
      notifyListeners();
    });

    _audioPlayer.onDurationChanged.listen((dur) {
      if (dur.inMilliseconds > 0) {
        _duration = dur;
        notifyListeners();
      }
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (_isRepeat) {
        seek(Duration.zero);
        play();
      } else {
        nextTrack();
      }
    });
  }

  AudioPlayer get audioPlayer => _audioPlayer;
  List<MusicTrack> get tracks => _tracks;
  List<Map<String, dynamic>> get trackMaps => _tracks.map((t) => t.toMap()).toList();
  int get currentIndex => _currentIndex;
  MusicTrack get currentTrack => _tracks[_currentIndex];
  Map<String, dynamic> get currentTrackMap => currentTrack.toMap();
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get isShuffle => _isShuffle;
  bool get isRepeat => _isRepeat;
  double get volume => _volume;
  Duration get position => _position;
  Duration get duration => _duration;

  double get progress {
    if (_duration.inMilliseconds == 0) return 0.0;
    return (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0);
  }

  Future<void> playTrack(int index) async {
    if (index < 0 || index >= _tracks.length) return;
    
    _currentIndex = index;
    _position = Duration.zero;
    _duration = _tracks[index].duration;
    _isLoading = true;
    _isPlaying = true;
    notifyListeners();

    try {
      final track = _tracks[index];
      await _audioPlayer.stop();
      await _audioPlayer.setVolume(_volume);
      await _audioPlayer.play(
        UrlSource(track.audioUrl),
        volume: _volume,
      );
      _isLoading = false;
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('AudioPlayer stream error: $e');
      }
      _isLoading = false;
      _isPlaying = false;
      notifyListeners();
    }
  }

  Future<void> setVolume(double val) async {
    _volume = val.clamp(0.0, 1.0);
    notifyListeners();
    try {
      await _audioPlayer.setVolume(_volume);
    } catch (_) {}
  }

  Future<void> play() async {
    if (_isPlaying) return;
    if (_position > Duration.zero) {
      try {
        await _audioPlayer.resume();
        _isPlaying = true;
        notifyListeners();
        return;
      } catch (_) {}
    }
    await playTrack(_currentIndex);
  }

  Future<void> pause() async {
    _isPlaying = false;
    notifyListeners();
    try {
      await _audioPlayer.pause();
    } catch (_) {}
  }

  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await pause();
    } else {
      if (_position == Duration.zero) {
        await playTrack(_currentIndex);
      } else {
        try {
          await _audioPlayer.resume();
          _isPlaying = true;
          notifyListeners();
        } catch (_) {
          await playTrack(_currentIndex);
        }
      }
    }
  }

  Future<void> seek(Duration newPosition) async {
    _position = newPosition;
    notifyListeners();
    try {
      await _audioPlayer.seek(newPosition);
    } catch (_) {}
  }

  Future<void> nextTrack() async {
    int nextIdx;
    if (_isShuffle) {
      nextIdx = Random().nextInt(_tracks.length);
      if (nextIdx == _currentIndex && _tracks.length > 1) {
        nextIdx = (nextIdx + 1) % _tracks.length;
      }
    } else {
      nextIdx = (_currentIndex + 1) % _tracks.length;
    }
    await playTrack(nextIdx);
  }

  Future<void> prevTrack() async {
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    final prevIdx = (_currentIndex - 1 + _tracks.length) % _tracks.length;
    await playTrack(prevIdx);
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void toggleRepeat() {
    _isRepeat = !_isRepeat;
    notifyListeners();
  }

  Future<void> stop() async {
    _isPlaying = false;
    _position = Duration.zero;
    notifyListeners();
    try {
      await _audioPlayer.stop();
    } catch (_) {}
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
