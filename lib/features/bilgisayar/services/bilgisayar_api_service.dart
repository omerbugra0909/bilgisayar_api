import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/bilgisayar.dart';

class BilgisayarApiService {
  BilgisayarApiService({http.Client? client}) : _client = client ?? http.Client();

  static const String _baseUrlFromEnv = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const String _apiPath = String.fromEnvironment(
    'API_PATH',
    defaultValue: '/api/BilgisayarApi',
  );

  final http.Client _client;
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };

  String get baseUrl => _baseUrlFromEnv.isNotEmpty ? _baseUrlFromEnv : _defaultBaseUrl();

  String get apiPath => _apiPath;

  Uri _buildUri([String? pathSuffix]) {
    final currentBaseUrl = baseUrl;
    final normalizedBase = currentBaseUrl.endsWith('/')
        ? currentBaseUrl.substring(0, currentBaseUrl.length - 1)
        : currentBaseUrl;
    final normalizedPath = _apiPath.startsWith('/') ? _apiPath : '/$_apiPath';
    final suffix = pathSuffix == null ? '' : '/$pathSuffix';
    return Uri.parse('$normalizedBase$normalizedPath$suffix');
  }

  String _defaultBaseUrl() {
    if (kIsWeb) {
      return 'http://localhost:5236';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:5236';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return 'http://localhost:5236';
      case TargetPlatform.fuchsia:
        return 'http://localhost:5236';
    }
  }

  Future<List<Bilgisayar>> fetchBilgisayarlar() async {
    final response = await _client.get(_buildUri());

    if (response.statusCode != 200) {
      throw Exception('Liste alinamadi: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Beklenmeyen liste formati alindi.');
    }

    return decoded
        .map((item) => Bilgisayar.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Bilgisayar> fetchBilgisayarById(int id) async {
    final response = await _client.get(_buildUri('$id'));

    if (response.statusCode != 200) {
      throw Exception('Kayit alinamadi: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Beklenmeyen kayit formati alindi.');
    }

    return Bilgisayar.fromJson(decoded);
  }

  Future<Bilgisayar> createBilgisayar(Bilgisayar bilgisayar) async {
    final response = await _client.post(
      _buildUri(),
      headers: _jsonHeaders,
      body: jsonEncode(bilgisayar.toJson()),
    );

    if (response.statusCode != 201) {
      throw Exception('Kayit eklenemedi: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Beklenmeyen ekleme cevabi alindi.');
    }

    return Bilgisayar.fromJson(decoded);
  }

  Future<void> updateBilgisayar(Bilgisayar bilgisayar) async {
    final response = await _client.put(
      _buildUri('${bilgisayar.id}'),
      headers: _jsonHeaders,
      body: jsonEncode(bilgisayar.toJson()),
    );

    if (response.statusCode != 204) {
      throw Exception('Kayit guncellenemedi: ${response.statusCode}');
    }
  }

  Future<void> deleteBilgisayar(int id) async {
    final response = await _client.delete(_buildUri('$id'));

    if (response.statusCode != 204) {
      throw Exception('Kayit silinemedi: ${response.statusCode}');
    }
  }
}
