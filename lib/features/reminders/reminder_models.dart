class ReminderSettings {
  const ReminderSettings({
    required this.enabled,
    required this.intervalMinutes,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.soundscape,
    required this.weekendRest,
  });

  final bool enabled;
  final int intervalMinutes;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final String soundscape;
  final bool weekendRest;

  static const defaults = ReminderSettings(
    enabled: false,
    intervalMinutes: 60,
    startHour: 9,
    startMinute: 0,
    endHour: 22,
    endMinute: 0,
    soundscape: 'Forest Rain',
    weekendRest: false,
  );

  ReminderSettings copyWith({
    bool? enabled,
    int? intervalMinutes,
    int? startHour,
    int? startMinute,
    int? endHour,
    int? endMinute,
    String? soundscape,
    bool? weekendRest,
  }) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      startHour: startHour ?? this.startHour,
      startMinute: startMinute ?? this.startMinute,
      endHour: endHour ?? this.endHour,
      endMinute: endMinute ?? this.endMinute,
      soundscape: soundscape ?? this.soundscape,
      weekendRest: weekendRest ?? this.weekendRest,
    );
  }

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'intervalMinutes': intervalMinutes,
    'startHour': startHour,
    'startMinute': startMinute,
    'endHour': endHour,
    'endMinute': endMinute,
    'soundscape': soundscape,
    'weekendRest': weekendRest,
  };

  static ReminderSettings fromJson(Map<String, dynamic> json) {
    return ReminderSettings(
      enabled: (json['enabled'] as bool?) ?? false,
      intervalMinutes: (json['intervalMinutes'] as num?)?.toInt() ?? 60,
      startHour: (json['startHour'] as num?)?.toInt() ?? 9,
      startMinute: (json['startMinute'] as num?)?.toInt() ?? 0,
      endHour: (json['endHour'] as num?)?.toInt() ?? 22,
      endMinute: (json['endMinute'] as num?)?.toInt() ?? 0,
      soundscape: (json['soundscape'] as String?) ?? 'Forest Rain',
      weekendRest: (json['weekendRest'] as bool?) ?? false,
    );
  }
}
