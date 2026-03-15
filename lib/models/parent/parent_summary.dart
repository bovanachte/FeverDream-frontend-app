class ParentSummary {
  final int id;
  final String name;

  const ParentSummary({required this.id, required this.name});

  factory ParentSummary.fromJson(Map<String, dynamic> json) => ParentSummary(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
      );
}
