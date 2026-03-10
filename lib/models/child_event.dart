class ChildEvent {
  final int? id;
  final int childId;
  final String type;
  final DateTime occurredAt;
  final String? description;
  final double? temperature;
  final String? medicationName;
  final String? medicationDose;
  final int? seizureDurationSec;

  const ChildEvent({
    this.id,
    required this.childId,
    required this.type,
    required this.occurredAt,
    this.description,
    this.temperature,
    this.medicationName,
    this.medicationDose,
    this.seizureDurationSec,
  });

  factory ChildEvent.fromJson(Map<String, dynamic> json) => ChildEvent(
        id: json['id'] as int?,
        childId: json['child_id'] as int,
        type: json['type'] as String,
        occurredAt: DateTime.parse(json['occurred_at'] as String).toLocal(),
        description: json['description'] as String?,
        temperature: (json['temperature'] as num?)?.toDouble(),
        medicationName: json['medication_name'] as String?,
        medicationDose: json['medication_dose'] as String?,
        seizureDurationSec: json['seizure_duration_sec'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'child_id': childId,
        'type': type,
        'occurred_at': occurredAt.toUtc().toIso8601String(),
        'description': description,
        'temperature': temperature,
        'medication_name': medicationName,
        'medication_dose': medicationDose,
        'seizure_duration_sec': seizureDurationSec,
      };
}
