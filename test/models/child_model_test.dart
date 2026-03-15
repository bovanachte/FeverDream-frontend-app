import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/models/child/child.dart';
import 'package:feverdream_frontend/models/child/child_event.dart';
import 'package:feverdream_frontend/models/child/child_request.dart';

void main() {
  // ── Child.fromJson ────────────────────────────────────────────────────────
  group('Child.fromJson', () {
    test('parses required fields', () {
      final child = Child.fromJson({'id': 1, 'name': 'Alice'});
      expect(child.id, 1);
      expect(child.name, 'Alice');
    });

    test('parses optional fields when present', () {
      final child = Child.fromJson({
        'id': 2,
        'name': 'Bob',
        'code': 'XYZ',
        'date_of_birth': '2020-05-01',
        'medical_history': 'None',
      });
      expect(child.code, 'XYZ');
      expect(child.dateOfBirth, '2020-05-01');
      expect(child.medicalHistory, 'None');
    });

    test('optional fields default to null when absent', () {
      final child = Child.fromJson({'id': 1, 'name': 'Alice'});
      expect(child.code, isNull);
      expect(child.dateOfBirth, isNull);
      expect(child.medicalHistory, isNull);
    });

    test('parses nested parents list', () {
      final child = Child.fromJson({
        'id': 1,
        'name': 'Alice',
        'parents': [
          {'id': 10, 'name': 'Jane'},
        ],
      });
      expect(child.parents.length, 1);
      expect(child.parents.first.name, 'Jane');
    });

    test('parents defaults to empty list when absent', () {
      final child = Child.fromJson({'id': 1, 'name': 'Alice'});
      expect(child.parents, isEmpty);
    });

    test('name defaults to empty string when null', () {
      final child = Child.fromJson({'id': 1, 'name': null});
      expect(child.name, '');
    });
  });

  // ── ChildRequest.toJson ───────────────────────────────────────────────────
  group('ChildRequest.toJson', () {
    test('serializes required fields', () {
      final json = const ChildRequest(
        name: 'Charlie',
        dateOfBirth: '2021-03-15',
        parentIds: [1, 2],
      ).toJson();
      expect(json['name'], 'Charlie');
      expect(json['date_of_birth'], '2021-03-15');
      expect(json['parent_ids'], [1, 2]);
    });

    test('includes null medical_history when not set', () {
      final json = const ChildRequest(
        name: 'Charlie',
        dateOfBirth: '2021-03-15',
        parentIds: [1],
      ).toJson();
      expect(json.containsKey('medical_history'), isTrue);
      expect(json['medical_history'], isNull);
    });
  });

  // ── ChildEvent.fromJson ───────────────────────────────────────────────────
  group('ChildEvent.fromJson', () {
    test('parses required fields', () {
      final event = ChildEvent.fromJson({
        'child_id': 1,
        'type': 'fever',
        'occurred_at': '2026-03-01T10:00:00Z',
      });
      expect(event.childId, 1);
      expect(event.type, 'fever');
    });

    test('reinterprets naive UTC timestamp as local time', () {
      // Backend sends timestamps without 'Z' — should be treated as UTC
      final event = ChildEvent.fromJson({
        'child_id': 1,
        'type': 'fever',
        'occurred_at': '2026-03-01T10:00:00',
      });
      final expectedLocal = DateTime.utc(2026, 3, 1, 10).toLocal();
      expect(event.occurredAt, expectedLocal);
    });

    test('handles +00 offset (no colon) as UTC', () {
      final event = ChildEvent.fromJson({
        'child_id': 1,
        'type': 'fever',
        'occurred_at': '2026-03-15T14:18:38.682622+00',
      });
      final expectedLocal = DateTime.utc(2026, 3, 15, 14, 18, 38, 682, 622).toLocal();
      expect(event.occurredAt, expectedLocal);
    });

    test('handles +00:00 offset as UTC', () {
      final event = ChildEvent.fromJson({
        'child_id': 1,
        'type': 'fever',
        'occurred_at': '2026-03-15T14:18:38.682622+00:00',
      });
      final expectedLocal = DateTime.utc(2026, 3, 15, 14, 18, 38, 682, 622).toLocal();
      expect(event.occurredAt, expectedLocal);
    });

    test('parses optional fields', () {
      final event = ChildEvent.fromJson({
        'id': 5,
        'child_id': 1,
        'type': 'medication',
        'occurred_at': '2026-03-01T10:00:00',
        'temperature': 38.7,
        'medication_name': 'Paracetamol',
        'medication_dose': '250mg',
      });
      expect(event.id, 5);
      expect(event.temperature, 38.7);
      expect(event.medicationName, 'Paracetamol');
      expect(event.medicationDose, '250mg');
    });
  });

  // ── ChildEvent.toJson ─────────────────────────────────────────────────────
  group('ChildEvent.toJson', () {
    test('serializes occurred_at as UTC ISO string', () {
      final local = DateTime(2026, 3, 1, 12); // local noon
      final event = ChildEvent(
        childId: 1,
        type: 'fever',
        occurredAt: local,
      );
      final json = event.toJson();
      expect(json['occurred_at'], local.toUtc().toIso8601String());
    });

    test('includes all fields', () {
      final event = ChildEvent(
        childId: 1,
        type: 'medication',
        occurredAt: DateTime(2026, 3, 1),
        temperature: 39.0,
        medicationName: 'Ibuprofen',
        medicationDose: '100mg',
      );
      final json = event.toJson();
      expect(json['child_id'], 1);
      expect(json['type'], 'medication');
      expect(json['temperature'], 39.0);
      expect(json['medication_name'], 'Ibuprofen');
      expect(json['medication_dose'], '100mg');
    });
  });
}
