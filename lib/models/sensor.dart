class Sensor {
  final int id;
  final String name;
  final String hardwareId;
  final String? placement;
  final bool isActive;
  final int? childId;

  const Sensor({
    required this.id,
    required this.name,
    required this.hardwareId,
    this.placement,
    required this.isActive,
    this.childId,
  });

  factory Sensor.fromJson(Map<String, dynamic> json) => Sensor(
        id: json['id'] as int,
        name: json['name'] as String? ?? 'Sensor',
        hardwareId: json['hardware_id'] as String? ?? '',
        placement: json['placement'] as String?,
        isActive: json['is_active'] as bool? ?? true,
        childId: json['child_id'] as int?,
      );
}
