// Typed models for the iWire API.
//
// Parsing is deliberately defensive: a field the backend has not populated yet must not
// crash a screen, so anything unparseable falls back to a safe default instead of throwing.

int _asInt(Object? value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

int? _asIntOrNull(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String _asString(Object? value, {String fallback = ''}) {
  return value is String ? value : fallback;
}

String? _asStringOrNull(Object? value) => value is String && value.isNotEmpty ? value : null;

bool _asBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is String) return value == 'true';
  return fallback;
}

DateTime? _asDate(Object? value) {
  if (value is String) return DateTime.tryParse(value);
  return null;
}

/// Genres arrive as `[{ "genre": { "name": "Soul" } }]`.
List<String> _genreNames(Object? raw) {
  if (raw is! List) return const <String>[];
  final names = <String>[];
  for (final entry in raw) {
    if (entry is Map && entry['genre'] is Map) {
      final name = (entry['genre'] as Map)['name'];
      if (name is String && name.isNotEmpty) names.add(name);
    }
  }
  return names;
}

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) parse) {
  if (raw is! List) return <T>[];
  final result = <T>[];
  for (final entry in raw) {
    if (entry is Map<String, dynamic>) {
      result.add(parse(entry));
    } else if (entry is Map) {
      result.add(parse(Map<String, dynamic>.from(entry)));
    }
  }
  return result;
}

class Artist {
  const Artist({required this.id, required this.name, this.bio, this.imageUrl});

  final String id;
  final String name;
  final String? bio;
  final String? imageUrl;

  factory Artist.fromJson(Map<String, dynamic> json) {
    return Artist(
      id: _asString(json['id']),
      name: _asString(json['name'], fallback: 'Unknown artist'),
      bio: _asStringOrNull(json['bio']),
      imageUrl: _asStringOrNull(json['imageUrl']),
    );
  }
}

class Album {
  const Album({
    required this.id,
    required this.title,
    this.coverUrl,
    this.artist,
    this.releaseDate,
    this.tracks = const <Track>[],
  });

  final String id;
  final String title;
  final String? coverUrl;
  final Artist? artist;
  final DateTime? releaseDate;
  final List<Track> tracks;

  /// `withTracks: false` is used when parsing an album that is nested inside a track,
  /// otherwise artist -> album -> track -> album would recurse forever.
  factory Album.fromJson(Map<String, dynamic> json, {bool withTracks = true}) {
    final artistJson = json['artist'];
    return Album(
      id: _asString(json['id']),
      title: _asString(json['title'], fallback: 'Untitled album'),
      coverUrl: _asStringOrNull(json['coverUrl']),
      artist: artistJson is Map ? Artist.fromJson(Map<String, dynamic>.from(artistJson)) : null,
      releaseDate: _asDate(json['releaseDate']),
      tracks: withTracks ? _list(json['tracks'], Track.fromJson) : const <Track>[],
    );
  }
}

class Track {
  const Track({
    required this.id,
    required this.title,
    required this.durationSeconds,
    this.coverUrl,
    this.artist,
    this.album,
    this.genres = const <String>[],
    this.streamUrl,
  });

  final String id;
  final String title;
  final int durationSeconds;
  final String? coverUrl;
  final Artist? artist;
  final Album? album;
  final List<String> genres;
  final String? streamUrl;

  String get formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  factory Track.fromJson(Map<String, dynamic> json) {
    final artistJson = json['artist'];
    final albumJson = json['album'];

    return Track(
      id: _asString(json['id']),
      title: _asString(json['title'], fallback: 'Untitled track'),
      durationSeconds: _asInt(json['durationSeconds']),
      coverUrl: _asStringOrNull(json['coverUrl']),
      artist: artistJson is Map ? Artist.fromJson(Map<String, dynamic>.from(artistJson)) : null,
      album: albumJson is Map
          ? Album.fromJson(Map<String, dynamic>.from(albumJson), withTracks: false)
          : null,
      genres: _genreNames(json['genres']),
      streamUrl: _firstStreamUrl(json['streamAssets']),
    );
  }
}

class Film {
  const Film({
    required this.id,
    required this.title,
    this.synopsis,
    this.posterUrl,
    this.backdropUrl,
    this.runtimeMinutes,
    this.rating,
    this.genres = const <String>[],
    this.streamUrl,
    this.releaseDate,
  });

  final String id;
  final String title;
  final String? synopsis;
  final String? posterUrl;
  final String? backdropUrl;
  final int? runtimeMinutes;
  final String? rating;
  final List<String> genres;
  final String? streamUrl;
  final DateTime? releaseDate;

