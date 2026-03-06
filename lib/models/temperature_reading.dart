class TemperatureReading {
  final int id;
  final int childId;
  final int? sensorId;
  final double value;
  final String? status;
  final DateTime recordedAt;

  const TemperatureReading({
    required this.id,
    required this.childId,
    this.sensorId,
    required this.value,
    this.status,
    required this.recordedAt,
  });

  factory TemperatureReading.fromJson(Map<String, dynamic> json) =>
      TemperatureReading(
        id: json['id'] as int,
        childId: json['child_id'] as int,
        sensorId: json['sensor_id'] as int?,
        value: (json['value'] as num).toDouble(),
        status: json['status'] as String?,
        recordedAt: DateTime.parse(json['recorded_at'] as String).toLocal(),
      );
}
