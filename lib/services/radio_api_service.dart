import 'dart:async';
import 'dart:convert';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'media_notification_service.dart';
import 'radio_http_client.dart';

/// Model representing a radio station returned by the Cloudflare Worker `/radio` endpoint.
class RadioStationModel {
  final String id;
  final String name;
  final String frequency;
  final String subtitle;
  final String imageUrl;
  final String streamUrl;
  final String category;
  final List<String>? _categories;
  final double rating;
  final bool isFeatured;
  final bool disabled;
  final DateTime? createdAt;

  List<String> get categories {
    final cats = _categories;
    return (cats != null && cats.isNotEmpty) ? cats : <String>[category];
  }

  const RadioStationModel({
    required this.id,
    required this.name,
    required this.frequency,
    required this.subtitle,
    required this.imageUrl,
    required this.streamUrl,
    this.category = 'Live',
    List<String>? categories,
    this.rating = 0.0,
    this.isFeatured = false,
    this.disabled = false,
    this.createdAt,
  }) : _categories = categories;

  static bool _parseBool(dynamic value, {bool defaultValue = false}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true' ||
          lower == '1' ||
          lower == 'yes' ||
          lower == 'active') {
        return true;
      }
      if (lower == 'false' ||
          lower == '0' ||
          lower == 'no' ||
          lower == 'inactive' ||
          lower == 'disabled') {
        return false;
      }
    }
    return defaultValue;
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim()) ?? 0.0;
    return 0.0;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is int) {
      return value > 100000000000
          ? DateTime.fromMillisecondsSinceEpoch(value)
          : DateTime.fromMillisecondsSinceEpoch(value * 1000);
    }
    final str = value.toString().trim();
    if (str.isEmpty) return null;
    final numeric = int.tryParse(str);
    if (numeric != null) {
      return numeric > 100000000000
          ? DateTime.fromMillisecondsSinceEpoch(numeric)
          : DateTime.fromMillisecondsSinceEpoch(numeric * 1000);
    }
    return DateTime.tryParse(str);
  }

  static String _cleanText(dynamic value) {
    if (value == null) return '';
    return value.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _firstNonEmpty(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final cleaned = _cleanText(json[key]);
      if (cleaned.isNotEmpty && cleaned.toLowerCase() != 'null') {
        return cleaned;
      }
    }
    return '';
  }

  static String _normalizeCategoryLabel(String raw) {
    final cleaned = _cleanText(raw);
    if (cleaned.isEmpty) return '';
    if (cleaned == cleaned.toLowerCase()) {
      return cleaned
          .split(' ')
          .where((w) => w.isNotEmpty)
          .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
          .join(' ');
    }
    return cleaned;
  }

  static List<String> _parseCategoriesList(Map<String, dynamic> json) {
    final result = <String>[];
    final seenLower = <String>{};

    void addCategory(String candidate, {bool skipFrequencyTokens = false, int? maxAdd}) {
      for (final part in candidate.split(',')) {
        if (maxAdd != null && result.length >= maxAdd) break;
        final cleaned = _normalizeCategoryLabel(part);
        if (cleaned.isEmpty) continue;
        if (skipFrequencyTokens &&
            RegExp(r'^\d+(?:\.\d+)?\s*(?:fm|am|khz|mhz)$', caseSensitive: false)
                .hasMatch(cleaned)) {
          continue;
        }
        final lower = cleaned.toLowerCase();
        if (seenLower.add(lower)) {
          result.add(cleaned);
        }
      }
    }

    final primary = json['category'] ??
        json['categoryName'] ??
        json['category_name'] ??
        json['section'] ??
        json['type'] ??
        json['genre'];
    if (primary != null) {
      addCategory(primary.toString());
    }

    for (final key in const ['categories', 'genres']) {
      final raw = json[key];
      if (raw is List) {
        for (final item in raw) {
          if (item is Map) {
            final label = item['name'] ?? item['title'] ?? item['label'];
            if (label != null) addCategory(label.toString());
          } else if (item != null) {
            addCategory(item.toString());
          }
        }
      } else if (raw is String && raw.trim().isNotEmpty) {
        addCategory(raw);
      }
    }

    // Fallback to Radio-Browser `tags` only when explicit category/categories/genres
    // were omitted, capping to 3 clean tags so dense tag rows stay readable.
    if (result.isEmpty) {
      final rawTags = json['tags'];
      if (rawTags is List) {
        for (final item in rawTags) {
          if (result.length >= 3) break;
          if (item != null) {
            addCategory(item.toString(), skipFrequencyTokens: true, maxAdd: 3);
          }
        }
      } else if (rawTags is String && rawTags.trim().isNotEmpty) {
        addCategory(rawTags, skipFrequencyTokens: true, maxAdd: 3);
      }
    }

    if (result.isEmpty) result.add('Live');
    return List<String>.unmodifiable(result);
  }

  factory RadioStationModel.fromJson(
    Map<String, dynamic> json,
    int index, {
    String baseUrl = RadioApiService.defaultBaseUrl,
  }) {
    final rawName = _firstNonEmpty(
      json,
      const ['name', 'title', 'station_name', 'stationName'],
    );
    final rawImageRaw = _firstNonEmpty(
      json,
      const [
        'logoUrl',
        'logo_url',
        'imageUrl',
        'image_url',
        'favicon',
        'image',
        'logo',
        'cover',
        'artwork',
      ],
    );
    String rawImage = '';
    if (rawImageRaw.startsWith('http://localhost:') ||
        rawImageRaw.startsWith('http://127.0.0.1:')) {
      final parsedUri = Uri.tryParse(rawImageRaw);
      if (parsedUri != null && parsedUri.path.isNotEmpty) {
        rawImage = parsedUri.path.startsWith('/')
            ? parsedUri.path.substring(1)
            : parsedUri.path;
      }
    } else if (rawImageRaw.startsWith('/')) {
      rawImage = '$baseUrl$rawImageRaw';
    } else if (rawImageRaw.isNotEmpty) {
      rawImage = rawImageRaw;
    }

    final rawStream = _firstNonEmpty(
      json,
      const [
        'streamUrl',
        'stream_url',
        'url_resolved',
        'resolvedUrl',
        'url',
        'stream',
      ],
    );
    final parsedCategories = _parseCategoriesList(json);
    final rawCategory = parsedCategories.first;
    final rawFreq = _firstNonEmpty(json, const ['frequency', 'freq', 'fm']);
    final explicitSubtitle = _firstNonEmpty(
      json,
      const ['subtitle', 'tagline', 'description', 'genre'],
    );
    final rawLang = _firstNonEmpty(json, const ['language', 'lang']);
    final rawCountry = _firstNonEmpty(json, const ['country', 'countrycode']);
    final metaDetail = rawLang.isNotEmpty ? rawLang : rawCountry;
    final rawSubtitle = explicitSubtitle.isNotEmpty
        ? explicitSubtitle
        : (metaDetail.isNotEmpty && rawCategory.isNotEmpty
            ? '$rawCategory • $metaDetail'
            : rawCategory);

    final explicitDisabled =
        _parseBool(json['disabled'] ?? json['isDisabled'], defaultValue: false);
    final explicitEnabled = json.containsKey('enabled')
        ? _parseBool(json['enabled'], defaultValue: true)
        : true;
    final explicitCheckOk = json.containsKey('lastcheckok')
        ? _parseBool(json['lastcheckok'], defaultValue: true)
        : true;
    final statusLower = _cleanText(json['status']).toLowerCase();
    final explicitActive = json.containsKey('isActive')
        ? _parseBool(json['isActive'], defaultValue: true)
        : (statusLower != 'disabled' && statusLower != 'inactive');

    final id = _firstNonEmpty(
      json,
      const [
        'id',
        'document ID',
        'documentId',
        'stationuuid',
        '_id',
        'uuid',
        'changeuuid',
      ],
    );

    return RadioStationModel(
      id: id.isEmpty ? 'station_$index' : id,
      name: rawName.isEmpty ? 'FM Station' : rawName,
      frequency: rawFreq.isEmpty
          ? (rawCategory.isNotEmpty ? rawCategory : 'Live FM')
          : rawFreq,
      subtitle: rawSubtitle.isEmpty ? 'Live Broadcast' : rawSubtitle,
      imageUrl: rawImage,
      streamUrl: rawStream,
      category: rawCategory,
      categories: parsedCategories,
      rating: _parseDouble(json['rating']),
      isFeatured: _parseBool(json['featured'] ?? json['isFeatured']),
      disabled: explicitDisabled ||
          !explicitEnabled ||
          !explicitActive ||
          !explicitCheckOk,
      createdAt: _parseDateTime(
        json['createdAt'] ??
            json['created_at'] ??
            json['addedAt'] ??
            json['added_at'] ??
            json['updatedAt'] ??
            json['updated_at'] ??
            json['lastchangetime_iso8601'] ??
            json['lastchangetime'] ??
            json['clicktimestamp_iso8601'],
      ),
    );
  }
}