  factory Film.fromJson(Map<String, dynamic> json) {
    return Film(
      id: _asString(json['id']),
      title: _asString(json['title'], fallback: 'Untitled film'),
      synopsis: _asStringOrNull(json['synopsis']),
      posterUrl: _asStringOrNull(json['posterUrl']),
      backdropUrl: _asStringOrNull(json['backdropUrl']),
      runtimeMinutes: _asIntOrNull(json['runtimeMinutes']),
      rating: _asStringOrNull(json['rating']),
      genres: _genreNames(json['genres']),
      streamUrl: _firstStreamUrl(json['streamAssets']),
      releaseDate: _asDate(json['releaseDate']),
    );
  }
}

/// Picks a playable URL out of `streamAssets`. Until a video vendor is wired up the backend
/// returns a plain external URL; a Mux/Cloudflare playback id will take priority later.
String? _firstStreamUrl(Object? raw) {
  if (raw is! List) return null;
  for (final entry in raw) {
    if (entry is! Map) continue;
    final externalUrl = entry['externalUrl'];
    if (externalUrl is String && externalUrl.isNotEmpty) return externalUrl;
    final playbackId = entry['playbackId'];
    if (playbackId is String && playbackId.isNotEmpty) return playbackId;
  }
  return null;
}

class PlaylistItem {
  const PlaylistItem({
    required this.id,
    required this.mediaType,
    required this.mediaId,
    required this.position,
    this.media,
  });

  final String id;
  final String mediaType;
  final String mediaId;
  final int position;

  /// Either a [Track] or a [Film], depending on [mediaType].
  final Object? media;

  String get title {
    final value = media;
    if (value is Track) return value.title;
    if (value is Film) return value.title;
    return 'Unavailable';
  }

  factory PlaylistItem.fromJson(Map<String, dynamic> json) {
    final mediaType = _asString(json['mediaType']).toUpperCase();
    final mediaJson = json['media'];

    Object? media;
    if (mediaJson is Map) {
      final map = Map<String, dynamic>.from(mediaJson);
      media = mediaType == 'FILM' ? Film.fromJson(map) : Track.fromJson(map);
    }

    return PlaylistItem(
      id: _asString(json['id']),
      mediaType: mediaType,
      mediaId: _asString(json['mediaId']),
      position: _asInt(json['position']),
      media: media,
    );
  }
}

class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    this.description,
    this.isPublic = false,
    this.itemCount = 0,
    this.items = const <PlaylistItem>[],
  });

  final String id;
  final String name;
  final String? description;
  final bool isPublic;
  final int itemCount;
  final List<PlaylistItem> items;

  factory Playlist.fromJson(Map<String, dynamic> json) {
    final count = json['_count'];
    return Playlist(
      id: _asString(json['id']),
      name: _asString(json['name'], fallback: 'Untitled playlist'),
      description: _asStringOrNull(json['description']),
      isPublic: _asBool(json['isPublic']),
      itemCount: count is Map ? _asInt(count['items']) : _list(json['items'], PlaylistItem.fromJson).length,
      items: _list(json['items'], PlaylistItem.fromJson),
    );
  }
}

class Favorite {
  const Favorite({
    required this.id,
    required this.mediaType,
    required this.mediaId,
    this.media,
  });

  final String id;
  final String mediaType;
  final String mediaId;
  final Object? media;

  String get title {
    final value = media;
    if (value is Track) return value.title;
    if (value is Film) return value.title;
    return 'Unavailable';
  }

  factory Favorite.fromJson(Map<String, dynamic> json) {
    final mediaType = _asString(json['mediaType']).toUpperCase();
    final mediaJson = json['media'];

    Object? media;
    if (mediaJson is Map) {
      final map = Map<String, dynamic>.from(mediaJson);
      media = mediaType == 'FILM' ? Film.fromJson(map) : Track.fromJson(map);
    }

    return Favorite(
      id: _asString(json['id']),
      mediaType: mediaType,
      mediaId: _asString(json['mediaId']),
      media: media,
    );
  }
}

class PlaybackProgress {
  const PlaybackProgress({
    required this.mediaType,
    required this.mediaId,
    required this.positionSeconds,
    this.durationSeconds,
    this.completed = false,
    this.media,
  });

  final String mediaType;
  final String mediaId;
  final int positionSeconds;
  final int? durationSeconds;
  final bool completed;
  final Object? media;

