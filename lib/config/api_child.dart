// lib/config/api_child.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:feverdream_frontend/config/api_config.dart';
import 'package:feverdream_frontend/models/parent_profile.dart';

class ParentApi {
  // Load parent profile in order to get numeric parentId from userId
  static Future<ParentProfile?> getParentProfile(String userId) async {
    final uri = Uri.parse('$kBackendBaseUrl/parents/profile/$userId');
    final resp = await http.get(uri);
    if (resp.statusCode == 200) {
      return ParentProfile.fromJson(
          jsonDecode(resp.body) as Map<String, dynamic>);
    }
    if (resp.statusCode == 404) {
      return null; // parent profile not yet created
    }
    throw Exception('Failed to load parent profile (${resp.statusCode})');
  }
}

class ChildLinkApi {
  static Future<Map<String, dynamic>> linkExistingChild({
    required int parentId,
    required String code,
  }) async {
    final uri = Uri.parse('$kBackendBaseUrl/children/link');
    final body = jsonEncode({
      'parent_id': parentId,
      'code': code,
    });
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    }
    if (resp.statusCode == 404) {
      throw Exception('No child found for this code');
    }
    throw Exception('Failed to link child (${resp.statusCode})');
  }
}
