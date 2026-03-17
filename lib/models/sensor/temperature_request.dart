import 'package:feverdream_frontend/models/sensor/measurement_type.dart';

class TemperatureRequest {
  final int childId;
  final int? sensorId;
  final double value;
  final MeasurementType measurementType;
  final DateTime recordedAt;
  final String? note;

  const TemperatureRequest({
    required this.childId,
    this.sensorId,
    required this.value,
    required this.measurementType,
    required this.recordedAt,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'child_id': childId,
        'sensor_id': sensorId,
        'value': value,
        'measurement_type': measurementType.apiValue,
        'recorded_at': recordedAt.toUtc().toIso8601String(),
        'note': note,
      };
}
