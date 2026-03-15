import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/api/settings_api.dart';
import 'package:feverdream_frontend/models/parent/parent_settings.dart';

import '../helpers/mock_http.dart';

void main() {
  // ── getSettings ───────────────────────────────────────────────────────────
  group('SettingsApi.getSettings', () {
    test('returns ParentSettings on 200', () async {
      final api = SettingsApi(
        client: MockHttpClient(
          onSend: (_) async => jsonResponse(_settingsJson(), 200),
        ),
      );
      final result = await api.getSettings('USER1');
      expect(result, isA<ParentSettings>());
      expect(result.feverTemp, 38.5);
      expect(result.rapidRiseAlert, false);
    });

    test('applies defaults for missing fields', () async {
      final api = SettingsApi(
        client: MockHttpClient(onSend: (_) async => jsonResponse({}, 200)),
      );
      final result = await api.getSettings('USER1');
      const defaults = ParentSettings();
      expect(result.feverTemp, defaults.feverTemp);
      expect(result.quietHours, defaults.quietHours);
    });

    test('GET targets correct path', () async {
      final api = SettingsApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'GET');
            expect(req.url.path, contains('/parents/settings/USER1'));
            return jsonResponse(_settingsJson(), 200);
          },
        ),
      );
      await api.getSettings('USER1');
    });

    test('throws on error status', () async {
      final api = SettingsApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.getSettings('USER1'), throwsA(isA<Exception>()));
    });
  });

  // ── updateSettings ────────────────────────────────────────────────────────
  group('SettingsApi.updateSettings', () {
    test('returns updated ParentSettings on 200', () async {
      final api = SettingsApi(
        client: MockHttpClient(
          onSend: (_) async =>
              jsonResponse({..._settingsJson(), 'fever_temp': 39.0}, 200),
        ),
      );
      final result = await api.updateSettings('USER1', {'fever_temp': 39.0});
      expect(result.feverTemp, 39.0);
    });

    test('sends patch body via PATCH', () async {
      final api = SettingsApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'PATCH');
            final body = jsonDecode(await req.finalize().bytesToString())
                as Map<String, dynamic>;
            expect(body['rapid_rise_alert'], true);
            return jsonResponse(_settingsJson(), 200);
          },
        ),
      );
      await api.updateSettings('USER1', {'rapid_rise_alert': true});
    });

    test('throws on error status', () async {
      final api = SettingsApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(
          () => api.updateSettings('USER1', {}), throwsA(isA<Exception>()));
    });
  });
}

// ── helpers ───────────────────────────────────────────────────────────────────

Map<String, dynamic> _settingsJson() => {
      'fever_temp': 38.5,
      'rapid_rise_alert': false,
    };
