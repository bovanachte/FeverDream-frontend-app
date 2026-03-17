import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:feverdream_frontend/api/config.dart';
import 'package:feverdream_frontend/models/child/child.dart';
import 'package:feverdream_frontend/models/child/child_request.dart';
import 'package:feverdream_frontend/models/fever/fever_profile.dart';
import 'package:feverdream_frontend/models/fever/last_week_fever.dart';

class ChildApi {
  ChildApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Child> getChild(int childId) async {
    final uri = Uri.parse('$kBackendBaseUrl/children/$childId');
    final resp = await _client
        .get(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      return Child.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to load child (${resp.statusCode})');
  }

  Future<Child> createChild(ChildRequest request) async {
    final uri = Uri.parse('$kBackendBaseUrl/children');
    final resp = await _client.post(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode(request.toJson()),
    ).timeout(kApiTimeout);
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return Child.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
    }
    throw Exception('Failed to create child (${resp.statusCode})');
  }

  Future<void> deleteChild(int childId) async {
    final uri = Uri.parse('$kBackendBaseUrl/children/$childId');
    final resp = await _client
        .delete(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode != 200 && resp.statusCode != 204) {
      throw Exception('Failed to delete child (${resp.statusCode})');
    }
  }

  Future<Map<String, dynamic>> linkExistingChild({
    required int parentId,
    required String code,
  }) async {
    final uri = Uri.parse('$kBackendBaseUrl/children/link');
    final resp = await _client.post(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode({'parent_id': parentId, 'code': code}),
    ).timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    }
    if (resp.statusCode == 404) {
      throw Exception('No child found for this code');
    }
    throw Exception('Failed to link child (${resp.statusCode})');
  }

  Future<FeverProfile?> getFeverProfile(int childId) async {
    final uri = Uri.parse('$kBackendBaseUrl/fever-profile/child/$childId');
    final resp = await _client
        .get(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      return FeverProfile.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>);
    }
    if (resp.statusCode == 404) return null;
    throw Exception('Failed to load fever profile (${resp.statusCode})');
  }

  Future<LastWeekFever?> refreshLastWeekFever(int childId) async {
    final uri =
        Uri.parse('$kBackendBaseUrl/last-week-fever/child/$childId/refresh');
    final resp = await _client
        .post(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      return LastWeekFever.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>);
    }
    if (resp.statusCode == 404) return null;
    throw Exception('Failed to load last week fever (${resp.statusCode})');
  }

  Future<Map<String, dynamic>> unlinkChildFromParent(int childId, int parentId) async {
    final uri = Uri.parse('$kBackendBaseUrl/parents/$parentId/children/$childId');
    
    final resp = await _client
          .delete(uri, headers: await authHeaders())
          .timeout(kApiTimeout);
    
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to unlink child: ${resp.body}');
    }
  }
}