/// Service that consumes only the Radio feature (`/radio` and HLS `/proxy`)
/// from the Cloudflare Worker, using Stale-While-Revalidate (SWR) caching.
class RadioApiService {
  /// Replace with your deployed Cloudflare Worker URL if different.
  static const String defaultBaseUrl =
      'https://onani-api-v2.kakindamwaanga.workers.dev';
  static const Duration cacheTtl = Duration(hours: 1);

  static const List<String> _radioWrapperKeys = [
    'radio-stations',
    'RADIO_STATIONS',
    'radio_stations',
    'radioStations',
    'stations',
    'data',
    'items',
    'results',
    'result',
    'records',
  ];

  static const List<String> _categoryWrapperKeys = [
    'categories',
    'RADIO_CATEGORIES',
    'radio_categories',
    'radioCategories',
    'genres',
  ];

  static List<RadioStationModel> _cachedStations = const [];
  static List<String> _cachedCategories = const [];
  static DateTime? _lastFetchedAt;
  static String? _lastError;

  final String baseUrl;

  const RadioApiService({this.baseUrl = defaultBaseUrl});

  /// Clears in-memory SWR cache (useful for tests or manual hard refresh).
  static void clearCache() {
    _cachedStations = const [];
    _cachedCategories = const [];
    _lastFetchedAt = null;
    _lastError = null;
  }

