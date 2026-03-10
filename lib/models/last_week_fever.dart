class LastWeekFever {
  final int id;
  final int childId;
  final int feverDayCount;
  final double? maxTemp;
  final double? minTemp;
  final int seizureCount;
  final int medicationCount;
  final String? lastUpdated;
  final DateTime dateCreated;
  final DateTime dateModified;

  const LastWeekFever({
    required this.id,
    required this.childId,
    required this.feverDayCount,
    this.maxTemp,
    this.minTemp,
    required this.seizureCount,
    required this.medicationCount,
    this.lastUpdated,
    required this.dateCreated,
    required this.dateModified,
  });

  factory LastWeekFever.fromJson(Map<String, dynamic> json) => LastWeekFever(
        id: json['id'] as int,
        childId: json['child_id'] as int,
        feverDayCount: json['fever_day_count'] as int? ?? 0,
        maxTemp: (json['max_temp'] as num?)?.toDouble(),
        minTemp: (json['min_temp'] as num?)?.toDouble(),
        seizureCount: json['seizure_count'] as int? ?? 0,
        medicationCount: json['medication_count'] as int? ?? 0,
        lastUpdated: json['last_updated'] as String?,
        dateCreated: DateTime.parse(json['date_created'] as String),
        dateModified: DateTime.parse(json['date_modified'] as String),
      );
}
