import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:feverdream_frontend/api/config.dart';
import 'package:feverdream_frontend/models/child/child_event.dart';

class EventApi {
  EventApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<ChildEvent>> getEvents(int childId) async {
    final uri = Uri.parse('$kBackendBaseUrl/events/child/$childId');
    final resp = await _client
        .get(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      final list = jsonDecode(resp.body) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(ChildEvent.fromJson)
          .toList();
    }
    throw Exception('Failed to load events (${resp.statusCode})');
  }

  Future<void> createEvent(ChildEvent event) async {
    final uri = Uri.parse('$kBackendBaseUrl/events/');
    final resp = await _client.post(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode(event.toJson()),
    ).timeout(kApiTimeout);
    if (resp.statusCode != 200 && resp.statusCode != 201) {
      throw Exception('Failed to create event (${resp.statusCode})');
    }
  }
}