  /// Seeds in-memory SWR cache.
  static void saveCachedStations(
    List<RadioStationModel> stations, {
    List<String>? categories,
  }) {
    _cachedStations = List<RadioStationModel>.unmodifiable(stations);
    if (categories != null) {
      _cachedCategories = List<String>.unmodifiable(categories);
    }
    _lastFetchedAt = DateTime.now();
    _lastError = null;
  }

  static List<RadioStationModel> get cachedStations => _cachedStations;
  static List<String> get cachedCategories => _cachedCategories;
  static String? get lastError => _lastError;

  static bool get isCacheFresh {
    if (_cachedStations.isEmpty || _lastFetchedAt == null) return false;
    return DateTime.now().difference(_lastFetchedAt!) < cacheTtl;
  }

  /// Combines explicit DB categories and station-derived categories into a
  /// deduplicated ordered list (excluding `'All'`).
  static List<String> allCategoriesFor(
    List<RadioStationModel> stations, {
    List<String> extraCategories = const [],
  }) {
    final result = <String>[];
    final seenLower = <String>{};

    void addCat(String raw) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return;
      final lower = trimmed.toLowerCase();
      if (lower == 'all') return;
      if (seenLower.add(lower)) {
        result.add(trimmed);
      }
    }

    for (final c in _cachedCategories) {
      addCat(c);
    }
    for (final c in extraCategories) {
      addCat(c);
    }
    for (final s in stations) {
      for (final c in s.categories) {
        addCat(c);
      }
    }
    result.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return result;
  }

  /// Returns stations ordered so recently added DB records (by `createdAt` desc,
  /// or newest items if timestamps are omitted) appear first.
  static List<RadioStationModel> recentlyAddedFor(
    List<RadioStationModel> stations,
  ) {
    if (stations.isEmpty) return const [];
    final hasTimestamps = stations.any((s) => s.createdAt != null);
    if (hasTimestamps) {
      final sorted = List<RadioStationModel>.from(stations)
        ..sort((a, b) {
          final da = a.createdAt;
          final db = b.createdAt;
          if (da != null && db != null) return db.compareTo(da);
          if (db != null) return 1;
          if (da != null) return -1;
          return 0;
        });
      return sorted;
    }
    return stations.reversed.toList();
  }

  /// SWR stream: immediately yields cached stations if available (even if stale),
  /// then fetches fresh stations from `GET /radio` in the background.
  Stream<List<RadioStationModel>> watchStations({
    Duration timeout = const Duration(seconds: 15),
    bool forceRefresh = false,
  }) async* {
    if (_cachedStations.isNotEmpty) {
      yield _cachedStations;
    }

    try {
      final fresh = await fetchStations(
        timeout: timeout,
        forceRefresh: forceRefresh,
      );
      if (fresh.isNotEmpty) {
        yield fresh;
      }
    } catch (_) {
      // Keep cached values on network error.
    }
  }

  /// Fetches enabled radio stations (and any DB category list) from `GET /radio`.
  /// Uses a cache-busting query parameter when [forceRefresh] is true so
  /// newly added stations/categories in Cloudflare appear immediately.
  Future<List<RadioStationModel>> fetchStations({
    Duration timeout = const Duration(seconds: 15),
    bool forceRefresh = false,
  }) async {
    try {
      final bust =
          forceRefresh ? '?_t=${DateTime.now().millisecondsSinceEpoch}' : '';
      final uri = Uri.parse('$baseUrl/radio$bust');
      final body = await httpGetText(uri, timeout);
      final parsed = parseStations(body, baseUrl: baseUrl);
      final explicitCats = parseCategories(body);

      // Optional category discovery endpoint on the worker if defined.
      List<String> extraCats = explicitCats;
      if (extraCats.isEmpty) {
        try {
          final catBody = await httpGetText(
            Uri.parse('$baseUrl/radio/categories$bust'),
            const Duration(seconds: 4),
          );
          extraCats = parseCategories(catBody);
        } catch (_) {
          // Optional endpoint; ignore when only /radio is exposed.
        }
      }

      if (parsed.isNotEmpty || extraCats.isNotEmpty) {
        saveCachedStations(parsed, categories: extraCats);
      } else {
        _lastError = null;
      }
      return parsed;
    } catch (e) {
      _lastError = e.toString();
      return const [];
    }
  }

  static dynamic _decodeJsonResilient(String rawJson) {
    try {
      return jsonDecode(rawJson);
    } on FormatException {
      final sanitized = rawJson
          .replaceAll(RegExp(r'[\x00-\x1F]+'), ' ')
          .replaceAll(RegExp(r':\s*True\b'), ':true')
          .replaceAll(RegExp(r':\s*False\b'), ':false')
          .replaceAll(RegExp(r':\s*None\b'), ':null')
          .replaceAllMapped(
            RegExp(r'\}\s*,\s*"([^"]+)"\s*:'),
            (m) => '},{"${m[1]}":',
          )
          .replaceAllMapped(RegExp(r',\s*([}\]])'), (m) => m[1]!);
      return jsonDecode(sanitized);
    }
  }

  /// Parses raw category lists from `/radio` or `/radio/categories` payloads.
  static List<String> parseCategories(String rawJson) {
    if (rawJson.trim().isEmpty) return const [];
    try {
      final dynamic decoded = _decodeJsonResilient(rawJson);
      List<dynamic>? rawList;
      if (decoded is List &&
          decoded.isNotEmpty &&
          decoded.every((e) =>
              e is String ||
              (e is Map &&
                  !e.containsKey('streamUrl') &&
                  !e.containsKey('url') &&
                  !e.containsKey('url_resolved')))) {
        rawList = decoded;
      } else if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);
        for (final key in _categoryWrapperKeys) {
          if (map[key] is List) {
            rawList = map[key] as List;
            break;
          }
        }
        if (rawList == null && map['data'] is Map) {
          final nested = Map<String, dynamic>.from(map['data'] as Map);
          for (final key in _categoryWrapperKeys) {
            if (nested[key] is List) {
              rawList = nested[key] as List;
              break;
            }
          }
        }
      }
      if (rawList == null) return const [];

      final cats = <String>[];
      final seenLower = <String>{};
      for (final item in rawList) {
        String? candidate;
        if (item is String) {
          candidate = RadioStationModel._normalizeCategoryLabel(item);
        } else if (item is Map) {
          if (RadioStationModel._parseBool(item['disabled'],
              defaultValue: false)) {
            continue;
          }
          final raw = item['name'] ??
              item['title'] ??
              item['label'] ??
              item['category'];
          candidate = raw != null
              ? RadioStationModel._normalizeCategoryLabel(raw.toString())
              : null;
        }
        if (candidate != null &&
            candidate.isNotEmpty &&
            candidate.toLowerCase() != 'all' &&
            seenLower.add(candidate.toLowerCase())) {
          cats.add(candidate);
        }
      }
      return cats;
    } catch (_) {
      return const [];
    }
  }

  /// Parses raw JSON returned by the worker's `GET /radio` route, supporting
  /// top-level arrays, wrapped objects (`radio-stations`, `RADIO_STATIONS`,
  /// `stations`, `data`, `results`, etc.), and filtering out disabled items.
  static List<RadioStationModel> parseStations(
    String rawJson, {
    String baseUrl = defaultBaseUrl,
  }) {
    if (rawJson.trim().isEmpty) return const [];
    try {
      final dynamic decoded = _decodeJsonResilient(rawJson);
      List<dynamic>? rawList;

      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map) {
        final map = Map<String, dynamic>.from(decoded);
        for (final key in _radioWrapperKeys) {
          final candidate = map[key];
          if (candidate is List) {
            rawList = candidate;
            break;
          } else if (candidate is Map) {
            final nested = Map<String, dynamic>.from(candidate);
            for (final innerKey in _radioWrapperKeys) {
              if (nested[innerKey] is List) {
                rawList = nested[innerKey] as List;
                break;
              }
            }
            if (rawList != null) break;
          }
        }
      }

      if (rawList == null) return const [];

      final stations = <RadioStationModel>[];
      for (var i = 0; i < rawList.length; i++) {
        final entry = rawList[i];
        if (entry is Map) {
          final map = Map<String, dynamic>.from(entry);
          final station = RadioStationModel.fromJson(map, i, baseUrl: baseUrl);
          if (!station.disabled) {
            stations.add(station);
          }
        }
      }
      return stations;
    } catch (_) {
      return const [];
    }
  }

  /// Resolves `.m3u8` HLS stream URLs through the worker's `/proxy?url=...` route.
  String resolveStreamUrl(String rawStreamUrl) {
    final trimmed = rawStreamUrl.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.toLowerCase().contains('.m3u8') &&
        !trimmed.startsWith('$baseUrl/proxy')) {
      return '$baseUrl/proxy?url=${Uri.encodeComponent(trimmed)}';
    }
    return trimmed;
  }

  /// Wraps any stream URL through the worker's `/proxy?url=...` route as a
  /// reliable HTTPS fallback when direct mobile connections fail.
  String buildProxyUrl(String rawStreamUrl) {
    final trimmed = rawStreamUrl.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('$baseUrl/proxy')) return trimmed;
    return '$baseUrl/proxy?url=${Uri.encodeComponent(trimmed)}';
  }
}

