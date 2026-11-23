// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:convert';

bool get isFlutterTestEnv => false;

html.AudioElement? _webAudio;
void Function()? _onPlayingCb;
void Function()? _onWaitingCb;
void Function(String message)? _onErrorCb;

Future<String> httpGetText(
  Uri uri,
  Duration timeout, {
  Map<String, String> headers = const {},
}) async {
  final request = await html.HttpRequest.request(
    uri.toString(),
    method: 'GET',
    requestHeaders: {
      'Accept': 'application/json',
      ...headers,
    },
  ).timeout(timeout);

  final status = request.status ?? 0;
  if (status < 200 || status >= 300) {
    throw Exception('HTTP $status fetching ${uri.path}');
  }
  return request.responseText ?? '';
}

Future<String> httpPostJson(
  Uri uri,
  Map<String, dynamic> body,
  Duration timeout, {
  Map<String, String> headers = const {},
}) async {
  final request = await html.HttpRequest.request(
    uri.toString(),
    method: 'POST',
    sendData: jsonEncode(body),
    requestHeaders: {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=utf-8',
      ...headers,
    },
  ).timeout(timeout);

  final status = request.status ?? 0;
  final raw = request.responseText ?? '';
  if (status < 200 || status >= 300) {
    throw Exception('HTTP $status: $raw');
  }
  return raw;
}

html.AudioElement _ensureWebAudio() {
  final existing = _webAudio;
  if (existing != null) return existing;
  final audio = html.AudioElement()..preload = 'none';
  audio.onPlaying.listen((_) => _onPlayingCb?.call());
  audio.onWaiting.listen((_) => _onWaitingCb?.call());
  audio.onError.listen((_) {
    _onErrorCb?.call('Browser could not play this stream.');
  });
  _webAudio = audio;
  return audio;
}

void webAudioPlay(
  String url,
  double volume, {
  required void Function() onPlaying,
  required void Function() onWaiting,
  required void Function(String message) onError,
}) {
  _onPlayingCb = onPlaying;
  _onWaitingCb = onWaiting;
  _onErrorCb = onError;

  final audio = _ensureWebAudio();
  audio.pause();
  audio.src = url;
  audio.volume = volume.clamp(0.0, 1.0);
  audio.play().catchError((Object e) {
    _onErrorCb?.call('Playback blocked or stream unavailable.');
  });
}

void webAudioPause() {
  final audio = _webAudio;
  if (audio != null) {
    audio.pause();
    // Drop the buffered HTTP/HLS stream so resuming re-attaches at the live edge
    // instead of playing stale audio captured at pause time.
    audio.removeAttribute('src');
    audio.load();
  }
}

void webAudioResume(String liveUrl, double volume) {
  final audio = _ensureWebAudio();
  audio.pause();
  audio.src = liveUrl;
  audio.volume = volume.clamp(0.0, 1.0);
  audio.play().catchError((_) {});
}

void webAudioSetVolume(double volume) {
  if (_webAudio != null) {
    _webAudio!.volume = volume.clamp(0.0, 1.0);
  }
}

void webAudioStop() {
  final audio = _webAudio;
  if (audio != null) {
    audio.pause();
    audio.src = '';
  }
}

void webMediaSessionUpdate({
  required String title,
  required String artist,
  required String album,
  required String artworkUrl,
  required bool isPlaying,
  required bool isLive,
  required double durationSeconds,
  required double positionSeconds,
  required void Function() onPlay,
  required void Function() onPause,
  required void Function() onNext,
  required void Function() onPrevious,
  required void Function() onStop,
  required void Function(double seconds) onSeekSeconds,
}) {
  try {
    final session = html.window.navigator.mediaSession;
    if (session == null) return;
    final artworkList = artworkUrl.isNotEmpty
        ? <Map<String, String>>[
            <String, String>{'src': artworkUrl, 'sizes': '512x512'},
          ]
        : const <Map<String, String>>[];
    session.metadata = html.MediaMetadata(<String, dynamic>{
      'title': title,
      'artist': isLive ? '$artist • LIVE' : artist,
      'album': album,
      if (artworkList.isNotEmpty) 'artwork': artworkList,
    });
    session.playbackState = isPlaying ? 'playing' : 'paused';
    session.setActionHandler('play', () => onPlay());
    session.setActionHandler('pause', () => onPause());
    session.setActionHandler('previoustrack', () => onPrevious());
    session.setActionHandler('nexttrack', () => onNext());
    session.setActionHandler('stop', () => onStop());
    if (!isLive && durationSeconds > 0) {
      session.setActionHandler('seekbackward', () {
        onSeekSeconds((positionSeconds - 15).clamp(0.0, durationSeconds));
      });
      session.setActionHandler('seekforward', () {
        onSeekSeconds((positionSeconds + 15).clamp(0.0, durationSeconds));
      });
    } else {
      session.setActionHandler('seekbackward', null);
      session.setActionHandler('seekforward', null);
    }
  } catch (_) {
    // Ignore when browser MediaSession API is restricted or unavailable.
  }
}

void webMediaSessionClear() {
  try {
    final session = html.window.navigator.mediaSession;
    if (session == null) return;
    session.metadata = null;
    session.playbackState = 'none';
  } catch (_) {}
}
