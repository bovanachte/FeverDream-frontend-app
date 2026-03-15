class ChildRequest {
  final String name;
  final String dateOfBirth;
  final String? medicalHistory;
  final List<int> parentIds;

  const ChildRequest({
    required this.name,
    required this.dateOfBirth,
    this.medicalHistory,
    required this.parentIds,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'date_of_birth': dateOfBirth,
        'medical_history': medicalHistory,
        'parent_ids': parentIds,
      };
}
