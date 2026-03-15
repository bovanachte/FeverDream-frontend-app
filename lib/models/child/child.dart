import 'package:feverdream_frontend/models/parent/parent_summary.dart';

class Child {
  final int id;
  final String name;
  final String? code;
  final String? dateOfBirth;
  final String? medicalHistory;
  final List<ParentSummary> parents;

  const Child({
    required this.id,
    required this.name,
    this.code,
    this.dateOfBirth,
    this.medicalHistory,
    this.parents = const [],
  });

  factory Child.fromJson(Map<String, dynamic> json) => Child(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        code: json['code'] as String?,
        dateOfBirth: json['date_of_birth'] as String?,
        medicalHistory: json['medical_history'] as String?,
        parents: (json['parents'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(ParentSummary.fromJson)
            .toList(),
      );
}
