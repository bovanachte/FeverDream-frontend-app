import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/models/parent/parent_profile.dart';
import 'package:feverdream_frontend/models/parent/parent_settings.dart';

void main() {
  // ── ParentProfile.fromJson ────────────────────────────────────────────────
  group('ParentProfile.fromJson', () {
    test('parses all fields', () {
      final profile = ParentProfile.fromJson({
        'id': 1,
        'user_id': 'USER1',
        'user_email': 'jane@example.com',
        'name': 'Jane',
        'phone': '+32000000000',
        'emergency_contact': 'John',
        'preferred_language': 'English',
        'temperature_unit': '°C',
        'summary_emails': true,
        'push_notifications': false,
        'email_notifications': true,
        'quiet_hours': '22:00 - 07:00',
        'about_me': 'Parent of two.',
      });
      expect(profile.id, 1);
      expect(profile.userId, 'USER1');
      expect(profile.userEmail, 'jane@example.com');
      expect(profile.name, 'Jane');
      expect(profile.phone, '+32000000000');
      expect(profile.emergencyContact, 'John');
      expect(profile.pushNotifications, isFalse);
      expect(profile.aboutMe, 'Parent of two.');
    });

    test('optional fields are null when absent', () {
      final profile = ParentProfile.fromJson({
        'id': 1,
        'user_id': 'USER1',
        'user_email': 'jane@example.com',
        'name': 'Jane',
        'preferred_language': 'English',
        'temperature_unit': '°C',
        'summary_emails': true,
        'push_notifications': true,
        'email_notifications': true,
        'quiet_hours': '22:00 - 07:00',
      });
      expect(profile.phone, isNull);
      expect(profile.emergencyContact, isNull);
      expect(profile.aboutMe, isNull);
    });

    test('string fields default to empty string when null', () {
      final profile = ParentProfile.fromJson({'id': 1});
      expect(profile.userId, '');
      expect(profile.userEmail, '');
      expect(profile.name, '');
    });

    test('bool fields default to true when absent', () {
      final profile = ParentProfile.fromJson({'id': 1});
      expect(profile.summaryEmails, isTrue);
      expect(profile.pushNotifications, isTrue);
      expect(profile.emailNotifications, isTrue);
    });
  });

  // ── ParentSettings.fromJson ───────────────────────────────────────────────
  group('ParentSettings.fromJson', () {
    test('parses temperature thresholds', () {
      final settings = ParentSettings.fromJson({
        'attention_temp': 37.5,
        'fever_temp': 38.0,
        'high_fever_temp': 39.5,
        'low_temp': 35.0,
      });
      expect(settings.attentionTemp, 37.5);
      expect(settings.feverTemp, 38.0);
      expect(settings.highFeverTemp, 39.5);
      expect(settings.lowTemp, 35.0);
    });

    test('uses class defaults for all missing fields', () {
      const defaults = ParentSettings();
      final settings = ParentSettings.fromJson({});
      expect(settings.attentionTemp, defaults.attentionTemp);
      expect(settings.feverTemp, defaults.feverTemp);
      expect(settings.rapidRiseAlert, defaults.rapidRiseAlert);
      expect(settings.repeatAlerts, defaults.repeatAlerts);
      expect(settings.dataStorage, defaults.dataStorage);
      expect(settings.backupToCloud, defaults.backupToCloud);
      expect(settings.useAiDetection, defaults.useAiDetection);
    });

    test('parses bool flags correctly', () {
      final settings = ParentSettings.fromJson({
        'rapid_rise_alert': true,
        'rapid_drop_alert': true,
        'backup_to_cloud': false,
        'use_ai_detection': false,
        'use_data_anonymously': false,
      });
      expect(settings.rapidRiseAlert, isTrue);
      expect(settings.rapidDropAlert, isTrue);
      expect(settings.backupToCloud, isFalse);
      expect(settings.useAiDetection, isFalse);
      expect(settings.useDataAnonymously, isFalse);
    });
  });

  // ── ParentSettings.copyWith ───────────────────────────────────────────────
  group('ParentSettings.copyWith', () {
    test('returns new instance with updated field', () {
      const original = ParentSettings();
      final updated = original.copyWith(feverTemp: 39.0);
      expect(updated.feverTemp, 39.0);
      expect(updated.attentionTemp, original.attentionTemp);
    });

    test('does not mutate the original', () {
      const original = ParentSettings();
      original.copyWith(feverTemp: 99.0);
      expect(original.feverTemp, isNot(99.0));
    });
  });
}
