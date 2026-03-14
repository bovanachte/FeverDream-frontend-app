import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:feverdream_frontend/api/config.dart';

class ChatbotApi {
  ChatbotApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Sends [message] to the chatbot and returns the bot's reply.
  /// Throws on network failure or unexpected status code.
  Future<String> sendMessage(String userId, String message) async {
    final uri = Uri.parse('$kBackendBaseUrl/chatbot/message');
    final resp = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'user_id': userId, 'message': message}),
        )
        .timeout(const Duration(seconds: 15));
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return data['response'] as String? ??
          data['message'] as String? ??
          'No response';
    }
    throw Exception('Chatbot error (${resp.statusCode})');
  }
}