  double get fractionComplete {
    final total = durationSeconds;
    if (total == null || total <= 0) return 0;
    return (positionSeconds / total).clamp(0.0, 1.0);
  }

  factory PlaybackProgress.fromJson(Map<String, dynamic> json) {
    return PlaybackProgress(
      mediaType: _asString(json['mediaType']).toUpperCase(),
      mediaId: _asString(json['mediaId']),
      positionSeconds: _asInt(json['positionSeconds']),
      durationSeconds: _asIntOrNull(json['durationSeconds']),
      completed: _asBool(json['completed']),
      media: _parseMedia(_asString(json['mediaType']).toUpperCase(), json['media']),
    );
  }
}

Object? _parseMedia(String mediaType, Object? raw) {
  if (raw is! Map) return null;
  final map = Map<String, dynamic>.from(raw);
  return mediaType == 'FILM' ? Film.fromJson(map) : Track.fromJson(map);
}

class HomeFeed {
  const HomeFeed({
    this.films = const <Film>[],
    this.tracks = const <Track>[],
    this.albums = const <Album>[],
  });

  final List<Film> films;
  final List<Track> tracks;
  final List<Album> albums;

  bool get isEmpty => films.isEmpty && tracks.isEmpty && albums.isEmpty;

  factory HomeFeed.fromJson(Map<String, dynamic> json) {
    return HomeFeed(
      films: _list(json['featuredMovies'], Film.fromJson),
      tracks: _list(json['featuredTracks'], Track.fromJson),
      albums: _list(json['featuredAlbums'], Album.fromJson),
    );
  }
}

class PagedResult<T> {
  const PagedResult({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
  });

  final List<T> items;
  final String? nextCursor;
  final bool hasMore;

  factory PagedResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) parse,
  ) {
    return PagedResult<T>(
      items: _list(json['items'], parse),
      nextCursor: _asStringOrNull(json['nextCursor']),
      hasMore: _asBool(json['hasMore']),
    );
  }
}

class User {
  const User({
    required this.id,
    required this.email,
    required this.displayName,
    this.avatarUrl,
    this.emailVerified = false,
    this.role = 'USER',
  });

  final String id;
  final String email;
  final String displayName;
  final String? avatarUrl;
  final bool emailVerified;
  final String role;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: _asString(json['id']),
      email: _asString(json['email']),
      displayName: _asString(json['displayName'], fallback: 'iWire user'),
      avatarUrl: _asStringOrNull(json['avatarUrl']),
      emailVerified: _asBool(json['emailVerified']),
      role: _asString(json['role'], fallback: 'USER'),
    );
  }
}

class TokenPair {
  const TokenPair({
    required this.accessToken,
    required this.refreshToken,
    this.accessTokenExpiresAt,
    this.refreshTokenExpiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime? accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;

  factory TokenPair.fromJson(Map<String, dynamic> json) {
    return TokenPair(
      accessToken: _asString(json['accessToken']),
      refreshToken: _asString(json['refreshToken']),
      accessTokenExpiresAt: _asDate(json['accessTokenExpiresAt']),
      refreshTokenExpiresAt: _asDate(json['refreshTokenExpiresAt']),
    );
  }
}

class AuthResult {
  const AuthResult({required this.user, required this.tokens});

  final User user;
  final TokenPair tokens;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    final tokensJson = json['tokens'];

    return AuthResult(
      user: userJson is Map ? User.fromJson(Map<String, dynamic>.from(userJson)) : const User(id: '', email: '', displayName: ''),
      tokens: tokensJson is Map
          ? TokenPair.fromJson(Map<String, dynamic>.from(tokensJson))
          : const TokenPair(accessToken: '', refreshToken: ''),
    );
  }
}

class SearchResults {
  const SearchResults({
    this.films = const <Film>[],
    this.tracks = const <Track>[],
    this.albums = const <Album>[],
    this.artists = const <Artist>[],
  });

  final List<Film> films;
  final List<Track> tracks;
  final List<Album> albums;
  final List<Artist> artists;

  bool get isEmpty => films.isEmpty && tracks.isEmpty && albums.isEmpty && artists.isEmpty;

  factory SearchResults.fromJson(Map<String, dynamic> json) {
    return SearchResults(
      films: _list(json['films'], Film.fromJson),
      tracks: _list(json['tracks'], Track.fromJson),
      albums: _list(json['albums'], Album.fromJson),
      artists: _list(json['artists'], Artist.fromJson),
    );
  }
}