/// Shared in-memory favorites state for radio stations (mirrors `RadioFavoritesNotifier`).
class RadioFavoritesController extends ChangeNotifier {
  RadioFavoritesController._();
  static final RadioFavoritesController instance = RadioFavoritesController._();

  final List<RadioStationModel> _favorites = [];

  List<RadioStationModel> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(String stationId) => _favorites.any((s) => s.id == stationId);

  void toggle(RadioStationModel station) {
    if (isFavorite(station.id)) {
      _favorites.removeWhere((s) => s.id == station.id);
    } else {
      _favorites.add(station);
    }
    notifyListeners();
  }

  void clear() {
    _favorites.clear();
    notifyListeners();
  }
}

/// Immutable playback state for live radio (mirrors `RadioAudioState`).
class RadioAudioState {
  final RadioStationModel? currentStation;
  final bool isPlaying;
  final bool isLoading;
  final bool isError;
  final String? errorMessage;
  final List<RadioStationModel> playlist;

  const RadioAudioState({
    this.currentStation,
    this.isPlaying = false,
    this.isLoading = false,
    this.isError = false,
    this.errorMessage,
    this.playlist = const [],
  });

  RadioAudioState copyWith({
    RadioStationModel? currentStation,
    bool? isPlaying,
    bool? isLoading,
    bool? isError,
    String? errorMessage,
    bool clearError = false,
    List<RadioStationModel>? playlist,
  }) {
    return RadioAudioState(
      currentStation: currentStation ?? this.currentStation,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      playlist: playlist ?? this.playlist,
    );
  }
}

