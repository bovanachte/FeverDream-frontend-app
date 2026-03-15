import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:feverdream_frontend/api/config.dart';
import 'package:feverdream_frontend/models/sensor/sensor.dart';

class SensorApi {
  SensorApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<void> updateSensor(int sensorId, Map<String, dynamic> patch) async {
    final uri = Uri.parse('$kBackendBaseUrl/sensors/$sensorId');
    final resp = await _client.patch(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode(patch),
    ).timeout(kApiTimeout);
    if (resp.statusCode != 200) {
      throw Exception('Failed to update sensor (${resp.statusCode})');
    }
  }

  /// Fetch a single sensor by ID
  Future<Sensor> getSensor(int sensorId) async {
    final uri = Uri.parse('$kBackendBaseUrl/sensors/$sensorId');
    final resp = await _client
        .get(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      return Sensor.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load sensor (${resp.statusCode})');
  }

  /// Fetch all sensors linked to a child
  Future<List<Sensor>> getSensorsForChild(int childId) async {
    final uri =
        Uri.parse('$kCompanionBaseUrl/sensors/').replace(queryParameters: {
      'child_id': childId.toString(),
    });
    final resp = await _client
        .get(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      final list = jsonDecode(resp.body) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(Sensor.fromJson)
          .toList();
    }
    throw Exception('Failed to load sensors for child (${resp.statusCode})');
  }

  /// Fetch all available sensors from the companion service
  Future<List<Sensor>> getAllSensors() async {
    final uri = Uri.parse('$kCompanionBaseUrl/sensors/');
    final resp = await _client
        .get(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      final list = jsonDecode(resp.body) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(Sensor.fromJson)
          .toList();
    }
    throw Exception('Failed to load sensors (${resp.statusCode})');
  }

  /// Pair a sensor with a child via the companion service
  Future<void> pairSensor(int sensorId, int childId) async {
    final uri = Uri.parse('$kCompanionBaseUrl/sensors/$sensorId/pair');
    final resp = await _client.post(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode({'child_id': childId}),
    ).timeout(kApiTimeout);
    if (resp.statusCode != 200 && resp.statusCode != 201) {
      throw Exception('Failed to pair sensor (${resp.statusCode})');
    }
  }

  /// Unpair a sensor from its child via the companion service
  Future<void> unpairSensor(int sensorId) async {
    final uri = Uri.parse('$kCompanionBaseUrl/sensors/$sensorId/unpair');
    final resp = await _client
        .post(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode != 200 && resp.statusCode != 204) {
      throw Exception('Failed to unpair sensor (${resp.statusCode})');
    }
  }
}
