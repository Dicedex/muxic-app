import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/ddex_distributor_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/media_notification_service.dart';
import '../services/radio_http_client.dart';
import '../services/spotify_api_service.dart';

/// Represents a song entry stored inside a playlist.
class DundaPlaylistSongEntry {
  final String id;
  final String title;
  final String artist;
  final String albumTitle;
  final String duration;
  final String imageUrl;

  const DundaPlaylistSongEntry({
    required this.id,
    required this.title,
    required this.artist,
    required this.albumTitle,
    required this.duration,
    required this.imageUrl,
  });
}

/// Represents a user-created custom playlist stored in global state.
class DundaCustomPlaylistEntry {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String creatorName;
  final String creatorHandle;
  final String imageUrl;

  const DundaCustomPlaylistEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.creatorName,
    required this.creatorHandle,
    required this.imageUrl,
  });
}

/// Represents a playable music track in the Dunda ecosystem.
class DundaTrack {
  final String id;
  final String title;
  final String shortMiniPlayerTitle;
  final String artist;
  final String producerCredit;
  final String genreStationSubtitle;
  final String artworkUrl;
  final int durationSeconds;
  final String? previewUrl;

  const DundaTrack({
    required this.id,
    required this.title,
    required this.shortMiniPlayerTitle,
    required this.artist,
    required this.producerCredit,
    required this.genreStationSubtitle,
    required this.artworkUrl,
    this.durationSeconds = 222,
    this.previewUrl,
  });

  factory DundaTrack.fromJson(Map<String, dynamic> json) {
    final trackMap = json['track'] is Map
        ? Map<String, dynamic>.from(json['track'] as Map)
        : json;
    final rawTitle =
        (trackMap['title'] ?? trackMap['name'] ?? '').toString().trim();
    final title = rawTitle.isEmpty ? 'Untitled Track' : rawTitle;

    String artist = (trackMap['artist'] ?? '').toString().trim();
    if (artist.isEmpty && trackMap['artists'] is List) {
      final names = (trackMap['artists'] as List)
          .map((a) => a is Map ? (a['name'] ?? '').toString().trim() : '')
          .where((s) => s.isNotEmpty)
          .toList();
      if (names.isNotEmpty) artist = names.join(', ');
    }
    if (artist.isEmpty) artist = 'Spotify Artist';

    final albumMap = trackMap['album'] is Map
        ? Map<String, dynamic>.from(trackMap['album'] as Map)
        : null;
    final albumName = (albumMap?['name'] ?? '').toString().trim();

    String artworkUrl = (trackMap['artworkUrl'] ?? '').toString().trim();
    if (artworkUrl.isEmpty && albumMap?['images'] is List) {
      for (final img in (albumMap!['images'] as List)) {
        if (img is Map && (img['url'] ?? '').toString().trim().isNotEmpty) {
          artworkUrl = img['url'].toString().trim();
          break;
        }
      }
    }

    int durationSeconds = 210;
    if (trackMap['durationSeconds'] is num) {
      durationSeconds =
          (trackMap['durationSeconds'] as num).round().clamp(30, 3600);
    } else if (trackMap['duration_ms'] is num) {
      final ms = (trackMap['duration_ms'] as num).toDouble();
      if (ms > 0) durationSeconds = (ms / 1000).round().clamp(30, 3600);
    }

    final rawId = (trackMap['id'] ?? '').toString().trim();
    final id = rawId.isNotEmpty
        ? rawId
        : 'sp_${title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';

    final primaryArtist = artist.split(',').first.trim();
    final shortTitle =
        (trackMap['shortMiniPlayerTitle'] ?? '').toString().trim();

    return DundaTrack(
      id: id,
      title: title,
      shortMiniPlayerTitle:
          shortTitle.isNotEmpty ? shortTitle : '$primaryArtist - $title',
      artist: artist,
      producerCredit:
          (trackMap['producerCredit'] ?? '').toString().trim().isNotEmpty
              ? trackMap['producerCredit'].toString().trim()
              : (albumName.isNotEmpty ? 'Album: $albumName' : 'Spotify Feed'),
      genreStationSubtitle:
          (trackMap['genreStationSubtitle'] ?? '').toString().trim().isNotEmpty
              ? trackMap['genreStationSubtitle'].toString().trim()
              : (albumName.isNotEmpty
                  ? '$albumName • Spotify'
                  : 'Spotify Live Feed'),
      artworkUrl: artworkUrl,
      durationSeconds: durationSeconds,
      previewUrl:
          (trackMap['previewUrl'] ?? trackMap['preview_url'])?.toString(),
    );
  }

