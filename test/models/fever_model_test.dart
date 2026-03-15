import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/models/fever/fever_profile.dart';
import 'package:feverdream_frontend/models/fever/medication_effectiveness.dart';

void main() {
  // ── FeverProfile.fromJson ─────────────────────────────────────────────────
  group('FeverProfile.fromJson', () {
    test('parses required fields', () {
      final profile = FeverProfile.fromJson({
        'id': 1,
        'child_id': 2,
        'total_fever_episodes': 5,
        'analysis_period_days': 30,
      });
      expect(profile.id, 1);
      expect(profile.childId, 2);
      expect(profile.totalFeverEpisodes, 5);
      expect(profile.analysisPeriodDays, 30);
    });

    test('defaults total_fever_episodes and analysis_period_days when absent', () {
      final profile = FeverProfile.fromJson({'id': 1, 'child_id': 1});
      expect(profile.totalFeverEpisodes, 0);
      expect(profile.analysisPeriodDays, 30);
    });

    test('parses hourly_fever_distribution map', () {
      final profile = FeverProfile.fromJson({
        'id': 1,
        'child_id': 1,
        'hourly_fever_distribution': {'14': 0.4, '15': 0.6},
      });
      expect(profile.hourlyFeverDistribution, isNotNull);
      expect(profile.hourlyFeverDistribution!['14'], 0.4);
      expect(profile.hourlyFeverDistribution!['15'], 0.6);
    });

    test('parses nested medication_effectiveness map', () {
      final profile = FeverProfile.fromJson({
        'id': 1,
        'child_id': 1,
        'medication_effectiveness': {
          'Paracetamol': {
            'sample_count': 3,
            'effectiveness_rate': 0.9,
          },
        },
      });
      expect(profile.medicationEffectiveness, isNotNull);
      final med = profile.medicationEffectiveness!['Paracetamol']!;
      expect(med.sampleCount, 3);
      expect(med.effectivenessRate, 0.9);
    });

    test('parses last_analyzed as local DateTime', () {
      final profile = FeverProfile.fromJson({
        'id': 1,
        'child_id': 1,
        'last_analyzed': '2026-03-01T00:00:00.000Z',
      });
      expect(profile.lastAnalyzed, isNotNull);
      expect(profile.lastAnalyzed!.isUtc, isFalse);
    });

    test('lastAnalyzed is null when absent', () {
      final profile = FeverProfile.fromJson({'id': 1, 'child_id': 1});
      expect(profile.lastAnalyzed, isNull);
    });
  });

  // ── MedicationEffectiveness.fromJson ──────────────────────────────────────
  group('MedicationEffectiveness.fromJson', () {
    test('parses all fields', () {
      final med = MedicationEffectiveness.fromJson({
        'avg_time_to_drop_minutes': 45.0,
        'avg_temp_drop_celsius': 1.2,
        'effectiveness_rate': 0.85,
        'sample_count': 10,
      });
      expect(med.avgTimeToDropMinutes, 45.0);
      expect(med.avgTempDropCelsius, 1.2);
      expect(med.effectivenessRate, 0.85);
      expect(med.sampleCount, 10);
    });

    test('optional fields are null when absent', () {
      final med = MedicationEffectiveness.fromJson({'sample_count': 0});
      expect(med.avgTimeToDropMinutes, isNull);
      expect(med.avgTempDropCelsius, isNull);
      expect(med.effectivenessRate, isNull);
    });

    test('sample_count defaults to 0 when absent', () {
      final med = MedicationEffectiveness.fromJson({});
      expect(med.sampleCount, 0);
    });
  });
}
