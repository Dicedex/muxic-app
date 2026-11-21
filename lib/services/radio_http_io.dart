import 'dart:convert';
import 'dart:io';

bool get isFlutterTestEnv => Platform.environment.containsKey('FLUTTER_TEST');

Future<String> httpGetText(Uri uri, Duration timeout) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final request = await client.getUrl(uri).timeout(timeout);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
    request.headers.set(HttpHeaders.userAgentHeader, 'DundaMusic/1.0');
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
