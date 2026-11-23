import 'dart:convert';
import '../state/dunda_state_controller.dart';
import 'radio_http_client.dart';

/// Client for Dunda's Cloudflare Workers / Node Spotify OAuth & Client-Credentials proxy.
class SpotifyApiService {
  static const String defaultBaseUrl = String.fromEnvironment(
    'SPOTIFY_PROXY_URL',
    defaultValue: 'https://dunda-spotify-proxy.support-dunda.workers.dev',
  );

  final String baseUrl;
  final Duration timeout;
  final Future<String> Function(
    Uri uri,
    Duration timeout, {
    Map<String, String> headers,
  }) _getText;

  SpotifyApiService({
    this.baseUrl = defaultBaseUrl,
    this.timeout = const Duration(seconds: 8),
    Future<String> Function(
      Uri uri,
      Duration timeout, {
      Map<String, String> headers,
    })?
        httpGet,
  }) : _getText = httpGet ?? httpGetText;

  static Uri _buildEndpoint(
    String baseUrl,
    String path, [
    Map<String, String> query = const {},
  ]) {
    final base = Uri.parse(baseUrl.replaceAll(RegExp(r'/+$'), ''));
    return base.replace(
      path: '${base.path}$path',
      queryParameters: query.isEmpty ? null : query,
    );
  }

  /// Parses either normalized proxy payloads (`{ "tracks": [...] }`) or
  /// raw Spotify Web API payloads (`{ "items": [...] }` / `{ "tracks": { "items": [...] } }`).
  static List<DundaTrack> parseTracks(String rawBody) {
    final trimmed = rawBody.trim();
    if (trimmed.isEmpty) return const [];

    final decoded = jsonDecode(trimmed);
    List<dynamic> rawList = const [];
    if (decoded is List) {
      rawList = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final tracksField = decoded['tracks'];
      if (tracksField is List) {
        rawList = tracksField;
      } else if (tracksField is Map && tracksField['items'] is List) {
        rawList = tracksField['items'] as List;
      } else if (decoded['items'] is List) {
        rawList = decoded['items'] as List;
      }
    }

    final results = <DundaTrack>[];
    for (final entry in rawList) {
      if (entry is Map) {
        final track = DundaTrack.fromJson(Map<String, dynamic>.from(entry));
        if (track.title.isNotEmpty) {
          results.add(track);
        }
      }
    }
    return results;
  }

  /// Fetches personalized top tracks if [userAccessToken] is supplied, or
  /// Client-Credentials featured tracks from the proxy otherwise.
  Future<List<DundaTrack>> fetchTopTracks({
    String? userAccessToken,
    String timeRange = 'long_term',
    int limit = 10,
  }) async {
    final uri = _buildEndpoint(baseUrl, '/spotify/top-tracks', {
      'time_range': timeRange,
      'limit': '$limit',
    });
    final token = (userAccessToken ?? '').trim();
    final body = await _getText(
      uri,
      timeout,
      headers: token.isNotEmpty ? {'Authorization': 'Bearer $token'} : const {},
    );
    return parseTracks(body);
  }

  /// Fetches curated trending tracks via the proxy's Client-Credentials flow.
  Future<List<DundaTrack>> fetchFeaturedTracks({
    int limit = 12,
    String market = 'ZM',
  }) async {
    final uri = _buildEndpoint(baseUrl, '/spotify/featured', {
      'limit': '$limit',
      'market': market,
    });
    final body = await _getText(uri, timeout);
    return parseTracks(body);
  }

  /// Searches Spotify tracks through the proxy using Client Credentials.
  Future<List<DundaTrack>> searchTracks(
    String query, {
    int limit = 15,
    String market = 'ZM',
  }) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final uri = _buildEndpoint(baseUrl, '/spotify/search', {
      'q': q,
      'limit': '$limit',
      'market': market,
    });
    final body = await _getText(uri, timeout);
    return parseTracks(body);
  }
}
