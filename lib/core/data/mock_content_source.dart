import '../api/models.dart';

/// Local sample data so the app can run with `--dart-define=IWIRE_USE_MOCK_DATA=true`.
///
/// Mirrors the backend seed so screens look the same either way. Film posters point at
/// bundled assets, so the demo works with no network at all.
class MockContentSource {
  const MockContentSource._();

  static const String _poster = 'assets/images/MovieImages/tears_of_steel.jpg';
  static const String _posterAlt = 'assets/images/MovieImages/sintel.jpg';
  static const String _posterAlt2 = 'assets/images/MovieImages/big_buck_bunny.jpg';
  static const String _posterAlt3 = 'assets/images/MovieImages/the_dark_knight.jpg';
  static const String _posterAlt4 = 'assets/images/MovieImages/titanic.jpg';
  static const String _cover = 'assets/images/stranger_worlds_hero.jpg';

  static const Artist marlow = Artist(
    id: 'mock-artist-marlow',
    name: 'Marlow Vance',
    bio: 'Neo-soul singer-songwriter from Long Beach.',
  );

  static const Artist kestrel = Artist(
    id: 'mock-artist-kestrel',
    name: 'Kestrel',
    bio: 'Producer and vocalist working between R&B and electronic music.',
  );

  static const Artist northline = Artist(
    id: 'mock-artist-northline',
    name: 'Northline Syndicate',
    bio: 'Independent hip-hop collective.',
  );

  static const List<Artist> artists = <Artist>[marlow, kestrel, northline];

  static const List<Track> _midnightTracks = <Track>[
    Track(
      id: 'mock-track-slow-burn',
      title: 'Slow Burn',
      durationSeconds: 214,
      coverUrl: _cover,
      artist: marlow,
      genres: <String>['Soul'],
    ),
    Track(
      id: 'mock-track-paper-lanterns',
      title: 'Paper Lanterns',
      durationSeconds: 196,
      coverUrl: _cover,
      artist: marlow,
      genres: <String>['Soul'],
    ),
    Track(
      id: 'mock-track-sunday-drive',
      title: 'Sunday Drive',
      durationSeconds: 238,
      coverUrl: _cover,
      artist: marlow,
      genres: <String>['Soul'],
    ),
  ];

  static const List<Track> _glassTracks = <Track>[
    Track(
      id: 'mock-track-glass-hours',
      title: 'Glass Hours',
      durationSeconds: 302,
      coverUrl: _cover,
      artist: kestrel,
      genres: <String>['Electronic'],
    ),
    Track(
      id: 'mock-track-static-bloom',
      title: 'Static Bloom',
      durationSeconds: 271,
      coverUrl: _cover,
      artist: kestrel,
      genres: <String>['Electronic'],
    ),
    Track(
      id: 'mock-track-undertow',
      title: 'Undertow',
      durationSeconds: 255,
      coverUrl: _cover,
      artist: kestrel,
      genres: <String>['Electronic'],
    ),
  ];

  static const List<Track> _cityTracks = <Track>[
    Track(
      id: 'mock-track-city-limits',
      title: 'City Limits',
      durationSeconds: 188,
      coverUrl: _cover,
      artist: northline,
      genres: <String>['Hip-Hop'],
    ),
    Track(
      id: 'mock-track-broad-street',
      title: 'Broad Street',
      durationSeconds: 205,
      coverUrl: _cover,
      artist: northline,
      genres: <String>['Hip-Hop'],
    ),
    Track(
      id: 'mock-track-no-favors',
      title: 'No Favors',
      durationSeconds: 176,
      coverUrl: _cover,
      artist: northline,
      genres: <String>['Hip-Hop'],
    ),
  ];

  static const Album midnightTape = Album(
    id: 'mock-album-midnight',
    title: 'Midnight Tape',
    coverUrl: _cover,
    artist: marlow,
    tracks: _midnightTracks,
  );

  static const Album glassHours = Album(
    id: 'mock-album-glass-hours',
    title: 'Glass Hours',
    coverUrl: _cover,
    artist: kestrel,
    tracks: _glassTracks,
  );

  static const Album cityLimits = Album(
    id: 'mock-album-city-limits',
    title: 'City Limits',
    coverUrl: _cover,
    artist: northline,
    tracks: _cityTracks,
  );

  static const List<Album> albums = <Album>[midnightTape, glassHours, cityLimits];

