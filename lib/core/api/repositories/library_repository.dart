import '../api_client.dart';
import '../models.dart';

class LibraryRepository {
  LibraryRepository({required ApiClient client}) : _client = client;

  final ApiClient _client;

  Future<PagedResult<Favorite>> favorites({
    String? mediaType,
    int limit = 50,
    String? cursor,
  }) async {
    final json = await _client.get(
      '/v1/library/favorites',
      query: {'limit': limit, 'cursor': cursor, 'mediaType': mediaType},
    );

    return PagedResult<Favorite>.fromJson(json, Favorite.fromJson);
  }

  Future<void> addFavorite({required String mediaType, required String mediaId}) async {
    await _client.post(
      '/v1/library/favorites',
      body: {'mediaType': mediaType, 'mediaId': mediaId},
    );
  }

  Future<void> removeFavorite({required String mediaType, required String mediaId}) async {
    await _client.delete(
      '/v1/library/favorites',
      body: {'mediaType': mediaType, 'mediaId': mediaId},
    );
  }

  Future<PagedResult<Playlist>> playlists({int limit = 20, String? cursor}) async {
    final json = await _client.get(
      '/v1/library/playlists',
      query: {'limit': limit, 'cursor': cursor},
    );

    return PagedResult<Playlist>.fromJson(json, Playlist.fromJson);
  }

  Future<Playlist> playlist(String id) async {
    return Playlist.fromJson(await _client.get('/v1/library/playlists/$id'));
  }

  Future<Playlist> createPlaylist({
    required String name,
    String? description,
    bool isPublic = false,
  }) async {
    final json = await _client.post(
      '/v1/library/playlists',
      body: {
        'name': name,
        if (description != null) 'description': description,
        'isPublic': isPublic,
      },
    );

    return Playlist.fromJson(json);
  }

  Future<void> deletePlaylist(String id) async {
    await _client.delete('/v1/library/playlists/$id');
  }

  Future<void> addPlaylistItem({
    required String playlistId,
    required String mediaType,
    required String mediaId,
  }) async {
    await _client.post(
      '/v1/library/playlists/$playlistId/items',
      body: {'mediaType': mediaType, 'mediaId': mediaId},
    );
  }

  Future<void> removePlaylistItem({
    required String playlistId,
    required String itemId,
  }) async {
    await _client.delete('/v1/library/playlists/$playlistId/items/$itemId');
  }

  Future<List<PlaybackProgress>> continueWatching({String? mediaType, int limit = 20}) async {
    final json = await _client.get(
      '/v1/progress/continue',
      query: {'limit': limit, 'mediaType': mediaType},
    );

    final items = json['items'];
    if (items is! List) return const <PlaybackProgress>[];

    return items
        .whereType<Map>()
        .map((entry) => PlaybackProgress.fromJson(Map<String, dynamic>.from(entry)))
        .toList();
  }

  Future<void> saveProgress({
    required String mediaType,
    required String mediaId,
    required int positionSeconds,
    int? durationSeconds,
  }) async {
    await _client.put(
      '/v1/progress',
      body: {
        'mediaType': mediaType,
        'mediaId': mediaId,
        'positionSeconds': positionSeconds,
        if (durationSeconds != null) 'durationSeconds': durationSeconds,
      },
    );
  }
}