  String get formattedDuration {
    final mins = (durationSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (durationSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }
}

/// Represents a live FM broadcast station in the Dunda tuner.
class DundaFmStation {
  final String id;
  final String frequencyMhz;
  final String callSign;
  final String cityLabel;
  final String showTitle;
  final String hostNames;
  final String nowSpinningTrack;

  const DundaFmStation({
    required this.id,
    required this.frequencyMhz,
    required this.callSign,
    required this.cityLabel,
    required this.showTitle,
    required this.hostNames,
    required this.nowSpinningTrack,
  });
}

/// Represents a live listener message in the FM Studio Wire.
class DundaStudioWireMessage {
  final String sender;
  final String locationTag;
  final String badgeColorType; // 'primary' | 'secondary' | 'neutral'
  final String message;
  final String timeAgo;

  const DundaStudioWireMessage({
    required this.sender,
    required this.locationTag,
    required this.badgeColorType,
    required this.message,
    required this.timeAgo,
  });
}

/// Represents a saved podcast show or episode surfaced in My Library.
class DundaLibraryPodcastItem {
  final String id;
  final String title;
  final String hostOrShow;
  final String category;
  final String durationLabel;
  final String imageUrl;
  final bool isEpisode;
  final bool isDownloaded;

  const DundaLibraryPodcastItem({
    required this.id,
    required this.title,
    required this.hostOrShow,
    required this.category,
    required this.durationLabel,
    required this.imageUrl,
    this.isEpisode = true,
    this.isDownloaded = false,
  });
}

/// Central reactive state controller shared across all 11 Dunda screens.
class DundaStateController extends ChangeNotifier {
  DundaStateController._internal();

  static final DundaStateController instance = DundaStateController._internal();

  static const String supportEmail = 'support.dunda@gmail.com';
  static const String supportPhoneDisplay = '+260 966537340 | 971838038';

  // ---------------------------------------------------------------------------
  // 1. Catalog of Tracks
  // ---------------------------------------------------------------------------
  static const List<DundaTrack> catalogTracks = [
    DundaTrack(
      id: 'aweah_vip',
      title: 'Aweah (Acoustic VIP)',
      shortMiniPlayerTitle: 'Yo Maps - Aweah',
      artist: 'Yo Maps',
      producerCredit: 'Prod. by Mr Stash (Kalandanya Music)',
      genreStationSubtitle: 'Afro-Pop • Single',
      artworkUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
      durationSeconds: 222, // 03:42
    ),
    DundaTrack(
      id: 'fwedede',
      title: 'Fwedede',
      shortMiniPlayerTitle: 'Dizmo ft. Jae Cash - Fwedede',
      artist: 'Dizmo ft. Jae Cash',
      producerCredit: 'Prod. by Miles (XYZ Vault)',
      genreStationSubtitle: 'Zed Hip-Hop • Single',
      artworkUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDwN__A6qe8rBHSg7DqWnoxJGWoAz3-Pqct9pyigqsVWOwiE5a_0alAPprwZH8-32vOxFJm2-MnZ2TDPayxp9AzkmhgiOSJQv_F7VvAkrDM7LW_uH0b-Yy8tug9jECdQoz6lafh6mSPKE3_8JPbR9mAPFivKHHTcR6fJ0ylFZd0yHarMoiCLL7NxgIT-gh03Rj_rjQIjz758E_YgOoboUc5PdnpzNYfLl8JeAeZXrY',
      durationSeconds: 204, // 03:24
    ),
    DundaTrack(
      id: 'petticoat',
      title: 'Petticoat',
      shortMiniPlayerTitle: 'Chef 187 - Petticoat',
      artist: 'Chef 187',
      producerCredit: 'Prod. by Tonny Breezy',
      genreStationSubtitle: 'Zed Hip-Hop • Studio Cut',
      artworkUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
      durationSeconds: 238, // 03:58
    ),
    DundaTrack(
      id: 'komando_deluxe',
      title: 'Komando (Live Band Edit)',
      shortMiniPlayerTitle: 'Yo Maps - Komando',
      artist: 'Yo Maps',
      producerCredit: 'Prod. by Maps Beats & C-Mark',
      genreStationSubtitle: 'Afro-Soul • Deluxe Edition',
      artworkUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
      durationSeconds: 238, // 03:58
    ),
    DundaTrack(
      id: 'try_again',
      title: 'Try Again (feat. Abel Chungu)',
      shortMiniPlayerTitle: 'Yo Maps - Try Again',
      artist: 'Yo Maps ft. Abel Chungu',
      producerCredit: 'Prod. by Maps Beats',
      genreStationSubtitle: 'Gospel & Soul Uplift',
      artworkUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
      durationSeconds: 252, // 04:12
    ),
    DundaTrack(
      id: 'so_chabe',
      title: 'So Chabe',
      shortMiniPlayerTitle: 'Yo Maps - So Chabe',
      artist: 'Yo Maps',
      producerCredit: 'Prod. by Mr Stash',
      genreStationSubtitle: 'Afrobeats & Kalindula • Top 20',
      artworkUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBaYj_aFRVmBoB7L7ojK84WxiQtf0Skk3gwcin4HT76PmwVZBfR31BGzpNCoQVil1p-H7Gos60ZKjZx3l_H-rbSkK4oITQjejPfQ1hwQdIAFePGeVcmnkBVUrMRuN6DTtvVomIPM4W-Wv4nFEIZxYWtYCBeco3ek3ppHjYPT198mxRVvU00Pco19yfBWV7DN0ECAwSJ4_6ixsB5ak-uEXm5LcMXRY3xxI10K-4ucM0',
      durationSeconds: 208, // 03:28
    ),
  ];

  // ---------------------------------------------------------------------------
  // 2. Playback & Mini-Player State
  // ---------------------------------------------------------------------------
  int _currentTrackIndex = 0;
  bool _isPlaying = true;
  bool _isShuffleEnabled = false;
  bool _isRepeatEnabled = false;
  double _playbackProgress = 0.40; // 40% default on Mini-Player
  Timer? _playbackTicker;
  int _currentSessionPlayedSeconds = 0;
  bool _hasReportedCurrentStream30s = false;

  void _resetCurrentStream30sTracker() {
    _currentSessionPlayedSeconds = 0;
    _hasReportedCurrentStream30s = false;
  }

  void _syncPlaybackTicker() {
    if (isFlutterTestEnv) return;
    if (_isPlaying && _isMiniPlayerVisible) {
      _playbackTicker ??=
          Timer.periodic(const Duration(seconds: 1), (_) => _onPlaybackTick());
    } else {
      _playbackTicker?.cancel();
      _playbackTicker = null;
    }
  }

  void _onPlaybackTick() {
    if (!_isPlaying || !_isMiniPlayerVisible) {
      _playbackTicker?.cancel();
      _playbackTicker = null;
      return;
    }
    final track = currentTrack;
    final durationSecs = track.durationSeconds;
    if (durationSecs <= 0) return;

    _currentSessionPlayedSeconds += 1;
    if (_currentSessionPlayedSeconds >= 30 &&
        !_hasReportedCurrentStream30s &&
        !isFlutterTestEnv) {
      _hasReportedCurrentStream30s = true;
      unawaited(
        DdexDistributorService.instance
            .reportStreamUsage(
              isrc:
                  'ZMDND26${(_currentTrackIndex + 101).toString().padLeft(5, '0')}',
              upc: '600249812345',
              senderDpid: 'PADPIDA2021051401A',
              distributorName: 'Afromail',
              title: track.title,
              displayArtist: track.artist,
              durationSeconds: _currentSessionPlayedSeconds,
              territory: 'ZM',
            )
            .catchError((_) => <String, dynamic>{}),
      );
    }

    final nextProgress = _playbackProgress + (1.0 / durationSecs);
    if (nextProgress >= 1.0) {
      _resetCurrentStream30sTracker();
      if (_isRepeatEnabled) {
        _playbackProgress = 0.0;
        notifyListeners();
        _syncMusicNotification();
      } else {
        nextTrack();
      }
    } else {
      _playbackProgress = nextProgress;
      notifyListeners();
      _syncMusicNotification();
    }
  }

  static const List<String> _defaultSavedSongKeys = [
    'aweah',
    'aweah (acoustic vip)',
    'ku wire',
    'so che',
    'teti mpepule',
    'mutima wanga',
    'fuba',
    'lover',
  ];

  static const List<String> _defaultSavedAlbumIds = [
    'try_again_deluxe',
    'amapiano_weekend_stash',
    'sunday_soul_gospel',
    'broke_nolunger',
  ];

  static const List<String> _defaultSavedPlaylistIds = [
    'global_hits_2025',
    'auto_commute_mix',
    'late_night_afrobeats',
  ];

  static const List<DundaLibraryPodcastItem> catalogLibraryPodcasts = [
    DundaLibraryPodcastItem(
      id: 'show_1',
      title: 'That Zed Podcast',
      hostOrShow: 'Royce & K-Star',
      category: 'Culture Talk',
      durationLabel: '84K Listeners',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCi7W0vDU-E4-5YwtUQo0B1LAspW2uUksgGtsC8xToyNyGs6UxXdUeZ1y8mzyHDK6Ol3M1OrEKx9K_BbpbMyleqXGQGIvAxb4EG33QQKdYB3BvSQ3yKdlt3w6euX6LB0mGgtyiWCEdlSpDn3InPIwa6BChMRW5NRgASRL3B9jVR2UTvSIuwP1OE7il0288PdOvyNqpzJ6-WDad7C5QGoDmDRTbb0MsJD1QDw39Hcbc',
      isEpisode: false,
    ),
    DundaLibraryPodcastItem(
      id: 'ep_145',
      title: 'Ep. 145: Behind ‘Aweah’ with Yo Maps',
      hostOrShow: 'That Zed Podcast',
      category: 'Beats History',
      durationLabel: '58m • Downloaded',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAwSIkgiMt3k5-dDKloU5yQQ-5R3oTeFM1NnaPzplE917t3tx3y_OSWXcrVpNcm_dr0xND01uvfFrmq0JYyyLYq1UIfIV4pyLj1Evo2UHNuTwjGauGvo2yQKfeBwTpY9DHwj0iG5l3ZvMgc5bffvL9Zaak_YkeP4i83nsGCyaipE1XPw9Zes_8n0Za626D2uKAfnl51zDEw_2b6fRH-lmqDGx4LRJJVK6EDDdzGQDg',
      isEpisode: true,
      isDownloaded: true,
    ),
    DundaLibraryPodcastItem(
      id: 'ep_142',
      title: 'Ep. 142: Yo Maps on Scaling Beats to Global Arenas',
      hostOrShow: 'That Zed Podcast',
      category: 'Conversations',
      durationLabel: '1h 12m',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuA54dAH2T1jm9g9B3kENFxv80P3XF8B5UDEdT49kWPzhEcSLPOudIr-be7O0QENGx83m5p23uEfua6AiMxq0mtSn-aMAZUuwFcdXOHnjCt-LF-_CuTKj27Yaw3qj3cGCqDzQnY_vQ5lU7gI_5nVp3II8vfC709JV9i1TsGblnCE0L9eq2P6Dv_ErZLvThbFLUruBNGw9s18qMT8h-WePAEWD1d-pk8CIy0iz9eJJds',
      isEpisode: true,
    ),
    DundaLibraryPodcastItem(
      id: 'show_3',
      title: 'Sound & Studio Masterclass',
      hostOrShow: 'Mag44',
      category: 'Production',
      durationLabel: '41K Listeners',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuA54dAH2T1jm9g9B3kENFxv80P3XF8B5UDEdT49kWPzhEcSLPOudIr-be7O0QENGx83m5p23uEfua6AiMxq0mtSn-aMAZUuwFcdXOHnjCt-LF-_CuTKj27Yaw3qj3cGCqDzQnY_vQ5lU7gI_5nVp3II8vfC709JV9i1TsGblnCE0L9eq2P6Dv_ErZLvThbFLUruBNGw9s18qMT8h-WePAEWD1d-pk8CIy0iz9eJJds',
      isEpisode: false,
    ),
  ];

  static const List<String> _defaultSavedPodcastIds = [];

  final Set<String> _likedTrackIds = {'aweah_vip'};
  Set<String>? _savedSongKeys;
  Set<String>? _savedAlbumIds;
  Set<String>? _savedPlaylistIds;
  Set<String>? _savedPodcastIds;
  final Map<String, DundaLibraryPodcastItem> _customSavedPodcasts = {};
  Set<String>? _downloadedSongKeys;
  Set<String>? _downloadedAlbumIds;
  Set<String>? _downloadedPlaylistIds;
  List<String>? _queuedSongTitles;
  String? _activeReleaseTitle;
  int _likedSongsVaultCount = 142;
  bool _isMiniPlayerVisible = true;

  Set<String> get _savedSongs =>
      _savedSongKeys ??= Set<String>.from(_defaultSavedSongKeys);
  Set<String> get _savedAlbums =>
      _savedAlbumIds ??= Set<String>.from(_defaultSavedAlbumIds);
  Set<String> get _savedPlaylists =>
      _savedPlaylistIds ??= Set<String>.from(_defaultSavedPlaylistIds);
  Set<String> get _savedPodcasts =>
      _savedPodcastIds ??= Set<String>.from(_defaultSavedPodcastIds);

  List<DundaLibraryPodcastItem> get savedPodcasts {
    final result = <DundaLibraryPodcastItem>[];
    final seen = <String>{};
    for (final item in catalogLibraryPodcasts) {
      if (_savedPodcasts.contains(item.id) && seen.add(item.id)) {
        result.add(item);
      }
    }
    for (final entry in _customSavedPodcasts.entries) {
      if (_savedPodcasts.contains(entry.key) && seen.add(entry.key)) {
        result.add(entry.value);
      }
    }
    return result;
  }

  bool isPodcastSaved(String id) => _savedPodcasts.contains(id);

  void toggleSavePodcast(String id, {DundaLibraryPodcastItem? customItem}) {
    if (_savedPodcasts.contains(id)) {
      _savedPodcasts.remove(id);
    } else {
      _savedPodcasts.add(id);
      if (customItem != null) {
        _customSavedPodcasts[id] = customItem;
      }
    }
    notifyListeners();
  }

  Set<String> get _downloadedSongs => _downloadedSongKeys ??= <String>{};
  Set<String> get _downloadedAlbums => _downloadedAlbumIds ??= <String>{};
  Set<String> get _downloadedPlaylists => _downloadedPlaylistIds ??= <String>{};
  List<String> get _queuedSongs => _queuedSongTitles ??= <String>[];
  List<String> get queuedSongTitles => List<String>.unmodifiable(_queuedSongs);
  String? get activeReleaseTitle => _activeReleaseTitle;
  bool get isMiniPlayerVisible => _isMiniPlayerVisible;

  static String _normalizeSongKey(String title) => title.trim().toLowerCase();

  List<DundaTrack>? _externalTrackItems;
  List<DundaTrack> get _externalTracks =>
      _externalTrackItems ??= <DundaTrack>[];
  bool _hasLoadedSpotifyFeed = false;

  List<DundaTrack> get allTracks =>
      List<DundaTrack>.unmodifiable([...catalogTracks, ..._externalTracks]);
  List<DundaTrack> get spotifyTracks =>
      List<DundaTrack>.unmodifiable(_externalTracks);

  void mergeExternalTracks(Iterable<DundaTrack> incoming) {
    final existingIds = allTracks.map((t) => t.id).toSet();
    bool changed = false;
    for (final track in incoming) {
      if (track.title.trim().isEmpty || existingIds.contains(track.id)) {
        continue;
      }
      _externalTracks.add(track);
      existingIds.add(track.id);
      changed = true;
    }
    if (changed) notifyListeners();
  }

  Future<int> loadSpotifyTracks({
    String? userAccessToken,
    String query = '',
    SpotifyApiService? service,
  }) async {
    if (service == null && isFlutterTestEnv) return 0;
    final cleanQuery = query.trim();
    if (_hasLoadedSpotifyFeed &&
        cleanQuery.isEmpty &&
        (userAccessToken ?? '').trim().isEmpty) {
      return _externalTracks.length;
    }
    try {
      final api = service ?? SpotifyApiService();
      final fetched = cleanQuery.isNotEmpty
          ? await api.searchTracks(cleanQuery)
          : ((userAccessToken ?? '').trim().isNotEmpty
              ? await api.fetchTopTracks(userAccessToken: userAccessToken)
              : await api.fetchFeaturedTracks());
      if (cleanQuery.isEmpty) _hasLoadedSpotifyFeed = true;
      mergeExternalTracks(fetched);
      return fetched.length;
    } catch (_) {
      return 0;
    }
  }

  DundaTrack get currentTrack {
    final tracks = allTracks;
    final safeIdx = _currentTrackIndex.clamp(0, tracks.length - 1);
    return tracks[safeIdx];
  }

  int get currentTrackIndex => _currentTrackIndex;
  bool get isPlaying => _isPlaying;
  bool get isShuffleEnabled => _isShuffleEnabled;
  bool get isRepeatEnabled => _isRepeatEnabled;
  double get playbackProgress => _playbackProgress;
  int get likedSongsVaultCount => _likedSongsVaultCount;

  bool isTrackLiked(String trackId) => _likedTrackIds.contains(trackId);
  bool get isCurrentTrackLiked => _likedTrackIds.contains(currentTrack.id);
  bool isSongInLibrary(String title) =>
      _savedSongs.contains(_normalizeSongKey(title));
  bool isAlbumInLibrary(String albumId) => _savedAlbums.contains(albumId);
  bool isPlaylistInLibrary(String playlistId) =>
      _savedPlaylists.contains(playlistId);
  bool isSongDownloaded(String title) =>
      _downloadedSongs.contains(_normalizeSongKey(title));
  bool isAlbumDownloaded(String albumId) => _downloadedAlbums.contains(albumId);
  bool isPlaylistDownloaded(String playlistId) =>
      _downloadedPlaylists.contains(playlistId);
  int get downloadedSongsCount => _downloadedSongs.length;
  bool areAllSongsDownloaded(Iterable<String> titles) {
    final keys =
        titles.map(_normalizeSongKey).where((k) => k.isNotEmpty).toList();
    return keys.isNotEmpty && keys.every(_downloadedSongs.contains);
  }

  String get formattedCurrentPosition {
    final currentSecs =
        (currentTrack.durationSeconds * _playbackProgress).round();
    final mins = (currentSecs ~/ 60).toString().padLeft(2, '0');
    final secs = (currentSecs % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _syncMusicNotification() {
    if (!_isMiniPlayerVisible) return;
    final track = currentTrack;
    final durationMs = track.durationSeconds * 1000;
    final positionMs = (durationMs * _playbackProgress).round();
    DundaMediaNotificationService.instance.showOrUpdate(
      DundaMediaNotificationState(
        kind: DundaMediaKind.music,
        id: track.id,
        title: track.title,
        subtitle: track.artist,
        collectionLabel: track.genreStationSubtitle,
        artworkUrl: track.artworkUrl,
        isPlaying: _isPlaying,
        isLive: false,
        isFavorite: isTrackLiked(track.id),
        durationMs: durationMs,
        positionMs: positionMs,
      ),
      onPlay: () => setPlaying(true),
      onPause: () => setPlaying(false),
      onNext: nextTrack,
      onPrevious: previousTrack,
      onStop: dismissMiniPlayer,
      onToggleFavorite: toggleLikeCurrentTrack,
      onSeekTo: (pos) {
        if (track.durationSeconds > 0) {
          seekToFraction(pos.inMilliseconds / (track.durationSeconds * 1000.0));
        }
      },
    );
  }

  void togglePlayPause() {
    _isPlaying = !_isPlaying;
    if (_isPlaying) _isMiniPlayerVisible = true;
    _syncPlaybackTicker();
    notifyListeners();
    _syncMusicNotification();
  }

  void setPlaying(bool playing) {
    if (_isPlaying != playing || (playing && !_isMiniPlayerVisible)) {
      _isPlaying = playing;
      if (playing) _isMiniPlayerVisible = true;
      _syncPlaybackTicker();
      notifyListeners();
      _syncMusicNotification();
    }
  }

  /// Completely cancels/stops active playback and hides the collapsed mini player.
  void dismissMiniPlayer() {
    _isPlaying = false;
    _isMiniPlayerVisible = false;
    _syncPlaybackTicker();
    notifyListeners();
    if (DundaMediaNotificationService.instance.current?.kind ==
        DundaMediaKind.music) {
      DundaMediaNotificationService.instance.clear();
    }
  }

  void selectTrackById(String trackId, {bool autoPlay = true}) {
    final idx = allTracks.indexWhere((t) => t.id == trackId);
    if (idx != -1) {
      _currentTrackIndex = idx;
      _isMiniPlayerVisible = true;
      if (autoPlay) _isPlaying = true;
      _syncPlaybackTicker();
      notifyListeners();
      _syncMusicNotification();
    }
  }

  void selectTrackByIndex(int index, {bool autoPlay = true}) {
    final tracks = allTracks;
    if (index < 0 || index >= tracks.length) return;
    if (_currentTrackIndex == index &&
        (!autoPlay || (_isPlaying && _isMiniPlayerVisible))) {
      return;
    }
    _currentTrackIndex = index;
    _playbackProgress = 0.0;
    _isMiniPlayerVisible = true;
    if (autoPlay) _isPlaying = true;
    _syncPlaybackTicker();
    notifyListeners();
    _syncMusicNotification();
  }

  void selectTrackByTitle(String titleQuery, {bool autoPlay = true}) {
    final normalized = titleQuery.toLowerCase();
    final idx = allTracks.indexWhere(
      (t) =>
          t.title.toLowerCase().contains(normalized) ||
          normalized.contains(t.title.toLowerCase()),
    );
    if (idx != -1) {
      _currentTrackIndex = idx;
    }
    _isMiniPlayerVisible = true;
    if (autoPlay) _isPlaying = true;
    _syncPlaybackTicker();
    notifyListeners();
    _syncMusicNotification();
  }

  void nextTrack() {
    _currentTrackIndex = (_currentTrackIndex + 1) % allTracks.length;
    _playbackProgress = 0.0;
    _isMiniPlayerVisible = true;
    _isPlaying = true;
    _syncPlaybackTicker();
    notifyListeners();
    _syncMusicNotification();
  }

  void previousTrack() {
    final len = allTracks.length;
    _currentTrackIndex = (_currentTrackIndex - 1 + len) % len;
    _playbackProgress = 0.0;
    _isMiniPlayerVisible = true;
    _isPlaying = true;
    _syncPlaybackTicker();
    notifyListeners();
    _syncMusicNotification();
  }

  void seekToFraction(double fraction) {
    _playbackProgress = fraction.clamp(0.0, 1.0);
    notifyListeners();
    _syncMusicNotification();
  }

  void toggleShuffle() {
    _isShuffleEnabled = !_isShuffleEnabled;
    notifyListeners();
  }

  void toggleRepeat() {
    _isRepeatEnabled = !_isRepeatEnabled;
    notifyListeners();
  }

  void toggleLikeCurrentTrack() {
    toggleLikeTrack(currentTrack.id);
  }

  void toggleLikeTrack(String trackId) {
    final matching = catalogTracks.where((t) => t.id == trackId);
    if (_likedTrackIds.contains(trackId)) {
      _likedTrackIds.remove(trackId);
      for (final t in matching) {
        _savedSongs.remove(_normalizeSongKey(t.title));
      }
      _likedSongsVaultCount = (_likedSongsVaultCount - 1).clamp(0, 99999);
    } else {
      _likedTrackIds.add(trackId);
      for (final t in matching) {
        _savedSongs.add(_normalizeSongKey(t.title));
      }
      _likedSongsVaultCount++;
    }
    notifyListeners();
    _syncMusicNotification();
  }

  bool _addSongKeyToLibraryInternal(String key) {
    if (key.isEmpty || _savedSongs.contains(key)) return false;
    _savedSongs.add(key);
    for (final t in catalogTracks) {
      if (_normalizeSongKey(t.title) == key) {
        _likedTrackIds.add(t.id);
      }
    }
    _likedSongsVaultCount++;
    return true;
  }

  void addSongToLibrary(String title) {
    final key = _normalizeSongKey(title);
    if (_addSongKeyToLibraryInternal(key)) {
      notifyListeners();
    }
  }

  /// Toggles offline download for a song and automatically adds it to Library.
  void toggleDownloadSong(String title) {
    final key = _normalizeSongKey(title);
    if (key.isEmpty) return;
    if (_downloadedSongs.contains(key)) {
      _downloadedSongs.remove(key);
    } else {
      _downloadedSongs.add(key);
      _addSongKeyToLibraryInternal(key);
    }
    notifyListeners();
  }

  /// Downloads every song in [titles] for offline playback and adds them to Library.
  /// If all are already downloaded, clears them from offline downloads.
  void toggleDownloadAllSongs(Iterable<String> titles) {
    final keys =
        titles.map(_normalizeSongKey).where((k) => k.isNotEmpty).toList();
    if (keys.isEmpty) return;
    if (keys.every(_downloadedSongs.contains)) {
      _downloadedSongs.removeAll(keys);
    } else {
      for (final key in keys) {
        _downloadedSongs.add(key);
        _addSongKeyToLibraryInternal(key);
      }
    }
    notifyListeners();
  }

  void removeSongFromLibrary(String title) {
    final key = _normalizeSongKey(title);
    if (key.isEmpty || !_savedSongs.contains(key)) return;
    _savedSongs.remove(key);
    for (final t in catalogTracks) {
      if (_normalizeSongKey(t.title) == key) {
        _likedTrackIds.remove(t.id);
      }
    }
    _likedSongsVaultCount = (_likedSongsVaultCount - 1).clamp(0, 99999);
    notifyListeners();
  }

  void addToQueue(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _queuedSongs.add(trimmed);
    notifyListeners();
  }

  void removeQueueItem(int index) {
    final q = _queuedSongs;
    if (index < 0 || index >= q.length) return;
    q.removeAt(index);
    notifyListeners();
  }

  void moveQueueItem(int oldIndex, int newIndex) {
    final q = _queuedSongs;
    if (oldIndex < 0 ||
        oldIndex >= q.length ||
        newIndex < 0 ||
        newIndex >= q.length ||
        oldIndex == newIndex) {
      return;
    }
    final item = q.removeAt(oldIndex);
    q.insert(newIndex, item);
    notifyListeners();
  }

  void clearUserQueue() {
    if (_queuedSongs.isEmpty) return;
    _queuedSongs.clear();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 2B. Playlist Editor & Custom Playlists State
  // ---------------------------------------------------------------------------
  final List<DundaCustomPlaylistEntry> _customPlaylists = [];
  final Map<String, List<DundaPlaylistSongEntry>> _playlistTrackOverrides = {};

  List<DundaCustomPlaylistEntry> get customPlaylists =>
      List<DundaCustomPlaylistEntry>.unmodifiable(_customPlaylists);

  List<DundaPlaylistSongEntry> resolvePlaylistTracks(
    String playlistId,
    List<DundaPlaylistSongEntry> defaultTracks,
  ) {
    final override = _playlistTrackOverrides[playlistId];
    if (override != null) {
      return List<DundaPlaylistSongEntry>.unmodifiable(override);
    }
    return List<DundaPlaylistSongEntry>.unmodifiable(defaultTracks);
  }

  DundaCustomPlaylistEntry createCustomPlaylist({
    required String title,
    String? imageUrl,
    List<DundaPlaylistSongEntry> initialTracks = const [],
  }) {
    final trimmed = title.trim();
    final safeTitle = trimmed.isEmpty ? 'My Dunda Mix' : trimmed;
    final id =
        'custom_${DateTime.now().millisecondsSinceEpoch}_${_customPlaylists.length}';
    final entry = DundaCustomPlaylistEntry(
      id: id,
      title: safeTitle,
      subtitle: initialTracks.isEmpty
          ? 'Created just now'
          : '${initialTracks.first.artist} • Personal Mix',
      description:
          'Custom personal playlist created in your Dunda offline library.',
      creatorName: _userName,
      creatorHandle: _userHandle,
      imageUrl: (imageUrl != null && imageUrl.isNotEmpty)
          ? imageUrl
          : currentTrack.artworkUrl,
    );
    _customPlaylists.insert(0, entry);
    _playlistTrackOverrides[id] =
        List<DundaPlaylistSongEntry>.from(initialTracks);
    _savedPlaylists.add(id);
    notifyListeners();
    return entry;
  }

  void addTrackToPlaylist({
    required String playlistId,
    required DundaPlaylistSongEntry track,
    List<DundaPlaylistSongEntry> baseDefaults = const [],
  }) {
    final list = _playlistTrackOverrides.putIfAbsent(
      playlistId,
      () => List<DundaPlaylistSongEntry>.from(baseDefaults),
    );
    final exists = list.any(
      (t) =>
          t.id == track.id ||
          (t.title.toLowerCase() == track.title.toLowerCase() &&
              t.artist.toLowerCase() == track.artist.toLowerCase()),
    );
    if (!exists) {
      list.add(track);
      _savedPlaylists.add(playlistId);
      notifyListeners();
    }
  }

  void removeTrackFromPlaylist({
    required String playlistId,
    required String trackId,
    List<DundaPlaylistSongEntry> baseDefaults = const [],
  }) {
    final list = _playlistTrackOverrides.putIfAbsent(
      playlistId,
      () => List<DundaPlaylistSongEntry>.from(baseDefaults),
    );
    final before = list.length;
    list.removeWhere((t) => t.id == trackId);
    if (list.length != before) {
      notifyListeners();
    }
  }

  void reorderPlaylistTrack({
    required String playlistId,
    required int oldIndex,
    required int newIndex,
    List<DundaPlaylistSongEntry> baseDefaults = const [],
  }) {
    final list = _playlistTrackOverrides.putIfAbsent(
      playlistId,
      () => List<DundaPlaylistSongEntry>.from(baseDefaults),
    );
    if (oldIndex < 0 ||
        oldIndex >= list.length ||
        newIndex < 0 ||
        newIndex >= list.length ||
        oldIndex == newIndex) {
      return;
    }
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    notifyListeners();
  }

  /// Plays an entire album or single release: starts the first track and
  /// queues all remaining tracks in order.
  void playRelease({
    required String releaseTitle,
    required List<String> trackTitles,
  }) {
    if (trackTitles.isEmpty) return;
    _activeReleaseTitle = releaseTitle;
    _queuedSongTitles =
        trackTitles.length > 1 ? trackTitles.sublist(1) : <String>[];

    final normalizedFirst = trackTitles.first.toLowerCase();
    final idx = catalogTracks.indexWhere(
      (t) =>
          t.title.toLowerCase().contains(normalizedFirst) ||
          normalizedFirst.contains(t.title.toLowerCase()),
    );
    if (idx != -1) {
      _currentTrackIndex = idx;
    }
    _playbackProgress = 0.0;
    _isMiniPlayerVisible = true;
    _isPlaying = true;
    notifyListeners();
  }

  void addAlbumToLibrary(String albumId) {
    if (_savedAlbums.add(albumId)) {
      notifyListeners();
    }
  }

  void addPlaylistToLibrary(String playlistId) {
    if (_savedPlaylists.add(playlistId)) {
      notifyListeners();
    }
  }

  void toggleAlbumInLibrary(String albumId) {
    final albums = _savedAlbums;
    if (albums.contains(albumId)) {
      albums.remove(albumId);
    } else {
      albums.add(albumId);
    }
    notifyListeners();
  }

  void togglePlaylistInLibrary(String playlistId) {
    final playlists = _savedPlaylists;
    if (playlists.contains(playlistId)) {
      playlists.remove(playlistId);
    } else {
      playlists.add(playlistId);
    }
    notifyListeners();
  }

  /// Toggles offline download for an album and automatically adds it & its tracks to Library.
  void toggleDownloadAlbum(
    String albumId, {
    Iterable<String> trackTitles = const [],
  }) {
    if (_downloadedAlbums.contains(albumId)) {
      _downloadedAlbums.remove(albumId);
    } else {
      _downloadedAlbums.add(albumId);
      _savedAlbums.add(albumId);
      for (final title in trackTitles) {
        final key = _normalizeSongKey(title);
        if (key.isNotEmpty) {
          _downloadedSongs.add(key);
          _addSongKeyToLibraryInternal(key);
        }
      }
    }
    notifyListeners();
  }

  /// Toggles offline download for a playlist and automatically adds it & its tracks to Library.
  void toggleDownloadPlaylist(
    String playlistId, {
    Iterable<String> trackTitles = const [],
  }) {
    if (_downloadedPlaylists.contains(playlistId)) {
      _downloadedPlaylists.remove(playlistId);
    } else {
      _downloadedPlaylists.add(playlistId);
      _savedPlaylists.add(playlistId);
      for (final title in trackTitles) {
        final key = _normalizeSongKey(title);
        if (key.isNotEmpty) {
          _downloadedSongs.add(key);
          _addSongKeyToLibraryInternal(key);
        }
      }
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 3. Data Saver (LITE / HQ) & Audio Quality State
  // ---------------------------------------------------------------------------
  bool _isLiteMode = true; // 'LITE' (true) vs 'HQ' (false) on Home
  String _playerQualityBadge = 'Best'; // 'Best' -> 'Normal' -> 'Lite'
  String _cellularStreamingQuality =
      'balanced'; // 'saver' | 'balanced' | 'studio'

  bool get isLiteMode => _isLiteMode;
  String get playerQualityBadge => _playerQualityBadge;
  String get cellularStreamingQuality => _cellularStreamingQuality;

  void toggleLiteMode() {
    _isLiteMode = !_isLiteMode;
    _cellularStreamingQuality = _isLiteMode ? 'saver' : 'studio';
    notifyListeners();
  }

  void cyclePlayerQualityBadge() {
    if (_playerQualityBadge == 'Best') {
      _playerQualityBadge = 'Normal';
      _isLiteMode = false;
    } else if (_playerQualityBadge == 'Normal') {
      _playerQualityBadge = 'Lite';
      _isLiteMode = true;
    } else {
      _playerQualityBadge = 'Best';
      _isLiteMode = false;
    }
    notifyListeners();
  }

  void setCellularStreamingQuality(String mode) {
    _cellularStreamingQuality = mode;
    if (mode == 'saver') {
      _isLiteMode = true;
      _playerQualityBadge = 'Lite';
    } else if (mode == 'studio') {
      _isLiteMode = false;
      _playerQualityBadge = 'Best';
    } else {
      _isLiteMode = true;
      _playerQualityBadge = 'Normal';
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 4. Live FM Radio Studio State
  // ---------------------------------------------------------------------------
  bool _isFmBroadcasting = true;
  int _selectedStationIndex = 0;

  bool get isFmBroadcasting => _isFmBroadcasting;
  int get selectedStationIndex => _selectedStationIndex;

  void toggleFmBroadcast() {
    _isFmBroadcasting = !_isFmBroadcasting;
    notifyListeners();
  }

  void selectFmStation(int index) {
    _selectedStationIndex = index;
    _isFmBroadcasting = true;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 5. Offline Vault (Zero-Data Mode) State
  // ---------------------------------------------------------------------------
  bool _isZeroDataOfflineOnly = true;
  bool _autoCacheOnWifi = true;

  bool get isZeroDataOfflineOnly => _isZeroDataOfflineOnly;
  bool get autoCacheOnWifi => _autoCacheOnWifi;

  void toggleZeroDataOfflineOnly() {
    _isZeroDataOfflineOnly = !_isZeroDataOfflineOnly;
    notifyListeners();
  }

  void toggleAutoCacheOnWifi() {
    _autoCacheOnWifi = !_autoCacheOnWifi;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // 6. Artist Hub (Follows), Profile Account & Subscription State
  // ---------------------------------------------------------------------------
  final Set<String> _followedArtists = {};
  int _totalArtistsSupported = 14;
  bool _isSignedIn = false;
  String _userName = 'Chileshe Mwewa';
  String _userHandle = '@chileshe_beats';
  String _userEmail = 'chileshe.mwewa@dunda.fm';
  String _userPhone = '+260 97 412 8890';
  String _userLocation = 'Lusaka, Zambia';
  String _userBio = 'Afrobeats & Zed Beats listener since 2024';
  String _activePassName = '7-Day Unlimited Commuter';
  String _activePassExpiry = '3 Days, 14 Hours';
  double _activePassRemainingFraction = 0.58;
  String _sleepTimerLabel = 'Off';
  ThemeMode _themeMode = ThemeMode.dark;

  bool isArtistFollowed(String artistName) =>
      _followedArtists.contains(artistName);
  bool get isSignedIn => _isSignedIn;
  bool get hasAccount => _isSignedIn;
  int get totalArtistsSupported => _totalArtistsSupported;
  String get userName => _userName;
  String get userHandle => _userHandle;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  String get userLocation => _userLocation;
  String get userBio => _userBio;
  String get activePassName => _activePassName;
  String get activePassExpiry => _activePassExpiry;
  double get activePassRemainingFraction => _activePassRemainingFraction;
  String get sleepTimerLabel => _sleepTimerLabel;
  ThemeMode get themeMode => _themeMode;

  void setSleepTimer(String label) {
    _sleepTimerLabel = label;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    if (mode == ThemeMode.light) {
      DundaColors.isDark = false;
    } else if (mode == ThemeMode.dark) {
      DundaColors.isDark = true;
    } else {
      DundaColors.isDark =
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark;
    }
    notifyListeners();
  }

  void signIn({String? identifier, String? providerLabel}) {
    _isSignedIn = true;
    final clean = (identifier ?? '').trim();
    if (clean.isNotEmpty) {
      final isEmail = clean.contains('@') && !clean.startsWith('@');
      final isPhone = RegExp(r'[0-9]{6,}').hasMatch(clean);
      if (isEmail) {
        _userEmail = clean;
        final localPart = clean.split('@').first;
        if (localPart.isNotEmpty) {
          _userHandle = '@${localPart.toLowerCase()}';
        }
      } else if (isPhone) {
        _userPhone = clean.startsWith('+') ? clean : '+260 $clean';
      } else if (clean.startsWith('@')) {
        _userHandle = clean;
      } else {
        _userName = clean;
      }
    } else if (providerLabel != null && providerLabel.trim().isNotEmpty) {
      _userName = 'Dunda Listener';
      _userBio = 'Signed in via $providerLabel';
    }
    notifyListeners();
  }

  void registerAccount({
    required String fullName,
    required String mobile,
  }) {
    _isSignedIn = true;
    final trimmedName = fullName.trim();
    final trimmedMobile = mobile.trim();
    if (trimmedName.isNotEmpty) {
      _userName = trimmedName;
      final slug = trimmedName
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
          .replaceAll(RegExp(r'^_+|_+$'), '');
      if (slug.isNotEmpty) {
        _userHandle = '@$slug';
      }
    }
    if (trimmedMobile.isNotEmpty) {
      _userPhone =
          trimmedMobile.startsWith('+') ? trimmedMobile : '+260 $trimmedMobile';
    }
    notifyListeners();
  }

  void signOut() {
    FirebaseAuthService.instance.clearSession();
    _isSignedIn = false;
    notifyListeners();
  }

  /// Authenticates against Firebase Auth ONLY (`dunda-music-63832`) when signing
  /// in with an email + password outside test harness runs, leaving all data on Cloudflare.
  Future<String?> authenticateWithFirebase({
    required String identifier,
    required String password,
    FirebaseAuthService? authService,
  }) async {
    final clean = identifier.trim();
    if (clean.contains('@') &&
        !clean.startsWith('@') &&
        (authService != null || !isFlutterTestEnv)) {
      try {
        final session = await (authService ?? FirebaseAuthService.instance)
            .signInWithEmailAndPassword(
          email: clean,
          password: password,
        );
        signIn(identifier: session.email);
        if (session.displayName.trim().isNotEmpty) {
          _userName = session.displayName.trim();
          notifyListeners();
        }
        return null;
      } on FirebaseAuthException catch (e) {
        return e.message;
      } catch (e) {
        return 'Sign-in failed. Check your connection and try again.';
      }
    }
    signIn(identifier: clean);
    return null;
  }

  Future<String?> registerWithFirebase({
    required String fullName,
    required String mobileOrEmail,
    required String password,
    FirebaseAuthService? authService,
  }) async {
    final cleanContact = mobileOrEmail.trim();
    final firebaseEmail = cleanContact.contains('@')
        ? cleanContact
        : '${cleanContact.replaceAll(RegExp(r'[^0-9a-zA-Z]'), '')}@phone.dundamusic.app';
    if (authService != null || !isFlutterTestEnv) {
      try {
        await (authService ?? FirebaseAuthService.instance)
            .signUpWithEmailAndPassword(
          email: firebaseEmail,
          password: password,
          displayName: fullName.trim(),
        );
      } on FirebaseAuthException catch (e) {
        return e.message;
      } catch (_) {
        // Proceed with local state if offline on mobile registration.
      }
    }
    registerAccount(fullName: fullName, mobile: mobileOrEmail);
    return null;
  }

  void updateUserProfile({
    required String name,
    required String handle,
    required String email,
    required String phone,
    required String location,
    required String bio,
  }) {
    if (name.trim().isNotEmpty) _userName = name.trim();
    if (handle.trim().isNotEmpty) {
      final h = handle.trim();
      _userHandle = h.startsWith('@') ? h : '@$h';
    }
    if (email.trim().isNotEmpty) _userEmail = email.trim();
    if (phone.trim().isNotEmpty) _userPhone = phone.trim();
    if (location.trim().isNotEmpty) _userLocation = location.trim();
    _userBio = bio.trim();
    notifyListeners();
  }

  void toggleFollowArtist(String artistName) {
    if (_followedArtists.contains(artistName)) {
      _followedArtists.remove(artistName);
    } else {
      _followedArtists.add(artistName);
    }
    notifyListeners();
  }

  void activateOrExtendPass({
    required String passName,
    required String expiryLabel,
    double remainingFraction = 1.0,
  }) {
    _activePassName = passName;
    _activePassExpiry = expiryLabel;
    _activePassRemainingFraction = remainingFraction.clamp(0.0, 1.0);
    notifyListeners();
  }

  /// Resets all state to the deterministic initial values expected by widget tests.
  void resetToDefaults() {
    _currentTrackIndex = 0;
    _isPlaying = true;
    _isShuffleEnabled = false;
    _isRepeatEnabled = false;
    _playbackProgress = 0.40;
    _likedTrackIds
      ..clear()
      ..add('aweah_vip');
    _savedSongKeys = Set<String>.from(_defaultSavedSongKeys);
    _savedAlbumIds = Set<String>.from(_defaultSavedAlbumIds);
    _savedPlaylistIds = Set<String>.from(_defaultSavedPlaylistIds);
    _savedPodcastIds = Set<String>.from(_defaultSavedPodcastIds);
    _customSavedPodcasts.clear();
    _downloadedSongKeys = <String>{};
    _downloadedAlbumIds = <String>{};
    _downloadedPlaylistIds = <String>{};
    _queuedSongTitles = <String>[];
    _activeReleaseTitle = null;
    _likedSongsVaultCount = 142;
    _isMiniPlayerVisible = true;
    _isLiteMode = true;
    _playerQualityBadge = 'Best';
    _cellularStreamingQuality = 'balanced';
    _isFmBroadcasting = true;
    _selectedStationIndex = 0;
    _isZeroDataOfflineOnly = true;
    _autoCacheOnWifi = true;
    _followedArtists.clear();
    _totalArtistsSupported = 14;
    _isSignedIn = false;
    _userName = 'Chileshe Mwewa';
    _userHandle = '@chileshe_beats';
    _userEmail = 'chileshe.mwewa@dunda.fm';
    _userPhone = '+260 97 412 8890';
    _userLocation = 'Lusaka, Zambia';
    _userBio = 'Afrobeats & Zed Beats listener since 2024';
    _activePassName = '7-Day Unlimited Commuter';
    _activePassExpiry = '3 Days, 14 Hours';
    _activePassRemainingFraction = 0.58;
    _customPlaylists.clear();
    _playlistTrackOverrides.clear();
    _externalTrackItems?.clear();
    _hasLoadedSpotifyFeed = false;
    _sleepTimerLabel = 'Off';
    _themeMode = ThemeMode.dark;
    DundaColors.isDark = true;
    _resetCurrentStream30sTracker();
    notifyListeners();
  }
}
