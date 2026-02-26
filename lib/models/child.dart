class Child {
  final int id;
  final String name;
  final String? code;
  final String? dateOfBirth;
  final String? medicalHistory;

  const Child({
    required this.id,
    required this.name,
    this.code,
    this.dateOfBirth,
    this.medicalHistory,
  });

  factory Child.fromJson(Map<String, dynamic> json) => Child(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        code: json['code'] as String?,
        dateOfBirth: json['date_of_birth'] as String?,
        medicalHistory: json['medical_history'] as String?,
      );
}
