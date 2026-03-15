import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:feverdream_frontend/api/config.dart';
import 'package:feverdream_frontend/models/sensor/temperature_reading.dart';
import 'package:feverdream_frontend/models/sensor/temperature_request.dart';

class TemperatureApi {
  TemperatureApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<TemperatureReading>> getReadings(int childId) async {
    final uri = Uri.parse('$kBackendBaseUrl/temperature/child/$childId');
    final resp = await _client
        .get(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      final list = jsonDecode(resp.body) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(TemperatureReading.fromJson)
          .toList();
    }
    throw Exception('Failed to load temperature readings (${resp.statusCode})');
  }

  Future<void> addReading(TemperatureRequest request) async {
    final uri = Uri.parse('$kBackendBaseUrl/temperature/');
    final resp = await _client.post(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode(request.toJson()),
    ).timeout(kApiTimeout);
    if (resp.statusCode != 200 && resp.statusCode != 201) {
      throw Exception(
          'Failed to add temperature reading (${resp.statusCode})');
    }
  }
}
