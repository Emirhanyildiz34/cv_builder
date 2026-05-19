import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String _defaultHost = 'http://10.0.2.2:8000';
  static const String _envHost =
      String.fromEnvironment('API_HOST', defaultValue: _defaultHost);

  static const List<String> _fallbackHosts = [
    'http://127.0.0.1:8000',
    'http://localhost:8000',
    _envHost,
  ];

  // Token storage key
  static const String _tokenKey = 'api_token';

  String? _activeHost;
  String? _apiToken;

  /// Uygulama başlangıcında token'ı diskten yükle
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _apiToken = prefs.getString(_tokenKey);
  }

  /// Token'ı diske kaydet
  Future<void> _saveToken(String token) async {
    _apiToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Token'ı temizle (logout)
  Future<void> _clearToken() async {
    _apiToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// Login durumunu kontrol et
  bool get isLoggedIn => _apiToken != null && _apiToken!.isNotEmpty;

  /// Authorization header'ı ile request yap
  Map<String, String> get _authHeaders {
    if (_apiToken != null) {
      return {'Authorization': 'Bearer $_apiToken'};
    }
    return {};
  }

  List<String> get _hostsToTry {
    final ordered = <String>[];
    if (_activeHost != null) ordered.add(_activeHost!);
    for (final host in _fallbackHosts) {
      if (!ordered.contains(host)) ordered.add(host);
    }
    return ordered;
  }

  Uri _apiUri(String host, String path) => Uri.parse('$host$path');

  Future<http.Response> _requestWithFallback(
    Future<http.Response> Function(Uri uri) request,
    String path, {
    Duration timeout = const Duration(seconds: 20),
  }) async {
    Exception? lastError;

    for (final host in _hostsToTry) {
      final uri = _apiUri(host, path);
      try {
        final response =
            await request(uri).timeout(timeout);
        if (response.statusCode < 500) {
          _activeHost = host;
          return response;
        }
        lastError = Exception('Sunucu hatasi (${response.statusCode})');
      } on TimeoutException {
        lastError = TimeoutException('Zaman asimi');
      } catch (e) {
        lastError = Exception(e.toString());
      }
    }

    throw Exception(
      'API baglantisi kurulamadi. Sunucunun acik oldugunu kontrol edin. '
      'Denenen adresler: ${_hostsToTry.join(', ')}. Son hata: ${lastError ?? 'bilinmiyor'}',
    );
  }

  // ─── AUTH ───────────────────────────────────────────────────────────────────

  /// Email + password ile giriş yap
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _requestWithFallback(
      (uri) => http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      ),
      '/api/login',
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['token'] != null) {
        await _saveToken(data['token']);
      }
      return data;
    }
    if (response.statusCode == 401) {
      throw Exception('E-posta veya şifre hatalı.');
    }
    throw Exception('Giriş yapılamadı (${response.statusCode})');
  }

  /// Yeni hesap oluştur
  Future<Map<String, dynamic>> register(
      String fullName, String email, String password) async {
    final response = await _requestWithFallback(
      (uri) => http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(
            {'full_name': fullName, 'email': email, 'password': password}),
      ),
      '/api/register',
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = json.decode(response.body);
      if (data['token'] != null) {
        await _saveToken(data['token']);
      }
      return data;
    }
    if (response.statusCode == 409) {
      throw Exception('Bu e-posta adresi zaten kayıtlı.');
    }
    throw Exception('Kayıt olunamadı (${response.statusCode})');
  }

  /// Çıkış yap
  Future<void> logout() async {
    try {
      await _requestWithFallback(
        (uri) => http.post(uri, headers: _authHeaders),
        '/api/logout',
      );
    } catch (_) {}
    await _clearToken();
    _activeHost = null;
  }

  // ─── CV ─────────────────────────────────────────────────────────────────────

  Future<List<dynamic>> fetchCVs() async {
    final response = await _requestWithFallback(
      (uri) => http.get(uri, headers: _authHeaders),
      '/api/cvs',
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    if (response.statusCode == 401) {
      await _clearToken();
      throw Exception('Oturum süresi doldu. Lütfen tekrar giriş yapın.');
    }
    throw Exception('CV listesi alinamadi (${response.statusCode})');
  }

  Future<Map<String, dynamic>> fetchCVDetail(int id) async {
    final response = await _requestWithFallback(
      (uri) => http.get(uri, headers: _authHeaders),
      '/api/cvs/$id',
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    if (response.statusCode == 401) {
      await _clearToken();
      throw Exception('Oturum süresi doldu. Lütfen tekrar giriş yapın.');
    }
    throw Exception('CV detayi alinamadi (${response.statusCode})');
  }

  Future<Map<String, dynamic>> processLinkedIn(String url) async {
    // Form verisi gönderimi (x-www-form-urlencoded)
    final headers = {
      'Content-Type': 'application/x-www-form-urlencoded',
      ..._authHeaders,
    };
    final response = await _requestWithFallback(
      (uri) => http.post(
        uri,
        headers: headers,
        body: {'linkedin_url': url},
      ),
      '/api/linkedin/process',
      timeout: const Duration(minutes: 3),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    if (response.statusCode == 401) {
      await _clearToken();
      throw Exception('Oturum süresi doldu. Lütfen tekrar giriş yapın.');
    }
    throw Exception('LinkedIn profili islenemedi (${response.statusCode})');
  }

  Future<bool> deleteCV(int id) async {
    final response = await _requestWithFallback(
      (uri) => http.delete(uri, headers: _authHeaders),
      '/api/cvs/$id',
    );
    if (response.statusCode == 401) {
      await _clearToken();
    }
    return response.statusCode == 200;
  }

  Future<bool> updateCV(int id, Map<String, dynamic> data) async {
    final headers = {
      'Content-Type': 'application/json',
      ..._authHeaders,
    };
    final response = await _requestWithFallback(
      (uri) => http.put(
        uri,
        headers: headers,
        body: json.encode(data),
      ),
      '/api/cvs/$id',
    );
    if (response.statusCode == 401) {
      await _clearToken();
    }
    return response.statusCode == 200;
  }

  String getPdfUrl(int id) {
    final host = _activeHost ?? _envHost;
    return '$host/cv/$id/pdf';
  }
}
