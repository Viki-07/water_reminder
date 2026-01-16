class HydrationEntry {
  const HydrationEntry({
    required this.amountMl,
    required this.timestamp,
    required this.type,
    required this.title,
    required this.subtitle,
  });

  final int amountMl;
  final DateTime timestamp;
  final String type;
  final String title;
  final String subtitle;

  HydrationEntry copyWith({
    int? amountMl,
    DateTime? timestamp,
    String? type,
    String? title,
    String? subtitle,
  }) {
    return HydrationEntry(
      amountMl: amountMl ?? this.amountMl,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
    );
  }

  Map<String, dynamic> toJson() => {
    'amountMl': amountMl,
    'timestamp': timestamp.toIso8601String(),
    'type': type,
    'title': title,
    'subtitle': subtitle,
  };

  static HydrationEntry fromJson(Map<String, dynamic> json) {
    return HydrationEntry(
      amountMl: (json['amountMl'] as num?)?.toInt() ?? 0,
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      type: (json['type'] as String?) ?? 'Water',
      title: (json['title'] as String?) ?? 'Drink',
      subtitle: (json['subtitle'] as String?) ?? '',
    );
  }
}

class HydrationState {
  const HydrationState({
    required this.dateYmd,
    required this.consumedMl,
    this.entries = const [],
  });

  final String dateYmd;
  final int consumedMl;
  final List<HydrationEntry> entries;

  HydrationState copyWith({
    String? dateYmd,
    int? consumedMl,
    List<HydrationEntry>? entries,
  }) {
    return HydrationState(
      dateYmd: dateYmd ?? this.dateYmd,
      consumedMl: consumedMl ?? this.consumedMl,
      entries: entries ?? this.entries,
    );
  }

  Map<String, dynamic> toJson() => {
    'dateYmd': dateYmd,
    'consumedMl': consumedMl,
    'entries': entries.map((e) => e.toJson()).toList(),
  };

  static HydrationState fromJson(Map<String, dynamic> json) {
    return HydrationState(
      dateYmd: (json['dateYmd'] as String?) ?? '',
      consumedMl: (json['consumedMl'] as num?)?.toInt() ?? 0,
      entries:
          (json['entries'] as List<dynamic>?)
              ?.map((e) => HydrationEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
