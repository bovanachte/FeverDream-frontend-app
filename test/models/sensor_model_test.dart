import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/models/sensor/measurement_type.dart';
import 'package:feverdream_frontend/models/sensor/sensor.dart';
import 'package:feverdream_frontend/models/sensor/temperature_reading.dart';
import 'package:feverdream_frontend/models/sensor/temperature_request.dart';

void main() {
  // ── Sensor.fromJson ───────────────────────────────────────────────────────
  group('Sensor.fromJson', () {
    test('parses required fields', () {
      final sensor = Sensor.fromJson({
        'id': 1,
        'name': 'Chest sensor',
        'hardware_id': 'HW-001',
        'is_active': true,
      });
      expect(sensor.id, 1);
      expect(sensor.name, 'Chest sensor');
      expect(sensor.hardwareId, 'HW-001');
      expect(sensor.isActive, isTrue);
    });

    test('parses optional fields', () {
      final sensor = Sensor.fromJson({
        'id': 1,
        'hardware_id': 'HW-001',
        'is_active': false,
        'placement': 'chest',
        'child_id': 5,
      });
      expect(sensor.placement, 'chest');
      expect(sensor.childId, 5);
      expect(sensor.isActive, isFalse);
    });

    test('defaults name to "Sensor" when absent', () {
      final sensor = Sensor.fromJson({
        'id': 1,
        'hardware_id': 'HW-001',
        'is_active': true,
      });
      expect(sensor.name, 'Sensor');
    });

    test('optional fields are null when absent', () {
      final sensor = Sensor.fromJson({
        'id': 1,
        'hardware_id': 'HW-001',
        'is_active': true,
      });
      expect(sensor.placement, isNull);
      expect(sensor.childId, isNull);
    });
  });

  // ── TemperatureReading.fromJson ───────────────────────────────────────────
  group('TemperatureReading.fromJson', () {
    test('parses required fields', () {
      final reading = TemperatureReading.fromJson({
        'id': 1,
        'child_id': 2,
        'value': 38.6,
        'recorded_at': '2026-03-01T10:00:00Z',
      });
      expect(reading.id, 1);
      expect(reading.childId, 2);
      expect(reading.value, 38.6);
    });

    test('reinterprets naive UTC timestamp as local time', () {
      final reading = TemperatureReading.fromJson({
        'id': 1,
        'child_id': 1,
        'value': 37.0,
        'recorded_at': '2026-03-01T08:00:00',
      });
      final expectedLocal = DateTime.utc(2026, 3, 1, 8).toLocal();
      expect(reading.recordedAt, expectedLocal);
    });

    test('handles +00 offset (no colon) as UTC', () {
      final reading = TemperatureReading.fromJson({
        'id': 1,
        'child_id': 1,
        'value': 37.0,
        'recorded_at': '2026-03-15T14:18:38.682622+00',
      });
      final expectedLocal = DateTime.utc(
        2026,
        3,
        15,
        14,
        18,
        38,
        682,
        622,
      ).toLocal();
      expect(reading.recordedAt, expectedLocal);
    });

    test('handles +00:00 offset as UTC', () {
      final reading = TemperatureReading.fromJson({
        'id': 1,
        'child_id': 1,
        'value': 37.0,
        'recorded_at': '2026-03-15T14:18:38.682622+00:00',
      });
      final expectedLocal = DateTime.utc(
        2026,
        3,
        15,
        14,
        18,
        38,
        682,
        622,
      ).toLocal();
      expect(reading.recordedAt, expectedLocal);
    });

    test('parses optional fields', () {
      final reading = TemperatureReading.fromJson({
        'id': 1,
        'child_id': 1,
        'value': 38.0,
        'recorded_at': '2026-03-01T10:00:00',
        'sensor_id': 3,
        'status': 'fever',
      });
      expect(reading.sensorId, 3);
      expect(reading.status, 'fever');
    });

    test('optional fields are null when absent', () {
      final reading = TemperatureReading.fromJson({
        'id': 1,
        'child_id': 1,
        'value': 37.0,
        'recorded_at': '2026-03-01T10:00:00',
      });
      expect(reading.sensorId, isNull);
      expect(reading.status, isNull);
    });
  });

  // ── TemperatureRequest.toJson ─────────────────────────────────────────────
  group('TemperatureRequest.toJson', () {
    test('serializes measurement_type as API string value', () {
      final json = TemperatureRequest(
        childId: 1,
        value: 38.5,
        measurementType: MeasurementType.forehead,
        recordedAt: DateTime(2026, 3, 1),
      ).toJson();
      expect(json['measurement_type'], 'forehead');
    });

    test('serializes all measurement types correctly', () {
      for (final type in MeasurementType.values) {
        final json = TemperatureRequest(
          childId: 1,
          value: 37.0,
          measurementType: type,
          recordedAt: DateTime(2026, 3, 1),
        ).toJson();
        expect(json['measurement_type'], type.apiValue);
      }
    });

    test('serializes recorded_at as ISO string', () {
      final dt = DateTime(2026, 3, 1, 10, 30);
      final json = TemperatureRequest(
        childId: 1,
        value: 38.0,
        measurementType: MeasurementType.ear,
        recordedAt: dt,
      ).toJson();
      expect(json['recorded_at'], dt.toUtc().toIso8601String());
    });

    test('includes null optional fields', () {
      final json = TemperatureRequest(
        childId: 1,
        value: 38.0,
        measurementType: MeasurementType.oral,
        recordedAt: DateTime(2026, 3, 1),
      ).toJson();
      expect(json.containsKey('sensor_id'), isTrue);
      expect(json['sensor_id'], isNull);
      expect(json.containsKey('note'), isTrue);
      expect(json['note'], isNull);
    });
  });
}