/// Shared radio playback controller (mirrors `RadioAudioNotifier`) managing
/// `just_audio` `AudioPlayer` streaming, playlist cycling (`playNext`/`playPrevious`),
/// volume, and HLS `/proxy` resolution.
class RadioAudioController extends ChangeNotifier {
  RadioAudioController._() {
    RadioFavoritesController.instance.addListener(_syncRadioMediaNotification);
  }
  static final RadioAudioController instance = RadioAudioController._();

  void _syncRadioMediaNotification() {
    final station = _state.currentStation;
    if (station == null) {
      if (DundaMediaNotificationService.instance.current?.kind ==
          DundaMediaKind.radio) {
        DundaMediaNotificationService.instance.clear();
      }
      return;
    }
    DundaMediaNotificationService.instance.showOrUpdate(
      DundaMediaNotificationState(
        kind: DundaMediaKind.radio,
        id: station.id,
        title: station.name,
        subtitle: '${station.category} • ${station.frequency}',
        collectionLabel: 'Dunda Radio',
        artworkUrl: station.imageUrl,
        isPlaying: _state.isPlaying,
        isBuffering: _state.isLoading,
        isLive: true,
        isFavorite: RadioFavoritesController.instance.isFavorite(station.id),
      ),
      onPlay: () => unawaited(resume()),
      onPause: () => unawaited(pause()),
      onNext: () => unawaited(playNext()),
      onPrevious: () => unawaited(playPrevious()),
      onStop: () => unawaited(stop()),
      onToggleFavorite: () => RadioFavoritesController.instance.toggle(station),
    );
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    _syncRadioMediaNotification();
  }

