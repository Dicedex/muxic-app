import 'dart:convert';
import 'radio_http_client.dart';

class DdexDistributorProfile {
  final String dpid;
  final String name;
  final String protocol;

  const DdexDistributorProfile({
    required this.dpid,
    required this.name,
    required this.protocol,
  });

  factory DdexDistributorProfile.fromJson(Map<String, dynamic> json) {
    return DdexDistributorProfile(
      dpid: (json['dpid'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      protocol: (json['protocol'] ?? '').toString(),
    );
  }
}

class DdexTrackStreamSet {
  final String aac128Url;
  final String opus128Url;
  final String aac320Url;
  final String opus320Url;

  const DdexTrackStreamSet({
    required this.aac128Url,
    required this.opus128Url,
    required this.aac320Url,
    required this.opus320Url,
  });

  factory DdexTrackStreamSet.fromJson(Map<String, dynamic> json) {
    String extractUrl(dynamic entry) {
      if (entry is Map) return (entry['url'] ?? '').toString();
      return '';
    }

    return DdexTrackStreamSet(
      aac128Url: extractUrl(json['aac128']),
      opus128Url: extractUrl(json['opus128']),
      aac320Url: extractUrl(json['aac320']),
      opus320Url: extractUrl(json['opus320']),
    );
  }
}

class DdexIngestedTrack {
  final String isrc;
  final String upc;
  final String distributorName;
  final String title;
  final String displayArtist;
  final List<String> primaryArtists;
  final List<String> featuredArtists;
  final String genre;
  final int durationSeconds;
  final bool explicit;
  final bool onDemandStream;
  final bool conditionalDownload;
  final String? releaseStartDate;
  final String status;
  final DdexTrackStreamSet streams;

  const DdexIngestedTrack({
    required this.isrc,
    required this.upc,
    required this.distributorName,
    required this.title,
    required this.displayArtist,
    required this.primaryArtists,
    required this.featuredArtists,
    required this.genre,
    required this.durationSeconds,
    required this.explicit,
    required this.onDemandStream,
    required this.conditionalDownload,
    required this.releaseStartDate,
    required this.status,
    required this.streams,
  });

  factory DdexIngestedTrack.fromJson(Map<String, dynamic> json) {
    List<String> toStringList(dynamic raw) {
      if (raw is List) return raw.map((e) => e.toString()).toList();
      return const [];
    }

    final streamsRaw = json['streams'];
    return DdexIngestedTrack(
      isrc: (json['isrc'] ?? '').toString(),
      upc: (json['upc'] ?? '').toString(),
      distributorName: (json['distributorName'] ?? 'DDEX Distributor').toString(),
      title: (json['title'] ?? 'Untitled').toString(),
      displayArtist: (json['displayArtist'] ?? 'Dunda Artist').toString(),
      primaryArtists: toStringList(json['primaryArtists']),
      featuredArtists: toStringList(json['featuredArtists']),
      genre: (json['genre'] ?? 'Afrobeats').toString(),
      durationSeconds: int.tryParse((json['durationSeconds'] ?? '210').toString()) ?? 210,
      explicit: json['explicit'] == true,
      onDemandStream: json['onDemandStream'] != false,
      conditionalDownload: json['conditionalDownload'] == true,
      releaseStartDate: json['releaseStartDate']?.toString(),
      status: (json['status'] ?? 'LIVE').toString(),
      streams: DdexTrackStreamSet.fromJson(
        streamsRaw is Map ? Map<String, dynamic>.from(streamsRaw) : const {},
      ),
    );
  }
}

/// Client for the dedicated `dunda-ddex-distributor` Cloudflare Worker
/// (`https://dunda-ddex-distributor.support-dunda.workers.dev`) that receives
/// DDEX ERN deliveries from all music distributors (DistroKid, TuneCore,
/// Believe, ONErpm, CD Baby, The Orchard, FUGA, Symphonic, EMPIRE, Ditto, AWAL).
class DdexDistributorService {
  static const String defaultBaseUrl = String.fromEnvironment(
    'DUNDA_DDEX_WORKER_URL',
    defaultValue: 'https://dunda-ddex-distributor.support-dunda.workers.dev',
  );

  static const String defaultDsrBaseUrl = String.fromEnvironment(
    'DUNDA_DSR_WORKER_URL',
    defaultValue: 'https://dunda-dsr-reporter.support-dunda.workers.dev',
  );

  static final DdexDistributorService instance = DdexDistributorService();

  final String baseUrl;
  final String dsrBaseUrl;
  final Duration timeout;
  final Future<String> Function(Uri uri, Duration timeout) _httpGet;
  final Future<String> Function(
    Uri uri,
    Map<String, dynamic> body,
    Duration timeout, {
    Map<String, String> headers,
  }) _httpPost;

  DdexDistributorService({
    this.baseUrl = defaultBaseUrl,
    this.dsrBaseUrl = defaultDsrBaseUrl,
    this.timeout = const Duration(seconds: 12),
    Future<String> Function(Uri uri, Duration timeout)? httpGet,
    Future<String> Function(
      Uri uri,
      Map<String, dynamic> body,
      Duration timeout, {
      Map<String, String> headers,
    })?
        httpPost,
  })  : _httpGet = httpGet ?? ((uri, timeout) => httpGetText(uri, timeout)),
        _httpPost = httpPost ?? httpPostJson;

  Uri _uri(String path, [Map<String, String>? query]) {
    final cleanBase = baseUrl.replaceAll(RegExp(r'/+$'), '');
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$cleanBase$cleanPath').replace(queryParameters: query);
  }

  Uri _dsrUri(String path, [Map<String, String>? query]) {
    final cleanBase = dsrBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$cleanBase$cleanPath').replace(queryParameters: query);
  }

  /// Reports a playback stream event to the dedicated `dunda-dsr-reporter` Worker.
  /// Streams with [durationSeconds] >= 30 are counted as validated royalty-bearing
  /// streams for the monthly DDEX DSR flat-file report (`/outgoing/{senderDpid}/reports/`).
  Future<Map<String, dynamic>> reportStreamUsage({
    required String isrc,
    required String upc,
    required String senderDpid,
    required String distributorName,
    required String title,
    required String displayArtist,
    required int durationSeconds,
    String territory = 'ZM',
  }) async {
    final raw = await _httpPost(
      _dsrUri('/dsr/stream-event'),
      {
        'isrc': isrc,
        'upc': upc,
        'senderDpid': senderDpid,
        'distributorName': distributorName,
        'title': title,
        'displayArtist': displayArtist,
        'territory': territory,
        'durationSeconds': durationSeconds,
      },
      timeout,
    );
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<List<DdexDistributorProfile>> fetchSupportedDistributors() async {
    final raw = await _httpGet(_uri('/ddex/distributors'), timeout);
    final decoded = jsonDecode(raw);
    if (decoded is Map && decoded['distributors'] is List) {
      return (decoded['distributors'] as List)
          .whereType<Map>()
          .map((m) => DdexDistributorProfile.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }
    return const [];
  }

  Future<Map<String, dynamic>> ingestDdexXml(String xmlString) async {
    final raw = await _httpPost(
      _uri('/ddex/ingest'),
      {'xml': xmlString},
      timeout,
    );
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<List<DdexIngestedTrack>> fetchCatalogTracks({
    String? upc,
    String? isrc,
    String? distributor,
  }) async {
    final query = <String, String>{
      if (upc != null && upc.trim().isNotEmpty) 'upc': upc.trim(),
      if (isrc != null && isrc.trim().isNotEmpty) 'isrc': isrc.trim(),
      if (distributor != null && distributor.trim().isNotEmpty)
        'distributor': distributor.trim(),
    };
    final raw = await _httpGet(
      _uri('/ddex/catalog', query.isEmpty ? null : query),
      timeout,
    );
    final decoded = jsonDecode(raw);
    if (decoded is Map) {
      if (decoded['tracks'] is List) {
        return (decoded['tracks'] as List)
            .whereType<Map>()
            .map((m) => DdexIngestedTrack.fromJson(Map<String, dynamic>.from(m)))
            .where((t) => t.status != 'PURGED' && t.onDemandStream)
            .toList();
      }
      if (decoded['track'] is Map) {
        final single = DdexIngestedTrack.fromJson(
          Map<String, dynamic>.from(decoded['track'] as Map),
        );
        return single.status != 'PURGED' && single.onDemandStream
            ? [single]
            : const [];
      }
    }
    return const [];
  }
}
