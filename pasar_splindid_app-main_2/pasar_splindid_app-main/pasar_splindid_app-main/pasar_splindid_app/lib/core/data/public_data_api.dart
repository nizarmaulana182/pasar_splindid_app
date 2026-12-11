import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class PublicDataRecord {
  const PublicDataRecord({required this.id, required this.data});

  final String id;
  final Map<String, dynamic> data;
}

class PublicDataApi {
  PublicDataApi({http.Client? client}) : _client = client ?? http.Client();

  static const _configuredBaseUrl = String.fromEnvironment(
    'SPLENDID_API_BASE_URL',
  );

  final http.Client _client;

  String get _apiBaseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    }
    if (kIsWeb) return 'http://localhost:4000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:4000/api';
    }
    return 'http://127.0.0.1:4000/api';
  }

  Stream<List<PublicDataRecord>> watchCollection(String collection) async* {
    yield await _fetchCollection(collection);
    await for (final records in Stream.periodic(const Duration(seconds: 3))
        .asyncMap((_) => _fetchCollection(collection))) {
      yield records;
    }
  }

  Future<List<PublicDataRecord>> _fetchCollection(String collection) async {
    final url = '$_apiBaseUrl/public/${Uri.encodeComponent(collection)}';
    final response = await _client
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Data aplikasi gagal dimuat (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
      throw const FormatException('Respons data aplikasi tidak valid.');
    }

    final mediaOrigin = Uri.parse(_apiBaseUrl).origin;
    return (decoded['data'] as List)
        .whereType<Map>()
        .map((item) {
          final data = Map<String, dynamic>.from(item);
          _makeMediaUrlsAbsolute(data, mediaOrigin);
          return PublicDataRecord(
            id: data['id']?.toString() ?? '',
            data: Map<String, dynamic>.unmodifiable(data),
          );
        })
        .toList(growable: false);
  }

  void _makeMediaUrlsAbsolute(Map<String, dynamic> data, String origin) {
    for (final field in const [
      'imageUrl',
      'image_url',
      'image',
      'photoUrl',
      'photo_url',
      'photo',
      'gambar',
      'foto',
    ]) {
      final value = data[field];
      if (value is String && value.startsWith('/api/media/')) {
        data[field] = '$origin$value';
      }
    }
  }

  void close() => _client.close();
}

bool isPubliclyActive(Map<String, dynamic> data) {
  if (data['isActive'] == false || data['active'] == false || data['enabled'] == false) {
    return false;
  }
  final status = data['status']?.toString().trim().toLowerCase() ?? '';
  return status.isEmpty ||
      status == 'aktif' ||
      status == 'active' ||
      status == 'published';
}