  static const List<Track> tracks = <Track>[
    Track(
      id: 'mock-track-slow-burn',
      title: 'Slow Burn',
      durationSeconds: 214,
      coverUrl: _cover,
      artist: marlow,
      genres: <String>['Soul'],
    ),
    Track(
      id: 'mock-track-paper-lanterns',
      title: 'Paper Lanterns',
      durationSeconds: 196,
      coverUrl: _cover,
      artist: marlow,
      genres: <String>['Soul'],
    ),
    Track(
      id: 'mock-track-sunday-drive',
      title: 'Sunday Drive',
      durationSeconds: 238,
      coverUrl: _cover,
      artist: marlow,
      genres: <String>['Soul'],
    ),
    Track(
      id: 'mock-track-glass-hours',
      title: 'Glass Hours',
      durationSeconds: 302,
      coverUrl: _cover,
      artist: kestrel,
      genres: <String>['Electronic'],
    ),
    Track(
      id: 'mock-track-static-bloom',
      title: 'Static Bloom',
      durationSeconds: 271,
      coverUrl: _cover,
      artist: kestrel,
      genres: <String>['Electronic'],
    ),
    Track(
      id: 'mock-track-undertow',
      title: 'Undertow',
      durationSeconds: 255,
      coverUrl: _cover,
      artist: kestrel,
      genres: <String>['Electronic'],
    ),
    Track(
      id: 'mock-track-city-limits',
      title: 'City Limits',
      durationSeconds: 188,
      coverUrl: _cover,
      artist: northline,
      genres: <String>['Hip-Hop'],
    ),
    Track(
      id: 'mock-track-broad-street',
      title: 'Broad Street',
      durationSeconds: 205,
      coverUrl: _cover,
      artist: northline,
      genres: <String>['Hip-Hop'],
    ),
    Track(
      id: 'mock-track-no-favors',
      title: 'No Favors',
      durationSeconds: 176,
      coverUrl: _cover,
      artist: northline,
      genres: <String>['Hip-Hop'],
    ),
  ];

  static const List<Film> films = <Film>[
    Film(
      id: 'mock-film-long-return',
      title: 'The Long Return',
      synopsis: 'A ferry captain takes one last crossing before the harbour closes for good.',
      posterUrl: _poster,
      backdropUrl: _poster,
      runtimeMinutes: 112,
      rating: 'PG-13',
      genres: <String>['Drama'],
    ),
    Film(
      id: 'mock-film-glass-harbour',
      title: 'Glass Harbour',
      synopsis: 'A detective investigating a missing trawler discovers the town already knows.',
      posterUrl: _posterAlt,
      backdropUrl: _posterAlt,
      runtimeMinutes: 128,
      rating: 'R',
      genres: <String>['Thriller'],
    ),
    Film(
      id: 'mock-film-signal-noise',
      title: 'Signal & Noise',
      synopsis: 'Inside the studio with three producers rebuilding a genre from scratch.',
      posterUrl: _posterAlt2,
      backdropUrl: _posterAlt2,
      runtimeMinutes: 94,
      rating: 'PG',
      genres: <String>['Documentary'],
    ),
    Film(
      id: 'mock-film-northbound',
      title: 'Northbound',
      synopsis: 'Two estranged brothers drive the Alaska highway to settle their father estate.',
      posterUrl: _posterAlt3,
      backdropUrl: _posterAlt3,
      runtimeMinutes: 137,
      rating: 'PG-13',
      genres: <String>['Drama'],
    ),
    Film(
      id: 'mock-film-static',
      title: 'Static',
      synopsis: 'A late-night radio host starts receiving calls from tomorrow.',
      posterUrl: _posterAlt4,
      backdropUrl: _posterAlt4,
      runtimeMinutes: 105,
      rating: 'R',
      genres: <String>['Thriller'],
    ),
  ];

  static const HomeFeed homeFeed = HomeFeed(
    films: films,
    tracks: tracks,
    albums: albums,
  );

  static SearchResults search(String term, {String type = 'all'}) {
    final needle = term.trim().toLowerCase();
    if (needle.isEmpty) return const SearchResults();

    final includeFilms = type == 'all' || type == 'film';
    final includeMusic = type == 'all' || type == 'music';

    return SearchResults(
      films: includeFilms
          ? films.where((film) => film.title.toLowerCase().contains(needle)).toList()
          : const <Film>[],
      tracks: includeMusic
          ? tracks.where((track) => track.title.toLowerCase().contains(needle)).toList()
          : const <Track>[],
      albums: includeMusic
          ? albums.where((album) => album.title.toLowerCase().contains(needle)).toList()
          : const <Album>[],
      artists: includeMusic
          ? artists.where((artist) => artist.name.toLowerCase().contains(needle)).toList()
          : const <Artist>[],
    );
  }
}
