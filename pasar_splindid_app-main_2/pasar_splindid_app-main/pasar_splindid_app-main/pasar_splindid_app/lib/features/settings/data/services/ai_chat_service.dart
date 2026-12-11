import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AiChatService {
  AiChatService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri get _endpoint {
    const configuredUrl = String.fromEnvironment('CHAT_API_URL');
    if (configuredUrl.isNotEmpty) return Uri.parse(configuredUrl);

    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    return Uri.parse('http://$host:3000/api/chat');
  }

  Future<String> sendMessage(List<Map<String, String>> messages) async {
    final response = await _client
        .post(
          _endpoint,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'messages': messages}),
        )
        .timeout(const Duration(seconds: 60));

    final Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const AiChatException(
        'Server bantuan mengirim jawaban yang tidak bisa dibaca.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AiChatException(
        body['error'] as String? ?? 'Asisten AI belum bisa menjawab saat ini.',
      );
    }

    final reply = body['reply'];
    if (reply is! String || reply.trim().isEmpty) {
      throw const AiChatException('Asisten AI mengirim jawaban kosong.');
    }
    return reply.trim();
  }

  void close() => _client.close();
}

class AiChatException implements Exception {
  const AiChatException(this.message);
  final String message;

  @override
  String toString() => message;
}
