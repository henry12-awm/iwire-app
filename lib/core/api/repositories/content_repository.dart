import '../api_client.dart';
import '../models.dart';

class ContentRepository {
  ContentRepository({required ApiClient client}) : _client = client;

  final ApiClient _client;

  Future<HomeFeed> home() async {
    return HomeFeed.fromJson(await _client.get('/v1/content/home'));
  }

  Future<PagedResult<Film>> films({int limit = 20, String? cursor}) async {
    final json = await _client.get(
      '/v1/content/movies',
      query: {'limit': limit, 'cursor': cursor},
    );
    return PagedResult<Film>.fromJson(json, Film.fromJson);
  }

  Future<Film> film(String id) async {
    return Film.fromJson(await _client.get('/v1/content/movies/$id'));
  }

  Future<PagedResult<Track>> tracks({int limit = 20, String? cursor}) async {
    final json = await _client.get(
      '/v1/content/tracks',
      query: {'limit': limit, 'cursor': cursor},
    );
    return PagedResult<Track>.fromJson(json, Track.fromJson);
  }

  Future<Track> track(String id) async {
    return Track.fromJson(await _client.get('/v1/content/tracks/$id'));
  }

  Future<PagedResult<Album>> albums({int limit = 20, String? cursor}) async {
    final json = await _client.get(
      '/v1/content/albums',
      query: {'limit': limit, 'cursor': cursor},
    );
    return PagedResult<Album>.fromJson(json, Album.fromJson);
  }

  Future<Album> album(String id) async {
    return Album.fromJson(await _client.get('/v1/content/albums/$id'));
  }

  Future<PagedResult<Artist>> artists({int limit = 20, String? cursor}) async {
    final json = await _client.get(
      '/v1/content/artists',
      query: {'limit': limit, 'cursor': cursor},
    );
    return PagedResult<Artist>.fromJson(json, Artist.fromJson);
  }

  Future<Artist> artist(String id) async {
    return Artist.fromJson(await _client.get('/v1/content/artists/$id'));
  }

  Future<SearchResults> search(
    String term, {
    String type = 'all',
    int limit = 20,
  }) async {
    if (term.trim().isEmpty) return const SearchResults();

    final json = await _client.get(
      '/v1/content/search',
      query: {'q': term.trim(), 'type': type, 'limit': limit},
    );

    return SearchResults.fromJson(json);
  }
}
