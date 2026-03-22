import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:feverdream_frontend/api/config.dart';
import 'package:feverdream_frontend/models/child/child.dart';
import 'package:feverdream_frontend/models/parent/parent_profile.dart';
import 'package:feverdream_frontend/models/parent/parent_profile_request.dart';

class ParentApi {
  ParentApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<void> createProfile(ParentProfileRequest request) async {
    final uri = Uri.parse('$kBackendBaseUrl/parents/');
    final resp = await _client.post(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode(request.toJson()),
    ).timeout(kApiTimeout);
    if (resp.statusCode != 200 && resp.statusCode != 201) {
      final data = jsonDecode(resp.body);
      final detail = data is Map ? data['detail']?.toString() : null;
      throw Exception(detail ?? 'Failed to create profile (${resp.statusCode})');
    }
  }

  Future<ParentProfile?> getProfile(String userId) async {
    final uri = Uri.parse('$kBackendBaseUrl/parents/profile/$userId');
    final resp = await _client
        .get(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      return ParentProfile.fromJson(
        jsonDecode(resp.body) as Map<String, dynamic>,
      );
    }
    if (resp.statusCode == 404) return null;
    throw Exception('Failed to load parent profile (${resp.statusCode})');
  }

  Future<void> updateProfile(
      String userId, Map<String, dynamic> patch) async {
    final uri = Uri.parse('$kBackendBaseUrl/parents/profile/$userId');
    final resp = await _client.patch(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode(patch),
    ).timeout(kApiTimeout);
    if (resp.statusCode != 200) {
      throw Exception('Failed to update parent profile (${resp.statusCode})');
    }
  }

  Future<void> updateProfileById(
      int parentId, Map<String, dynamic> patch) async {
    final uri = Uri.parse('$kBackendBaseUrl/parents/$parentId');
    final resp = await _client.patch(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode(patch),
    ).timeout(kApiTimeout);
    if (resp.statusCode != 200) {
      throw Exception('Failed to update parent profile (${resp.statusCode})');
    }
  }

  Future<List<Child>> getChildren(int parentId) async {
    final uri =
        Uri.parse('$kBackendBaseUrl/children/parents/$parentId/children');
    final resp = await _client
        .get(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode == 200) {
      final list = jsonDecode(resp.body) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(Child.fromJson)
          .toList();
    }
    throw Exception('Failed to load children (${resp.statusCode})');
  }

  Future<void> delete(int parentId) async {
    final uri = Uri.parse('$kBackendBaseUrl/parents/$parentId');
    final resp = await _client
        .delete(uri, headers: await authHeaders())
        .timeout(kApiTimeout);
    if (resp.statusCode != 200 && resp.statusCode != 204) {
      throw Exception('Failed to delete parent (${resp.statusCode})');
    }
  }

  Future<void> updateFcmToken(String userId, String token) async {
    final uri = Uri.parse('$kBackendBaseUrl/parents/$userId/fcm-token');
    final resp = await _client.put(
      uri,
      headers: await authHeaders(json: true),
      body: jsonEncode({'fcm_token': token}),
    ).timeout(kApiTimeout);
    if (resp.statusCode != 200 && resp.statusCode != 204) {
      throw Exception('Failed to update FCM token (${resp.statusCode})');
    }
  }
}
