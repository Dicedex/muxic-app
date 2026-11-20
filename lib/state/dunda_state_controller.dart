import 'package:flutter/foundation.dart';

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

  const DundaTrack({
    required this.id,
    required this.title,
    required this.shortMiniPlayerTitle,
    required this.artist,
    required this.producerCredit,
    required this.genreStationSubtitle,
    required this.artworkUrl,
    this.durationSeconds = 222,
  });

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

/// Central reactive state controller shared across all 11 Dunda screens.
class DundaStateController extends ChangeNotifier {
  DundaStateController._internal();

  static final DundaStateController instance = DundaStateController._internal();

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
      genreStationSubtitle: 'Afro-Pop • Live Radio FM',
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
      genreStationSubtitle: 'Global Hip-Hop • Live Mix',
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
      genreStationSubtitle: 'Rap • 98.9 FM Live',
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
      genreStationSubtitle: 'Afro-Soul • Deluxe Live',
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

  final Set<String> _likedTrackIds = {'aweah_vip'};
  Set<String>? _savedSongKeys;
  Set<String>? _savedAlbumIds;
  Set<String>? _savedPlaylistIds;
  List<String>? _queuedSongTitles;
  String? _activeReleaseTitle;
  int _likedSongsVaultCount = 142;

  Set<String> get _savedSongs =>
      _savedSongKeys ??= Set<String>.from(_defaultSavedSongKeys);
  Set<String> get _savedAlbums =>
      _savedAlbumIds ??= Set<String>.from(_defaultSavedAlbumIds);
  Set<String> get _savedPlaylists =>
      _savedPlaylistIds ??= Set<String>.from(_defaultSavedPlaylistIds);
  List<String> get _queuedSongs => _queuedSongTitles ??= <String>[];
  List<String> get queuedSongTitles => List<String>.unmodifiable(_queuedSongs);
  String? get activeReleaseTitle => _activeReleaseTitle;

  static String _normalizeSongKey(String title) => title.trim().toLowerCase();

  DundaTrack get currentTrack => catalogTracks[_currentTrackIndex];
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

  String get formattedCurrentPosition {
    final currentSecs =
        (currentTrack.durationSeconds * _playbackProgress).round();
    final mins = (currentSecs ~/ 60).toString().padLeft(2, '0');
    final secs = (currentSecs % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void togglePlayPause() {
    _isPlaying = !_isPlaying;
    notifyListeners();
  }

  void setPlaying(bool playing) {
    if (_isPlaying != playing) {
      _isPlaying = playing;
      notifyListeners();
    }
  }

  void selectTrackById(String trackId, {bool autoPlay = true}) {
    final idx = catalogTracks.indexWhere((t) => t.id == trackId);
    if (idx != -1) {
      _currentTrackIndex = idx;
      if (autoPlay) _isPlaying = true;
      notifyListeners();
    }
  }

  void selectTrackByIndex(int index, {bool autoPlay = true}) {
    if (index < 0 || index >= catalogTracks.length) return;
    if (_currentTrackIndex == index && (!autoPlay || _isPlaying)) return;
    _currentTrackIndex = index;
    _playbackProgress = 0.0;
    if (autoPlay) _isPlaying = true;
    notifyListeners();
  }

  void selectTrackByTitle(String titleQuery, {bool autoPlay = true}) {
    final normalized = titleQuery.toLowerCase();
    final idx = catalogTracks.indexWhere(
      (t) =>
          t.title.toLowerCase().contains(normalized) ||
          normalized.contains(t.title.toLowerCase()),
    );
    if (idx != -1) {
      _currentTrackIndex = idx;
    }
    if (autoPlay) _isPlaying = true;
    notifyListeners();
  }

  void nextTrack() {
    _currentTrackIndex = (_currentTrackIndex + 1) % catalogTracks.length;
    _playbackProgress = 0.0;
    _isPlaying = true;
    notifyListeners();
  }

  void previousTrack() {
    _currentTrackIndex =
        (_currentTrackIndex - 1 + catalogTracks.length) % catalogTracks.length;
    _playbackProgress = 0.0;
    _isPlaying = true;
    notifyListeners();
  }

  void seekToFraction(double fraction) {
    _playbackProgress = fraction.clamp(0.0, 1.0);
    notifyListeners();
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
  }

  void addSongToLibrary(String title) {
    final key = _normalizeSongKey(title);
    if (key.isEmpty || _savedSongs.contains(key)) return;
    _savedSongs.add(key);
    for (final t in catalogTracks) {
      if (_normalizeSongKey(t.title) == key) {
        _likedTrackIds.add(t.id);
      }
    }
    _likedSongsVaultCount++;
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

  // ---------------------------------------------------------------------------
  // 3. Data Saver (LITE / HQ) & Audio Quality State
  // ---------------------------------------------------------------------------
  bool _isLiteMode = true; // 'LITE' (true) vs 'HQ' (false) on Home
  String _playerQualityBadge = 'Best'; // 'Best' -> 'Normal' -> 'Lite'
  String _cellularStreamingQuality = 'balanced'; // 'saver' | 'balanced' | 'studio'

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
  // 6. Artist Hub (Follows) & MoMo Direct Tip / Micro-Pass State
  // ---------------------------------------------------------------------------
  final Set<String> _followedArtists = {};
  int _totalArtistBoostKwacha = 85;
  int _totalArtistsSupported = 14;
  String _activePassName = '7-Day Unlimited Commuter';
  String _activePassExpiry = '3 Days, 14 Hours';
  double _activePassRemainingFraction = 0.58;

  bool isArtistFollowed(String artistName) =>
      _followedArtists.contains(artistName);
  int get totalArtistBoostKwacha => _totalArtistBoostKwacha;
  int get totalArtistsSupported => _totalArtistsSupported;
  String get activePassName => _activePassName;
  String get activePassExpiry => _activePassExpiry;
  double get activePassRemainingFraction => _activePassRemainingFraction;

  void toggleFollowArtist(String artistName) {
    if (_followedArtists.contains(artistName)) {
      _followedArtists.remove(artistName);
    } else {
      _followedArtists.add(artistName);
    }
    notifyListeners();
  }

  void sendArtistMoMoTip(int kwachaAmount) {
    _totalArtistBoostKwacha += kwachaAmount;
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
    _queuedSongTitles = <String>[];
    _activeReleaseTitle = null;
    _likedSongsVaultCount = 142;
    _isLiteMode = true;
    _playerQualityBadge = 'Best';
    _cellularStreamingQuality = 'balanced';
    _isFmBroadcasting = true;
    _selectedStationIndex = 0;
    _isZeroDataOfflineOnly = true;
    _autoCacheOnWifi = true;
    _followedArtists.clear();
    _totalArtistBoostKwacha = 85;
    _totalArtistsSupported = 14;
    _activePassName = '7-Day Unlimited Commuter';
    _activePassExpiry = '3 Days, 14 Hours';
    _activePassRemainingFraction = 0.58;
    notifyListeners();
  }
}
