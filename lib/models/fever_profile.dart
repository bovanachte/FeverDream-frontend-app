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

class FeverProfile {
  final int id;
  final int childId;
  final int? peakFeverStartHour;
  final int? peakFeverEndHour;
  final double? peakFeverFrequency;
  final Map<String, double>? hourlyFeverDistribution;
  final Map<String, MedicationEffectiveness>? medicationEffectiveness;
  final int totalFeverEpisodes;
  final double? avgFeverDurationMinutes;
  final double? highestRecordedTemp;
  final DateTime? lastAnalyzed;
  final int analysisPeriodDays;

  const FeverProfile({
    required this.id,
    required this.childId,
    this.peakFeverStartHour,
    this.peakFeverEndHour,
    this.peakFeverFrequency,
    this.hourlyFeverDistribution,
    this.medicationEffectiveness,
    required this.totalFeverEpisodes,
    this.avgFeverDurationMinutes,
    this.highestRecordedTemp,
    this.lastAnalyzed,
    required this.analysisPeriodDays,
  });

  factory FeverProfile.fromJson(Map<String, dynamic> json) {
    Map<String, double>? hourly;
    final rawHourly = json['hourly_fever_distribution'];
    if (rawHourly is Map) {
      hourly = {
        for (final e in rawHourly.entries)
          e.key.toString(): (e.value as num).toDouble()
      };
    }

    Map<String, MedicationEffectiveness>? medEff;
    final rawMed = json['medication_effectiveness'];
    if (rawMed is Map) {
      medEff = {
        for (final e in rawMed.entries)
          e.key.toString():
              MedicationEffectiveness.fromJson(e.value as Map<String, dynamic>)
      };
    }

    return FeverProfile(
      id: json['id'] as int,
      childId: json['child_id'] as int,
      peakFeverStartHour: json['peak_fever_start_hour'] as int?,
      peakFeverEndHour: json['peak_fever_end_hour'] as int?,
      peakFeverFrequency: (json['peak_fever_frequency'] as num?)?.toDouble(),
      hourlyFeverDistribution: hourly,
      medicationEffectiveness: medEff,
      totalFeverEpisodes: json['total_fever_episodes'] as int? ?? 0,
      avgFeverDurationMinutes:
          (json['avg_fever_duration_minutes'] as num?)?.toDouble(),
      highestRecordedTemp:
          (json['highest_recorded_temp'] as num?)?.toDouble(),
      lastAnalyzed: json['last_analyzed'] != null
          ? DateTime.parse(json['last_analyzed'] as String).toLocal()
          : null,
      analysisPeriodDays: json['analysis_period_days'] as int? ?? 30,
    );
  }
}
