class MedicationEffectiveness {
  final double? avgTimeToDropMinutes;
  final double? avgTempDropCelsius;
  final double? effectivenessRate;
  final int sampleCount;

  const MedicationEffectiveness({
    this.avgTimeToDropMinutes,
    this.avgTempDropCelsius,
    this.effectivenessRate,
    required this.sampleCount,
  });

  factory MedicationEffectiveness.fromJson(Map<String, dynamic> json) =>
      MedicationEffectiveness(
        avgTimeToDropMinutes:
            (json['avg_time_to_drop_minutes'] as num?)?.toDouble(),
        avgTempDropCelsius:
            (json['avg_temp_drop_celsius'] as num?)?.toDouble(),
        effectivenessRate: (json['effectiveness_rate'] as num?)?.toDouble(),
        sampleCount: json['sample_count'] as int? ?? 0,
      );
}