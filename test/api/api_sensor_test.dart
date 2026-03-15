import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/api/sensor_api.dart';
import 'package:feverdream_frontend/models/sensor/sensor.dart';

import '../helpers/mock_http.dart';

void main() {
  // ── getSensor ─────────────────────────────────────────────────────────────
  group('SensorApi.getSensor', () {
    test('returns Sensor on 200', () async {
      final api = SensorApi(
        client: MockHttpClient(
          onSend: (_) async => jsonResponse(_sensorJson(1), 200),
        ),
      );
      final result = await api.getSensor(1);
      expect(result, isA<Sensor>());
      expect(result.id, 1);
      expect(result.hardwareId, 'HW-001');
    });

    test('throws on error status', () async {
      final api = SensorApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 404)),
      );
      expect(() => api.getSensor(1), throwsA(isA<Exception>()));
    });
  });

  // ── getSensorsForChild ────────────────────────────────────────────────────
  group('SensorApi.getSensorsForChild', () {
    test('returns list of Sensor on 200', () async {
      final api = SensorApi(
        client: MockHttpClient(
          onSend: (_) async =>
              jsonResponse([_sensorJson(1), _sensorJson(2)], 200),
        ),
      );
      final result = await api.getSensorsForChild(5);
      expect(result, isA<List<Sensor>>());
      expect(result.length, 2);
    });

    test('sends child_id as query parameter', () async {
      final api = SensorApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.url.queryParameters['child_id'], '5');
            return jsonResponse([], 200);
          },
        ),
      );
      await api.getSensorsForChild(5);
    });

    test('throws on error status', () async {
      final api = SensorApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.getSensorsForChild(1), throwsA(isA<Exception>()));
    });
  });

  // ── pairSensor ────────────────────────────────────────────────────────────
  group('SensorApi.pairSensor', () {
    test('completes on 200', () async {
      final api = SensorApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 200)),
      );
      await expectLater(api.pairSensor(1, 5), completes);
    });

    test('sends child_id in body', () async {
      final api = SensorApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'POST');
            final body = jsonDecode(await req.finalize().bytesToString())
                as Map<String, dynamic>;
            expect(body['child_id'], 5);
            return stringResponse('', 200);
          },
        ),
      );
      await api.pairSensor(1, 5);
    });

    test('throws on error status', () async {
      final api = SensorApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.pairSensor(1, 5), throwsA(isA<Exception>()));
    });
  });

  // ── unpairSensor ──────────────────────────────────────────────────────────
  group('SensorApi.unpairSensor', () {
    test('completes on 200', () async {
      final api = SensorApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 200)),
      );
      await expectLater(api.unpairSensor(1), completes);
    });

    test('throws on error status', () async {
      final api = SensorApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.unpairSensor(1), throwsA(isA<Exception>()));
    });
  });
}

// ── helpers ───────────────────────────────────────────────────────────────────

Map<String, dynamic> _sensorJson(int id) => {
      'id': id,
      'name': 'Sensor $id',
      'hardware_id': 'HW-001',
      'is_active': true,
    };
