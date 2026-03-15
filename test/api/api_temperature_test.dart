import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/api/temperature_api.dart';
import 'package:feverdream_frontend/models/sensor/measurement_type.dart';
import 'package:feverdream_frontend/models/sensor/temperature_reading.dart';
import 'package:feverdream_frontend/models/sensor/temperature_request.dart';

import '../helpers/mock_http.dart';

void main() {
  // ── getReadings ───────────────────────────────────────────────────────────
  group('TemperatureApi.getReadings', () {
    test('returns list of TemperatureReading on 200', () async {
      final api = TemperatureApi(
        client: MockHttpClient(
          onSend: (_) async =>
              jsonResponse([_readingJson(1), _readingJson(2)], 200),
        ),
      );
      final result = await api.getReadings(1);
      expect(result, isA<List<TemperatureReading>>());
      expect(result.length, 2);
      expect(result.first.value, 38.5);
    });

    test('returns empty list when response is empty array', () async {
      final api = TemperatureApi(
        client: MockHttpClient(onSend: (_) async => jsonResponse([], 200)),
      );
      expect(await api.getReadings(1), isEmpty);
    });

    test('GET targets correct path', () async {
      final api = TemperatureApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'GET');
            expect(req.url.path, contains('/temperature/child/3'));
            return jsonResponse([], 200);
          },
        ),
      );
      await api.getReadings(3);
    });

    test('throws on error status', () async {
      final api = TemperatureApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.getReadings(1), throwsA(isA<Exception>()));
    });
  });

  // ── addReading ────────────────────────────────────────────────────────────
  group('TemperatureApi.addReading', () {
    test('completes on 201', () async {
      final api = TemperatureApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 201)),
      );
      await expectLater(api.addReading(_temperatureRequest()), completes);
    });

    test('sends correct JSON body', () async {
      final api = TemperatureApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'POST');
            final body = jsonDecode(await req.finalize().bytesToString())
                as Map<String, dynamic>;
            expect(body['child_id'], 1);
            expect(body['value'], 38.5);
            expect(body['measurement_type'], 'forehead');
            return stringResponse('', 201);
          },
        ),
      );
      await api.addReading(_temperatureRequest());
    });

    test('throws on error status', () async {
      final api = TemperatureApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 400)),
      );
      expect(() => api.addReading(_temperatureRequest()), throwsA(isA<Exception>()));
    });
  });
}

// ── helpers ───────────────────────────────────────────────────────────────────

Map<String, dynamic> _readingJson(int id) => {
      'id': id,
      'child_id': 1,
      'value': 38.5,
      'recorded_at': '2026-03-01T10:00:00',
    };

TemperatureRequest _temperatureRequest() => TemperatureRequest(
      childId: 1,
      value: 38.5,
      measurementType: MeasurementType.forehead,
      recordedAt: DateTime(2026, 3, 1, 10),
    );
