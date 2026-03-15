import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:feverdream_frontend/api/config.dart';
import 'package:feverdream_frontend/models/parent/parent_settings.dart';

class SettingsApi {
  SettingsApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<ParentSettings> getSettings(String userId) async {
    final uri = Uri.parse('$kBackendBaseUrl/parents/settings/$userId');
    final resp = await _client
        .get(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      return ParentSettings.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load settings (${resp.statusCode})');
  }

  Future<ParentSettings> updateSettings(
      String userId, Map<String, dynamic> patch) async {
    final uri = Uri.parse('$kBackendBaseUrl/parents/settings/$userId');
    final resp = await _client.patch(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode(patch),
    ).timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      return ParentSettings.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to update settings (${resp.statusCode})');
  }
}
