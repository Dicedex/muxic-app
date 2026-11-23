import 'dart:convert';
import 'dart:io';

bool get isFlutterTestEnv => Platform.environment.containsKey('FLUTTER_TEST');

Future<String> httpGetText(
  Uri uri,
  Duration timeout, {
  Map<String, String> headers = const {},
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final request = await client.getUrl(uri).timeout(timeout);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
    request.headers.set(HttpHeaders.userAgentHeader, 'DundaMusic/1.0');
    headers.forEach((key, value) {
      request.headers.set(key, value);
    });
    final response = await request.close().timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'HTTP ${response.statusCode} fetching ${uri.path}',
        uri: uri,
      );
    }
    return await response.transform(utf8.decoder).join().timeout(timeout);
  } finally {
    client.close(force: true);
  }
}

Future<String> httpPostJson(
  Uri uri,
  Map<String, dynamic> body,
  Duration timeout, {
  Map<String, String> headers = const {},
}) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final request = await client.postUrl(uri).timeout(timeout);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers
        .set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
    request.headers.set(HttpHeaders.userAgentHeader, 'DundaMusic/1.0');
    headers.forEach((key, value) {
      request.headers.set(key, value);
    });
    request.add(utf8.encode(jsonEncode(body)));
    final response = await request.close().timeout(timeout);
    final raw = await response.transform(utf8.decoder).join().timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'HTTP ${response.statusCode}: $raw',
        uri: uri,
      );
    }
    return raw;
  } finally {
    client.close(force: true);
  }
}

void webAudioPlay(
  String url,
  double volume, {
  required void Function() onPlaying,
  required void Function() onWaiting,
  required void Function(String message) onError,
}) {}

void webAudioPause() {}

void webAudioResume(String liveUrl, double volume) {}

void webAudioSetVolume(double volume) {}

void webAudioStop() {}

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
}) {}

void webMediaSessionClear() {}
