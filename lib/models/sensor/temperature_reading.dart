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
        recordedAt: _parseTimestamp(json['recorded_at'] as String),
      );

  static DateTime _parseTimestamp(String s) {
    final dt = DateTime.parse(s);
    if (dt.isUtc) return dt.toLocal();
    // Backend sends naive UTC timestamps without 'Z' — reinterpret as UTC
    return DateTime.utc(dt.year, dt.month, dt.day, dt.hour, dt.minute,
        dt.second, dt.millisecond, dt.microsecond).toLocal();
  }
}
