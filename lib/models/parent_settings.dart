class ParentSettings {
  final double attentionTemp;
  final double feverTemp;
  final double highFeverTemp;
  final double lowTemp;

  final bool rapidRiseAlert;
  final bool rapidDropAlert;

  final String repeatAlerts;
  final String quietHours;

  final String dataStorage;
  final bool backupToCloud;

  final bool useAiDetection;
  final bool useDataAnonymously;

  const ParentSettings({
    this.attentionTemp = 37.5,
    this.feverTemp = 38.0,
    this.highFeverTemp = 38.5,
    this.lowTemp = 35.0,
    this.rapidRiseAlert = true,
    this.rapidDropAlert = false,
    this.repeatAlerts = 'Never',
    this.quietHours = 'Set quiet hours (e.g. 22:00 - 07:00)',
    this.dataStorage = '1 week',
    this.backupToCloud = true,
    this.useAiDetection = true,
    this.useDataAnonymously = true,
  });

  factory ParentSettings.fromJson(Map<String, dynamic> json) {
    const d = ParentSettings();
    return ParentSettings(
      attentionTemp:      (json['attention_temp']      as num?)?.toDouble() ?? d.attentionTemp,
      feverTemp:          (json['fever_temp']          as num?)?.toDouble() ?? d.feverTemp,
      highFeverTemp:      (json['high_fever_temp']     as num?)?.toDouble() ?? d.highFeverTemp,
      lowTemp:            (json['low_temp']            as num?)?.toDouble() ?? d.lowTemp,
      rapidRiseAlert:     (json['rapid_rise_alert']    as bool?)            ?? d.rapidRiseAlert,
      rapidDropAlert:     (json['rapid_drop_alert']    as bool?)            ?? d.rapidDropAlert,
      repeatAlerts:       (json['repeat_alerts']       as String?)          ?? d.repeatAlerts,
      quietHours:         (json['quiet_hours']         as String?)          ?? d.quietHours,
      dataStorage:        (json['data_storage']        as String?)          ?? d.dataStorage,
      backupToCloud:      (json['backup_to_cloud']     as bool?)            ?? d.backupToCloud,
      useAiDetection:     (json['use_ai_detection']    as bool?)            ?? d.useAiDetection,
      useDataAnonymously: (json['use_data_anonymously'] as bool?)           ?? d.useDataAnonymously,
    );
  }

  ParentSettings copyWith({
    double? attentionTemp,
    double? feverTemp,
    double? highFeverTemp,
    double? lowTemp,
    bool? rapidRiseAlert,
    bool? rapidDropAlert,
    String? repeatAlerts,
    String? quietHours,
    String? dataStorage,
    bool? backupToCloud,
    bool? useAiDetection,
    bool? useDataAnonymously,
  }) {
    return ParentSettings(
      attentionTemp:      attentionTemp      ?? this.attentionTemp,
      feverTemp:          feverTemp          ?? this.feverTemp,
      highFeverTemp:      highFeverTemp      ?? this.highFeverTemp,
      lowTemp:            lowTemp            ?? this.lowTemp,
      rapidRiseAlert:     rapidRiseAlert     ?? this.rapidRiseAlert,
      rapidDropAlert:     rapidDropAlert     ?? this.rapidDropAlert,
      repeatAlerts:       repeatAlerts       ?? this.repeatAlerts,
      quietHours:         quietHours         ?? this.quietHours,
      dataStorage:        dataStorage        ?? this.dataStorage,
      backupToCloud:      backupToCloud      ?? this.backupToCloud,
      useAiDetection:     useAiDetection     ?? this.useAiDetection,
      useDataAnonymously: useDataAnonymously ?? this.useDataAnonymously,
    );
  }
}
