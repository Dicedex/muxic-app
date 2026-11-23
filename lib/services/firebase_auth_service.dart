import 'dart:convert';
import 'radio_http_client.dart';

class FirebaseAuthSession {
  final String uid;
  final String email;
  final String displayName;
  final String idToken;
  final String refreshToken;
  final DateTime expiresAt;

  const FirebaseAuthSession({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.idToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

class FirebaseAuthException implements Exception {
  final String code;
  final String message;

  const FirebaseAuthException(this.code, this.message);

  @override
  String toString() => 'FirebaseAuthException($code): $message';
}

/// Firebase Auth ONLY client bound to project `dunda-music-63832`.
/// All app data, catalog, Spotify proxy, radio, and Artist Portal endpoints
/// live on Cloudflare Workers rather than Firestore or Firebase Storage.
class FirebaseAuthService {
  static const String projectId = 'dunda-music-63832';
  static const String projectNumber = '856518659488';
  static const String androidPackageName = 'com.dundamusic.app';
  static const String androidMobileSdkAppId =
      '1:856518659488:android:0131935f1601f4f5c4a8c5';
  static const String webOAuthClientId =
      '856518659488-0mu1ie3sdpq9eshnk28pjok8b2v0s4p9.apps.googleusercontent.com';
  static const String apiKey = String.fromEnvironment(
    'FIREBASE_AUTH_API_KEY',
    defaultValue: 'AIzaSyAli9iuMhiTKPaQbwu8d6MssIR4ab-vTUo',
  );

  static const String _identityBaseUrl =
      'https://identitytoolkit.googleapis.com/v1';

  static final FirebaseAuthService instance = FirebaseAuthService();

  final Duration timeout;
  final Future<String> Function(
    Uri uri,
    Map<String, dynamic> body,
    Duration timeout, {
    Map<String, String> headers,
  }) _postJson;

  FirebaseAuthSession? _session;

  FirebaseAuthService({
    this.timeout = const Duration(seconds: 10),
    Future<String> Function(
      Uri uri,
      Map<String, dynamic> body,
      Duration timeout, {
      Map<String, String> headers,
    })?
        httpPost,
  }) : _postJson = httpPost ?? httpPostJson;

  FirebaseAuthSession? get currentSession => _session;
  bool get hasValidSession => _session != null && !_session!.isExpired;

  void clearSession() {
    _session = null;
  }

  static String _readableErrorMessage(String code) {
    switch (code) {
      case 'EMAIL_NOT_FOUND':
      case 'INVALID_LOGIN_CREDENTIALS':
      case 'INVALID_PASSWORD':
        return 'Incorrect email or password.';
      case 'EMAIL_EXISTS':
        return 'An account with this email already exists.';
      case 'WEAK_PASSWORD':
        return 'Password must be at least 6 characters.';
      case 'INVALID_EMAIL':
        return 'Please enter a valid email address.';
      case 'USER_DISABLED':
        return 'This account has been disabled.';
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
        return 'Too many attempts. Please try again shortly.';
      default:
        return code.isEmpty ? 'Authentication failed.' : code;
    }
  }

  static Never _throwFromErrorText(Object err) {
    final text = err.toString();
    final jsonStart = text.indexOf('{');
    if (jsonStart != -1) {
      try {
        final parsed = jsonDecode(text.substring(jsonStart));
        if (parsed is Map && parsed['error'] is Map) {
          final errMap = parsed['error'] as Map;
          final rawCode =
              (errMap['message'] ?? '').toString().split(':').first.trim();
          throw FirebaseAuthException(
            rawCode,
            _readableErrorMessage(rawCode),
          );
        }
      } catch (e) {
        if (e is FirebaseAuthException) rethrow;
      }
    }
    throw FirebaseAuthException('AUTH_ERROR', text);
  }

  FirebaseAuthSession _parseSessionPayload(
    String rawBody, {
    String fallbackName = '',
  }) {
    final map = Map<String, dynamic>.from(jsonDecode(rawBody) as Map);
    final expiresSec =
        int.tryParse((map['expiresIn'] ?? '3600').toString()) ?? 3600;
    final session = FirebaseAuthSession(
      uid: (map['localId'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      displayName: (map['displayName'] ?? fallbackName).toString(),
      idToken: (map['idToken'] ?? '').toString(),
      refreshToken: (map['refreshToken'] ?? '').toString(),
      expiresAt: DateTime.now().add(Duration(seconds: expiresSec)),
    );
    _session = session;
    return session;
  }

  Future<FirebaseAuthSession> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse(
      '$_identityBaseUrl/accounts:signInWithPassword?key=$apiKey',
    );
    try {
      final raw = await _postJson(
        uri,
        {
          'email': email.trim(),
          'password': password,
          'returnSecureToken': true,
        },
        timeout,
      );
      return _parseSessionPayload(raw);
    } catch (e) {
      if (e is FirebaseAuthException) rethrow;
      _throwFromErrorText(e);
    }
  }

  Future<FirebaseAuthSession> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String displayName = '',
  }) async {
    final uri = Uri.parse('$_identityBaseUrl/accounts:signUp?key=$apiKey');
    try {
      final raw = await _postJson(
        uri,
        {
          'email': email.trim(),
          'password': password,
          'returnSecureToken': true,
        },
        timeout,
      );
      final session = _parseSessionPayload(raw, fallbackName: displayName);
      if (displayName.trim().isNotEmpty && session.idToken.isNotEmpty) {
        try {
          await _postJson(
            Uri.parse('$_identityBaseUrl/accounts:update?key=$apiKey'),
            {
              'idToken': session.idToken,
              'displayName': displayName.trim(),
              'returnSecureToken': false,
            },
            timeout,
          );
        } catch (_) {}
      }
      return session;
    } catch (e) {
      if (e is FirebaseAuthException) rethrow;
      _throwFromErrorText(e);
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final uri = Uri.parse('$_identityBaseUrl/accounts:sendOobCode?key=$apiKey');
    try {
      await _postJson(
        uri,
        {
          'requestType': 'PASSWORD_RESET',
          'email': email.trim(),
        },
        timeout,
      );
    } catch (e) {
      if (e is FirebaseAuthException) rethrow;
      _throwFromErrorText(e);
    }
  }
}
