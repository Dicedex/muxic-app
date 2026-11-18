import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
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
  final double rating;
  final bool isFeatured;
  final bool disabled;

  const RadioStationModel({
    required this.id,
    required this.name,
    required this.frequency,
    required this.subtitle,
    required this.imageUrl,
    required this.streamUrl,
    this.category = 'Live',
    this.rating = 0.0,
    this.isFeatured = false,
    this.disabled = false,
  });

  factory RadioStationModel.fromJson(Map<String, dynamic> json, int index) {
    final rawName =
        (json['name'] ?? json['title'] ?? json['station_name'] ?? 'FM Station')
            .toString()
            .trim();
    final rawImageRaw = (json['logoUrl'] ??
            json['imageUrl'] ??
            json['image'] ??
            json['logo'] ??
            json['cover'] ??
            json['artwork'] ??
            '')
        .toString()
        .trim();
    String rawImage = '';
    if (rawImageRaw.startsWith('http://localhost:') ||
        rawImageRaw.startsWith('http://127.0.0.1:')) {
      final parsedUri = Uri.tryParse(rawImageRaw);
      if (parsedUri != null && parsedUri.path.isNotEmpty) {
        rawImage = parsedUri.path.startsWith('/')
            ? parsedUri.path.substring(1)
            : parsedUri.path;
      }
    } else if (rawImageRaw.isNotEmpty) {
      rawImage = rawImageRaw;
    }
    final rawStream = (json['streamUrl'] ??
            json['stream_url'] ??
            json['url'] ??
            json['stream'] ??
            '')
        .toString()
        .trim();
    final rawCategory =
        (json['category'] ?? json['section'] ?? json['type'] ?? 'Live')
            .toString()
            .trim();
    final rawFreq = (json['frequency'] ??
            json['freq'] ??
            json['fm'] ??
            (rawCategory.isNotEmpty ? rawCategory : 'Live FM'))
        .toString()
        .trim();
    final rawSubtitle = (json['subtitle'] ??
            json['tagline'] ??
            json['genre'] ??
            (json['language'] != null && rawCategory.isNotEmpty
                ? '$rawCategory • ${json['language']}'
                : rawCategory))
        .toString()
        .trim();

    return RadioStationModel(
      id: (json['id'] ?? json['document ID'] ?? 'station_$index').toString(),
      name: rawName.isEmpty ? 'FM Station' : rawName,
      frequency: rawFreq.isEmpty ? 'Live FM' : rawFreq,
      subtitle: rawSubtitle.isEmpty ? 'Live Broadcast' : rawSubtitle,
      imageUrl: rawImage,
      streamUrl: rawStream,
      category: rawCategory.isEmpty ? 'Live' : rawCategory,
      rating: (json['rating'] is num) ? (json['rating'] as num).toDouble() : 0.0,
      isFeatured: json['featured'] == true || json['isFeatured'] == true,
      disabled: json['disabled'] == true,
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
  ];

  static List<RadioStationModel> _cachedStations = const [];
  static DateTime? _lastFetchedAt;
  static String? _lastError;

  final String baseUrl;

  const RadioApiService({this.baseUrl = defaultBaseUrl});

  /// Clears in-memory SWR cache (useful for tests or manual hard refresh).
  static void clearCache() {
    _cachedStations = const [];
    _lastFetchedAt = null;
    _lastError = null;
  }

  /// Seeds in-memory SWR cache.
  static void saveCachedStations(List<RadioStationModel> stations) {
    _cachedStations = List<RadioStationModel>.unmodifiable(stations);
    _lastFetchedAt = DateTime.now();
    _lastError = null;
  }

  static List<RadioStationModel> get cachedStations => _cachedStations;
  static String? get lastError => _lastError;

  static bool get isCacheFresh {
    if (_cachedStations.isEmpty || _lastFetchedAt == null) return false;
    return DateTime.now().difference(_lastFetchedAt!) < cacheTtl;
  }

  /// SWR stream: immediately yields cached stations if available (even if stale),
  /// then fetches fresh stations from `GET /radio` in the background.
  Stream<List<RadioStationModel>> watchStations({
    Duration timeout = const Duration(seconds: 15),
  }) async* {
    if (_cachedStations.isNotEmpty) {
      yield _cachedStations;
    }

    try {
      final fresh = await fetchStations(timeout: timeout);
      if (fresh.isNotEmpty) {
        saveCachedStations(fresh);
        yield fresh;
      }
    } catch (_) {
      // Keep cached values on network error.
    }
  }

  /// Fetches enabled radio stations from `GET /radio`.
  /// Returns an empty list on network/parse failure and records `lastError`.
  Future<List<RadioStationModel>> fetchStations({
    Duration timeout = const Duration(seconds: 15),
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/radio');
      final body = await httpGetText(uri, timeout);
      final parsed = parseStations(body);
      _lastError = null;
      return parsed;
    } catch (e) {
      _lastError = e.toString();
      return const [];
    }
  }

  /// Parses raw JSON returned by the worker's `GET /radio` route, supporting
  /// both top-level arrays and wrapped objects (`radio-stations`, `RADIO_STATIONS`,
  /// `radio_stations`, `radioStations`), and filtering out `disabled: true` items.
  static List<RadioStationModel> parseStations(String rawJson) {
    if (rawJson.trim().isEmpty) return const [];
    try {
      final dynamic decoded = jsonDecode(rawJson);
      List<dynamic>? rawList;

      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        for (final key in _radioWrapperKeys) {
          final candidate = decoded[key];
          if (candidate is List) {
            rawList = candidate;
            break;
          }
        }
      }

      if (rawList == null) return const [];

      final stations = <RadioStationModel>[];
      for (var i = 0; i < rawList.length; i++) {
        final entry = rawList[i];
        if (entry is Map) {
          final map = Map<String, dynamic>.from(entry);
          final station = RadioStationModel.fromJson(map, i);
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
}

/// Shared in-memory favorites state for radio stations (mirrors `RadioFavoritesNotifier`).
class RadioFavoritesController extends ChangeNotifier {
  RadioFavoritesController._();
  static final RadioFavoritesController instance = RadioFavoritesController._();

  final List<RadioStationModel> _favorites = [];

  List<RadioStationModel> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(String stationId) =>
      _favorites.any((s) => s.id == stationId);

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
    List<RadioStationModel>? playlist,
  }) {
    return RadioAudioState(
      currentStation: currentStation ?? this.currentStation,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
      errorMessage: errorMessage ?? this.errorMessage,
      playlist: playlist ?? this.playlist,
    );
  }
}

/// Shared radio playback controller (mirrors `RadioAudioNotifier`) managing
/// `just_audio` `AudioPlayer` streaming, playlist cycling (`playNext`/`playPrevious`),
/// volume, and HLS `/proxy` resolution.
class RadioAudioController extends ChangeNotifier {
  RadioAudioController._();
  static final RadioAudioController instance = RadioAudioController._();

  final RadioApiService _apiService = const RadioApiService();
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<PlaybackEvent>? _playbackEventSub;
  RadioAudioState _state = const RadioAudioState();
  double _volume = 0.8;

  RadioAudioState get state => _state;
  double get volume => _volume;

  AudioPlayer? _ensurePlayer() {
    if (_player != null) return _player;
    if (isFlutterTestEnv) {
      return null;
    }
    try {
      final player = AudioPlayer();
      _playerStateSub = player.playerStateStream.listen((playerState) {
        final isPlaying = playerState.playing;
        final processing = playerState.processingState;
        _state = _state.copyWith(
          isPlaying: isPlaying,
          isLoading: processing == ProcessingState.loading ||
              (processing == ProcessingState.buffering && !isPlaying),
        );
        notifyListeners();
      });
      _playbackEventSub = player.playbackEventStream.listen(
        (_) {},
        onError: (Object error, StackTrace _) {
          debugPrint('Radio Stream Event Error: $error');
          _state = _state.copyWith(
            isLoading: false,
            isPlaying: false,
            isError: true,
            errorMessage: 'Stream unavailable',
          );
          notifyListeners();
        },
      );
      _player = player;
      return player;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  String resolvePlaybackUrl(RadioStationModel station) {
    return _apiService.resolveStreamUrl(station.streamUrl);
  }

  Future<void> play(
    RadioStationModel station,
    List<RadioStationModel> playlist,
  ) async {
    if (_state.currentStation?.id == station.id &&
        (_state.isPlaying || _state.isLoading) &&
        !_state.isError) {
      _state = _state.copyWith(playlist: playlist);
      notifyListeners();
      return;
    }

    _state = _state.copyWith(
      currentStation: station,
      playlist: playlist,
      isLoading: true,
      isPlaying: false,
      isError: false,
      errorMessage: null,
    );
    notifyListeners();

    final playbackUrl = resolvePlaybackUrl(station);
    if (playbackUrl.isEmpty) {
      _state = _state.copyWith(
        isLoading: false,
        isPlaying: true,
        isError: false,
      );
      notifyListeners();
      return;
    }

    if (kIsWeb) {
      webAudioPlay(
        playbackUrl,
        _volume,
        onPlaying: () {
          if (_state.currentStation?.id != station.id) return;
          _state = _state.copyWith(
            isLoading: false,
            isPlaying: true,
            isError: false,
            errorMessage: null,
          );
          notifyListeners();
        },
        onWaiting: () {
          if (_state.currentStation?.id != station.id) return;
          _state = _state.copyWith(isLoading: true);
          notifyListeners();
        },
        onError: (message) {
          if (_state.currentStation?.id != station.id) return;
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

    final player = _ensurePlayer();
    if (player == null) {
      _state = _state.copyWith(
        isLoading: false,
        isPlaying: true,
        isError: false,
      );
      notifyListeners();
      return;
    }

    try {
      await player.setUrl(playbackUrl);
      await player.setVolume(_volume);
      unawaited(
        player.play().catchError((Object e) {
          debugPrint('Radio Play Error: $e');
          if (_state.currentStation?.id == station.id) {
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
      );
      notifyListeners();
    } on MissingPluginException {
      _state = _state.copyWith(
        isLoading: false,
        isPlaying: true,
        isError: false,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Radio Playback Error: $e');
      _state = _state.copyWith(
        isLoading: false,
        isPlaying: false,
        isError: true,
        errorMessage: 'Could not play stream for ${station.name}.',
      );
      notifyListeners();
    }
  }

  void togglePlayPause() {
    if (_state.currentStation == null) return;
    if (_state.isError) {
      play(_state.currentStation!, _state.playlist);
      return;
    }
    if (kIsWeb) {
      if (_state.isPlaying) {
        webAudioPause();
      } else {
        webAudioResume();
      }
      _state = _state.copyWith(isPlaying: !_state.isPlaying);
      notifyListeners();
      return;
    }
    final player = _player;
    if (player != null) {
      try {
        if (player.playing) {
          player.pause();
        } else {
          player.play();
        }
      } on MissingPluginException {
        // Fallback for headless tests
      }
    }
    _state = _state.copyWith(isPlaying: !_state.isPlaying);
    notifyListeners();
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
    _playerStateSub?.cancel();
    _playbackEventSub?.cancel();
    _player?.dispose();
    super.dispose();
  }
}
