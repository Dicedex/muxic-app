import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'radio_http_client.dart';

/// Supported media surfaces for the OS notification / lock-screen player.
enum DundaMediaKind {
  music,
  radio,
  podcast,
}

/// Snapshot of what the system media notification (Android MediaStyle / iOS
/// Now Playing / Web MediaSession) should currently display.
@immutable
class DundaMediaNotificationState {
  final DundaMediaKind kind;
  final String id;
  final String title;
  final String subtitle;
  final String collectionLabel;
  final String artworkUrl;
  final bool isPlaying;
  final bool isBuffering;
  final bool isLive;
  final bool isFavorite;
  final int durationMs;
  final int positionMs;
  final double playbackRate;

  const DundaMediaNotificationState({
    required this.kind,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.collectionLabel,
    required this.artworkUrl,
    required this.isPlaying,
    this.isBuffering = false,
    this.isLive = false,
    this.isFavorite = false,
    this.durationMs = 0,
    this.positionMs = 0,
    this.playbackRate = 1.0,
  });

  Map<String, dynamic> toChannelMap() => <String, dynamic>{
        'kind': kind.name,
        'id': id,
        'title': title,
        'artist': subtitle,
        'album': collectionLabel,
        'artworkUrl': artworkUrl,
        'isPlaying': isPlaying,
        'isBuffering': isBuffering,
        'isLive': isLive,
        'isFavorite': isFavorite,
        'durationMs': durationMs,
        'positionMs': positionMs,
        'playbackRate': playbackRate,
      };
}

/// Bridges active Music, Live Radio, and Podcast playback with the platform's
/// Spotify / Apple Music style Media Notification & Lock Screen Controls:
/// - Android: Foreground `MediaStyle` Notification + `MediaSession` (artwork,
///   seek bar / live badge, Previous, Play/Pause, Next, and Favorite heart).
/// - iOS: `MPNowPlayingInfoCenter` + `MPRemoteCommandCenter`.
/// - Web: Browser `navigator.mediaSession` lock/media hub controls.
class DundaMediaNotificationService extends ChangeNotifier {
  DundaMediaNotificationService._() {
    _channel.setMethodCallHandler(_handleNativeCommand);
  }

  static final DundaMediaNotificationService instance =
      DundaMediaNotificationService._();

  static const MethodChannel _channel =
      MethodChannel('com.example.muxic_app/media_notification');

  DundaMediaNotificationState? _current;
  DundaMediaNotificationState? get current => _current;

  VoidCallback? _onPlay;
  VoidCallback? _onPause;
  VoidCallback? _onNext;
  VoidCallback? _onPrevious;
  VoidCallback? _onStop;
  VoidCallback? _onToggleFavorite;
  ValueChanged<Duration>? _onSeekTo;

  /// Registers command callbacks for whichever media player (Music, Radio, or
  /// Podcast) currently owns the OS notification card, and pushes metadata.
  Future<void> showOrUpdate(
    DundaMediaNotificationState state, {
    required VoidCallback onPlay,
    required VoidCallback onPause,
    required VoidCallback onNext,
    required VoidCallback onPrevious,
    VoidCallback? onStop,
    VoidCallback? onToggleFavorite,
    ValueChanged<Duration>? onSeekTo,
  }) async {
    _current = state;
    _onPlay = onPlay;
    _onPause = onPause;
    _onNext = onNext;
    _onPrevious = onPrevious;
    _onStop = onStop;
    _onToggleFavorite = onToggleFavorite;
    _onSeekTo = onSeekTo;
    notifyListeners();

    if (kIsWeb) {
      webMediaSessionUpdate(
        title: state.title,
        artist: state.subtitle,
        album: state.collectionLabel,
        artworkUrl: state.artworkUrl,
        isPlaying: state.isPlaying,
        isLive: state.isLive,
        durationSeconds: state.durationMs / 1000.0,
        positionSeconds: state.positionMs / 1000.0,
        onPlay: () => dispatchCommand('play'),
        onPause: () => dispatchCommand('pause'),
        onNext: () => dispatchCommand('next'),
        onPrevious: () => dispatchCommand('previous'),
        onStop: () => dispatchCommand('stop'),
        onSeekSeconds: (sec) => dispatchCommand(
          'seekTo',
          arguments: <String, dynamic>{'positionMs': (sec * 1000).round()},
        ),
      );
      return;
    }

    if (isFlutterTestEnv) return;

    try {
      await _channel.invokeMethod<void>('updateMediaState', state.toChannelMap());
    } on MissingPluginException {
      // Host platform without native notification channel (e.g., Windows desktop).
    } catch (e) {
      debugPrint('Media notification update warning: $e');
    }
  }

  /// Clears the OS media notification card and resets registered handlers.
  Future<void> clear() async {
    _current = null;
    _onPlay = null;
    _onPause = null;
    _onNext = null;
    _onPrevious = null;
    _onStop = null;
    _onToggleFavorite = null;
    _onSeekTo = null;
    notifyListeners();

    if (kIsWeb) {
      webMediaSessionClear();
      return;
    }
    if (isFlutterTestEnv) return;

    try {
      await _channel.invokeMethod<void>('clearMediaState');
    } on MissingPluginException {
      // Ignore on unsupported desktop targets.
    } catch (e) {
      debugPrint('Media notification clear warning: $e');
    }
  }

  /// Dispatches a remote command from OS notification buttons, lock screen,
  /// Bluetooth headset controls, or tests.
  void dispatchCommand(String command, {Map<String, dynamic>? arguments}) {
    switch (command) {
      case 'play':
        _onPlay?.call();
        break;
      case 'pause':
        _onPause?.call();
        break;
      case 'togglePlayPause':
        if (_current?.isPlaying == true) {
          _onPause?.call();
        } else {
          _onPlay?.call();
        }
        break;
      case 'next':
        _onNext?.call();
        break;
      case 'previous':
        _onPrevious?.call();
        break;
      case 'stop':
        _onStop?.call();
        break;
      case 'toggleFavorite':
        _onToggleFavorite?.call();
        break;
      case 'seekTo':
        if (_current?.isLive == true) return;
        final rawMs = arguments?['positionMs'];
        if (rawMs is num) {
          _onSeekTo?.call(Duration(milliseconds: rawMs.toInt()));
        }
        break;
    }
  }

  Future<void> _handleNativeCommand(MethodCall call) async {
    final args = call.arguments is Map
        ? Map<String, dynamic>.from(call.arguments as Map)
        : null;
    dispatchCommand(call.method, arguments: args);
  }
}
