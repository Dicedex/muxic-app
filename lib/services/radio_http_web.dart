// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

bool get isFlutterTestEnv => false;

html.AudioElement? _webAudio;
void Function()? _onPlayingCb;
void Function()? _onWaitingCb;
void Function(String message)? _onErrorCb;

Future<String> httpGetText(Uri uri, Duration timeout) async {
  final request = await html.HttpRequest.request(
    uri.toString(),
    method: 'GET',
    requestHeaders: const {'Accept': 'application/json'},
  ).timeout(timeout);

  final status = request.status ?? 0;
  if (status < 200 || status >= 300) {
    throw Exception('HTTP $status fetching ${uri.path}');
  }
  return request.responseText ?? '';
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