  static const String _radioUserAgent =
      'Mozilla/5.0 (Linux; Android 14) DundaRadio/1.0';
  static const Duration _streamConnectTimeout = Duration(seconds: 12);

  final RadioApiService _apiService = const RadioApiService();
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<PlaybackEvent>? _playbackEventSub;
  RadioAudioState _state = const RadioAudioState();
  double _volume = 0.8;
  bool _audioSessionConfigured = false;
  bool _isTryingCandidates = false;
  int _playRequestId = 0;
  int _liveReconnectCount = 0;

  RadioAudioState get state => _state;
  double get volume => _volume;
  int get liveReconnectCount => _liveReconnectCount;

  Future<void> _configureAudioSession() async {
    if (_audioSessionConfigured || kIsWeb || isFlutterTestEnv) return;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      _audioSessionConfigured = true;
    } catch (e) {
      debugPrint('Radio AudioSession configure warning: $e');
    }
  }

  AudioPlayer? _ensurePlayer() {
    if (_player != null) return _player;
    if (isFlutterTestEnv) {
      return null;
    }
    final player = AudioPlayer(
      userAgent: _radioUserAgent,
      useProxyForRequestHeaders: false,
      handleAudioSessionActivation: true,
      androidApplyAudioAttributes: true,
      audioLoadConfiguration: const AudioLoadConfiguration(
        androidLoadControl: AndroidLoadControl(
          minBufferDuration: Duration(seconds: 2),
          maxBufferDuration: Duration(seconds: 8),
          bufferForPlaybackDuration: Duration(milliseconds: 800),
          bufferForPlaybackAfterRebufferDuration: Duration(seconds: 2),
        ),
      ),
    );
    _playerStateSub = player.playerStateStream.listen((playerState) {
      if (_state.currentStation == null) return;
      final isPlaying = playerState.playing;
      final processing = playerState.processingState;

      if (_isTryingCandidates) {
        return;
      }

      if (processing == ProcessingState.ready) {
        _state = _state.copyWith(
          isPlaying: isPlaying,
          isLoading: false,
          isError: false,
          clearError: true,
        );
        notifyListeners();
        return;
      }

      if (processing == ProcessingState.loading ||
          (processing == ProcessingState.buffering && !isPlaying)) {
        _state = _state.copyWith(
          isPlaying: isPlaying,
          isLoading: true,
        );
        notifyListeners();
        return;
      }

      if (processing == ProcessingState.completed) {
        _state = _state.copyWith(
          isPlaying: false,
          isLoading: false,
        );
        notifyListeners();
      }
    });
    _playbackEventSub = player.playbackEventStream.listen(
      (_) {},
      onError: (Object error, StackTrace _) {
        final msg = error.toString();
        if (_isTryingCandidates ||
            error is PlayerInterruptedException ||
            msg.contains('Connection aborted') ||
            msg.contains('10000000')) {
          return;
        }
        debugPrint('Radio Stream Event Error: $error');
        if (_state.currentStation != null) {
          _state = _state.copyWith(
            isLoading: false,
            isPlaying: false,
            isError: true,
            errorMessage: 'Stream connection lost. Tap to retry.',
          );
          notifyListeners();
        }
      },
    );
    _player = player;
    return player;
  }

  String resolvePlaybackUrl(RadioStationModel station) {
    return _apiService.resolveStreamUrl(station.streamUrl);
  }

  /// Builds an ordered list of stream URL candidates for mobile playback:
  /// 1) Primary resolved URL (proxied for `.m3u8`, direct otherwise)
  /// 2) HTTPS upgrade if the original URL is cleartext `http://`
  /// 3) Cloudflare Worker `/proxy?url=...` HTTPS fallback
  List<String> buildCandidateStreamUrls(String rawStreamUrl) {
    final trimmed = rawStreamUrl.trim();
    if (trimmed.isEmpty) return const [];

    final candidates = <String>[];
    void addUnique(String url) {
      if (url.isNotEmpty && !candidates.contains(url)) {
        candidates.add(url);
      }
    }

    addUnique(_apiService.resolveStreamUrl(trimmed));
    if (trimmed.toLowerCase().startsWith('http://')) {
      addUnique('https://${trimmed.substring(7)}');
    }
    addUnique(_apiService.buildProxyUrl(trimmed));
    return candidates;
  }

  AudioSource _buildAudioSource(String url, {required bool isHls}) {
    final uri = Uri.parse(url);
    if (isHls || url.toLowerCase().contains('.m3u8')) {
      return HlsAudioSource(uri);
    }
    return ProgressiveAudioSource(uri);
  }

  Future<void> play(
    RadioStationModel station,
    List<RadioStationModel> playlist, {
    bool forceReconnectLive = false,
  }) async {
    if (!forceReconnectLive &&
        _state.currentStation?.id == station.id &&
        (_state.isPlaying || _state.isLoading) &&
        !_state.isError) {
      _state = _state.copyWith(playlist: playlist);
      notifyListeners();
      return;
    }

    final requestId = ++_playRequestId;

    _state = _state.copyWith(
      currentStation: station,
      playlist: playlist,
      isLoading: true,
      isPlaying: false,
      isError: false,
      clearError: true,
    );
    notifyListeners();

    final playbackUrl = resolvePlaybackUrl(station);
    if (playbackUrl.isEmpty) {
      _state = _state.copyWith(
        isLoading: false,
        isPlaying: false,
        isError: true,
        errorMessage: 'No stream URL configured for ${station.name}.',
      );
      notifyListeners();
      return;
    }

    if (kIsWeb) {
      webAudioPlay(
        playbackUrl,
        _volume,
        onPlaying: () {
          if (requestId != _playRequestId ||
              _state.currentStation?.id != station.id) {
            return;
          }
          _state = _state.copyWith(
            isLoading: false,
            isPlaying: true,
            isError: false,
            clearError: true,
          );
          notifyListeners();
        },
        onWaiting: () {
          if (requestId != _playRequestId ||
              _state.currentStation?.id != station.id) {
            return;
          }
          _state = _state.copyWith(isLoading: true);
          notifyListeners();
        },
        onError: (message) {
          if (requestId != _playRequestId ||
              _state.currentStation?.id != station.id) {
            return;
          }
          _state = _state.copyWith(
            isLoading: false,
            isPlaying: false,
            isError: true,
            errorMessage: message,
          );
          notifyListeners();
        },
      );
      return;
    }

    if (isFlutterTestEnv) {
      _state = _state.copyWith(
        isLoading: false,
        isPlaying: true,
        isError: false,
        clearError: true,
      );
      notifyListeners();
      return;
    }

    AudioPlayer? player;
    try {
      await _configureAudioSession();
      player = _ensurePlayer();
    } on MissingPluginException catch (e) {
      debugPrint('Radio MissingPluginException: $e');
      if (requestId == _playRequestId) {
        _state = _state.copyWith(
          isLoading: false,
          isPlaying: false,
          isError: true,
          errorMessage: 'Audio engine not ready. Please restart the app.',
        );
        notifyListeners();
      }
      return;
    } catch (e) {
      debugPrint('Radio AudioPlayer Init Error: $e');
      if (requestId == _playRequestId) {
        _state = _state.copyWith(
          isLoading: false,
          isPlaying: false,
          isError: true,
          errorMessage: 'Audio player could not start. Tap to retry.',
        );
        notifyListeners();
      }
      return;
    }

    if (player == null) return;

    final candidates = buildCandidateStreamUrls(station.streamUrl);
    final isHls = station.streamUrl.toLowerCase().contains('.m3u8');
    Object? lastError;
    var loaded = false;

    _isTryingCandidates = true;
    try {
      try {
        await player.stop();
      } catch (_) {}

      for (final candidateUrl in candidates) {
        if (requestId != _playRequestId) return;
        try {
          final source = _buildAudioSource(candidateUrl, isHls: isHls);
          await player
              .setAudioSource(source, preload: true)
              .timeout(_streamConnectTimeout);
          loaded = true;
          break;
        } on PlayerInterruptedException {
          if (requestId != _playRequestId) return;
          lastError = 'Connection interrupted';
        } catch (e) {
          lastError = e;
          debugPrint('Radio candidate failed ($candidateUrl): $e');
          try {
            await player.stop();
          } catch (_) {}
        }
      }
    } finally {
      if (requestId == _playRequestId) {
        _isTryingCandidates = false;
      }
    }

    if (requestId != _playRequestId) return;

    if (!loaded) {
      debugPrint('Radio Playback Error (${station.name}): $lastError');
      _state = _state.copyWith(
        isLoading: false,
        isPlaying: false,
        isError: true,
        errorMessage:
            'Stream offline or unreachable for ${station.name}. Tap to retry.',
      );
      notifyListeners();
      return;
    }

    try {
      await player.setVolume(_volume);
      unawaited(
        player.play().catchError((Object e) {
          debugPrint('Radio Play Error: $e');
          if (requestId == _playRequestId &&
              _state.currentStation?.id == station.id) {
            _state = _state.copyWith(
              isLoading: false,
              isPlaying: false,
              isError: true,
              errorMessage: 'Could not play stream for ${station.name}.',
            );
            notifyListeners();
          }
        }),
      );
      _state = _state.copyWith(
        isLoading: false,
        isPlaying: true,
        isError: false,
        clearError: true,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Radio Start Play Error: $e');
      if (requestId == _playRequestId) {
        _state = _state.copyWith(
          isLoading: false,
          isPlaying: false,
          isError: true,
          errorMessage: 'Could not start playback for ${station.name}.',
        );
        notifyListeners();
      }
    }
  }

  /// Pauses live radio by tearing down the active buffer connection while
  /// keeping [RadioAudioState.currentStation] active, so [resume] re-attaches
  /// directly to the live broadcast edge instead of playing stale buffered audio.
  Future<void> pause() async {
    if (_state.currentStation == null) return;
    _playRequestId++;
    _isTryingCandidates = false;

    _state = _state.copyWith(
      isPlaying: false,
      isLoading: false,
      isError: false,
      clearError: true,
    );
    notifyListeners();

    if (kIsWeb) {
      webAudioPause();
      return;
    }
    if (isFlutterTestEnv) return;

    try {
      await _player?.stop();
    } on MissingPluginException {
      // Fallback for headless tests
    }
  }

  /// Resumes a paused live radio station by re-connecting cleanly at the live
  /// feed edge so playback never lags behind the live broadcast.
  Future<void> resume() async {
    final station = _state.currentStation;
    if (station == null) return;
    _liveReconnectCount++;
    await play(station, _state.playlist, forceReconnectLive: true);
  }

  void togglePlayPause() {
    if (_state.currentStation == null) return;
    if (_state.isError) {
      _liveReconnectCount++;
      unawaited(play(_state.currentStation!, _state.playlist, forceReconnectLive: true));
      return;
    }
    if (_state.isPlaying) {
      unawaited(pause());
    } else {
      unawaited(resume());
    }
  }

  void setVolume(double v) {
    _volume = v.clamp(0.0, 1.0);
    if (kIsWeb) {
      webAudioSetVolume(_volume);
      notifyListeners();
      return;
    }
    try {
      _player?.setVolume(_volume);
    } on MissingPluginException {
      // Fallback for headless tests
    }
    notifyListeners();
  }

  Future<void> playNext() async {
    if (_state.playlist.isEmpty || _state.currentStation == null) return;
    final index =
        _state.playlist.indexWhere((s) => s.id == _state.currentStation!.id);
    if (index < 0) return;
    final nextIndex = (index + 1) % _state.playlist.length;
    await play(_state.playlist[nextIndex], _state.playlist);
  }

  Future<void> playPrevious() async {
    if (_state.playlist.isEmpty || _state.currentStation == null) return;
    final index =
        _state.playlist.indexWhere((s) => s.id == _state.currentStation!.id);
    if (index < 0) return;
    final prevIndex =
        (index - 1 + _state.playlist.length) % _state.playlist.length;
    await play(_state.playlist[prevIndex], _state.playlist);
  }

  Future<void> stop() async {
    _playRequestId++;
    _isTryingCandidates = false;
    if (kIsWeb) {
      webAudioStop();
      _state = const RadioAudioState();
      notifyListeners();
      return;
    }
    try {
      await _player?.stop();
    } on MissingPluginException {
      // Fallback for headless tests
    }
    _state = const RadioAudioState();
    notifyListeners();
  }

  @override
  void dispose() {
    _playRequestId++;
    _playerStateSub?.cancel();
    _playbackEventSub?.cancel();
    _player?.dispose();
    super.dispose();
  }
}
