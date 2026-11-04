// End-to-end check of the app's real repository layer against a running iWire backend.
//
// This deliberately runs under `dart run` (not `flutter test`) so the HTTP calls are real:
//   dart run tool/api_smoke.dart
//
// Requires the backend to be running and seeded. Exits non-zero on any failed assertion.

import 'dart:io';

import 'package:iwire_digital/core/api/api_client.dart';
import 'package:iwire_digital/core/api/repositories/auth_repository.dart';
import 'package:iwire_digital/core/api/repositories/content_repository.dart';
import 'package:iwire_digital/core/api/repositories/library_repository.dart';
import 'package:iwire_digital/core/api/session_store.dart';

const String _baseUrl = String.fromEnvironment(
  'IWIRE_API_BASE_URL',
  defaultValue: 'http://localhost:3000',
);

int _failures = 0;

void check(String label, bool condition, [Object? actual]) {
  if (condition) {
    stdout.writeln('  ok    $label');
  } else {
    _failures++;
    stdout.writeln('  FAIL  $label${actual == null ? '' : ' (got: $actual)'}');
  }
}

Future<void> main() async {
  stdout.writeln('iWire app -> backend smoke test ($_baseUrl)');

  final store = InMemorySessionStore();
  final client = ApiClient(baseUrl: _baseUrl, sessionStore: store);
  final auth = AuthRepository(client: client, sessionStore: store);
  final content = ContentRepository(client: client);
  final library = LibraryRepository(client: client);

  try {
    stdout.writeln('\nauth');
    final result = await auth.login(
      email: 'demo@iwire.test',
      password: 'iwire-demo-1234',
      deviceLabel: 'api_smoke.dart',
    );
    check('login returns a user', result.user.email == 'demo@iwire.test', result.user.email);
    check('login stores tokens', (await store.readAccessToken())?.isNotEmpty ?? false);

    final me = await auth.currentUser();
    check('GET /auth/me resolves the user', me?.displayName == 'Demo Listener', me?.displayName);

    stdout.writeln('\ncontent');
    final home = await content.home();
    check('home feed has films', home.films.isNotEmpty, home.films.length);
    check('home feed has tracks', home.tracks.isNotEmpty, home.tracks.length);
    check('film titles parse', home.films.first.title.isNotEmpty, home.films.first.title);
    check(
      'track artist parses',
      home.tracks.first.artist?.name.isNotEmpty ?? false,
      home.tracks.first.artist?.name,
    );
    check('track duration parses', home.tracks.first.durationSeconds > 0);

    final films = await content.films(limit: 3);
    check('paginated films limited to 3', films.items.length == 3, films.items.length);
    check('nextCursor exposed', films.hasMore);

    final detail = await content.film(films.items.first.id);
    check('film detail loads', detail.id == films.items.first.id);

    final search = await content.search('glass');
    check('search finds a film', search.films.isNotEmpty, search.films.length);
    check('search finds music', search.tracks.isNotEmpty || search.albums.isNotEmpty);

    stdout.writeln('\nlibrary');
    final favorites = await library.favorites();
    check('favorites load', favorites.items.isNotEmpty, favorites.items.length);

    await library.addFavorite(mediaType: 'FILM', mediaId: films.items.first.id);
    final afterAdd = await library.favorites(mediaType: 'FILM');
    check('favorite add is reflected', afterAdd.items.any((f) => f.mediaId == films.items.first.id));

    await library.removeFavorite(mediaType: 'FILM', mediaId: films.items.first.id);
    final afterRemove = await library.favorites(mediaType: 'FILM');
    check(
      'favorite remove is reflected',
      !afterRemove.items.any((f) => f.mediaId == films.items.first.id),
    );

    final created = await library.createPlaylist(name: 'Smoke ${DateTime.now().millisecondsSinceEpoch}');
    check('playlist created', created.name.isNotEmpty, created.name);

    await library.addPlaylistItem(
      playlistId: created.id,
      mediaType: 'FILM',
      mediaId: films.items.first.id,
    );
    final loaded = await library.playlist(created.id);
    check('playlist item hydrated', loaded.items.isNotEmpty && loaded.items.first.title.isNotEmpty);

    await library.deletePlaylist(created.id);
    check('playlist deleted', true);

    stdout.writeln('\nprogress');
    await library.saveProgress(
      mediaType: 'FILM',
      mediaId: films.items.first.id,
      positionSeconds: 1200,
      durationSeconds: 7200,
    );
    final resume = await library.continueWatching();
    check('continue watching returns entries', resume.isNotEmpty, resume.length);
    check(
      'saved position round-trips',
      resume.any((p) => p.mediaId == films.items.first.id && p.positionSeconds == 1200),
    );

    stdout.writeln('\nsession');
    await auth.logout();
    check('logout clears local tokens', (await store.readAccessToken()) == null);
  } catch (error) {
    _failures++;
    stdout.writeln('\nUNEXPECTED ERROR: $error');
  } finally {
    client.close();
  }

  stdout.writeln('');
  if (_failures == 0) {
    stdout.writeln('All smoke checks passed.');
    exit(0);
  }

  stdout.writeln('$_failures check(s) failed.');
  exit(1);
}
