import 'package:flutter_test/flutter_test.dart';
import 'package:iwire_digital/core/api/models.dart';
import 'package:iwire_digital/core/data/mock_content_source.dart';

void main() {
  group('Track parsing', () {
    test('parses nested artist, album and genres without recursing', () {
      final track = Track.fromJson(<String, dynamic>{
        'id': 't1',
        'title': 'Glass Hours',
        'durationSeconds': 302,
        'artist': <String, dynamic>{'id': 'a1', 'name': 'Kestrel'},
        'album': <String, dynamic>{
          'id': 'al1',
          'title': 'Glass Hours',
          'tracks': <dynamic>[
            <String, dynamic>{'id': 't2', 'title': 'Static Bloom', 'durationSeconds': 271},
          ],
        },
        'genres': <dynamic>[
          <String, dynamic>{
            'genre': <String, dynamic>{'name': 'Electronic'},
          },
        ],
        'streamAssets': <dynamic>[
          <String, dynamic>{'provider': 'OTHER', 'externalUrl': 'https://cdn.example/audio.m4a'},
        ],
      });

      expect(track.title, 'Glass Hours');
      expect(track.artist?.name, 'Kestrel');
      expect(track.album?.title, 'Glass Hours');
      expect(track.genres, <String>['Electronic']);
      expect(track.streamUrl, 'https://cdn.example/audio.m4a');
      expect(track.formattedDuration, '5:02');
      // The nested album must not have pulled its tracks in, or parsing would recurse.
      expect(track.album?.tracks, isEmpty);
    });

    test('survives missing and malformed fields', () {
      final track = Track.fromJson(<String, dynamic>{
        'id': 't1',
        'durationSeconds': 'not-a-number',
        'genres': 'not-a-list',
      });

      expect(track.title, 'Untitled track');
      expect(track.durationSeconds, 0);
      expect(track.genres, isEmpty);
      expect(track.streamUrl, isNull);
    });
  });

  group('Film parsing', () {
    test('reads runtime, rating and first playable stream', () {
      final film = Film.fromJson(<String, dynamic>{
        'id': 'f1',
        'title': 'Northbound',
        'runtimeMinutes': 137,
        'rating': 'PG-13',
        'genres': <dynamic>[
          <String, dynamic>{
            'genre': <String, dynamic>{'name': 'Drama'},
          },
        ],
        'streamAssets': <dynamic>[
          <String, dynamic>{'provider': 'MUX', 'playbackId': 'playback-123'},
        ],
      });

      expect(film.runtimeMinutes, 137);
      expect(film.rating, 'PG-13');
      expect(film.genres, <String>['Drama']);
      expect(film.streamUrl, 'playback-123');
    });
  });

  group('PagedResult', () {
    test('parses items and cursor state', () {
      final page = PagedResult<Film>.fromJson(<String, dynamic>{
        'items': <dynamic>[
          <String, dynamic>{'id': 'f1', 'title': 'Static'},
          <String, dynamic>{'id': 'f2', 'title': 'Northbound'},
        ],
        'nextCursor': 'f2',
        'hasMore': true,
      }, Film.fromJson);

      expect(page.items, hasLength(2));
      expect(page.nextCursor, 'f2');
      expect(page.hasMore, isTrue);
      expect(page.items.first.title, 'Static');
    });
  });

  group('Playlist parsing', () {
    test('hydrates mixed media items', () {
      final playlist = Playlist.fromJson(<String, dynamic>{
        'id': 'p1',
        'name': 'Late Night',
        'items': <dynamic>[
          <String, dynamic>{
            'id': 'i1',
            'mediaType': 'TRACK',
            'mediaId': 't1',
            'position': 0,
            'media': <String, dynamic>{'id': 't1', 'title': 'Slow Burn', 'durationSeconds': 214},
          },
          <String, dynamic>{
            'id': 'i2',
            'mediaType': 'FILM',
            'mediaId': 'f1',
            'position': 1,
            'media': <String, dynamic>{'id': 'f1', 'title': 'Static'},
          },
        ],
      });

      expect(playlist.name, 'Late Night');
      expect(playlist.items, hasLength(2));
      expect(playlist.items[0].media, isA<Track>());
      expect(playlist.items[1].media, isA<Film>());
      expect(playlist.items[1].title, 'Static');
    });
  });

  group('AuthResult', () {
    test('parses user and token pair', () {
      final result = AuthResult.fromJson(<String, dynamic>{
        'user': <String, dynamic>{
          'id': 'u1',
          'email': 'demo@iwire.test',
          'displayName': 'Demo Listener',
          'emailVerified': true,
        },
        'tokens': <String, dynamic>{
          'accessToken': 'access-abc',
          'refreshToken': 'refresh-xyz',
        },
      });

      expect(result.user.email, 'demo@iwire.test');
      expect(result.user.emailVerified, isTrue);
      expect(result.tokens.accessToken, 'access-abc');
      expect(result.tokens.refreshToken, 'refresh-xyz');
    });
  });

  group('MockContentSource', () {
    test('provides a non-empty offline catalog', () {
      expect(MockContentSource.films, hasLength(5));
      expect(MockContentSource.tracks, hasLength(9));
      expect(MockContentSource.albums, hasLength(3));
      expect(MockContentSource.search('glass').films, isNotEmpty);
    });
  });
}
