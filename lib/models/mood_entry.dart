import 'package:uuid/uuid.dart';

/// 7-point mood scale
enum MoodLevel {
  terrible,   // 1 - Ужасное
  bad,        // 2 - Плохое
  notGreat,   // 3 - Не очень
  normal,     // 4 - Нормальное
  good,       // 5 - Хорошее
  great,      // 6 - Отличное
  amazing,    // 7 - Восхитительное
}

extension MoodLevelExtension on MoodLevel {
  int get value => index + 1;

  String get label {
    switch (this) {
      case MoodLevel.terrible:
        return 'Ужасное';
      case MoodLevel.bad:
        return 'Плохое';
      case MoodLevel.notGreat:
        return 'Не очень';
      case MoodLevel.normal:
        return 'Нормальное';
      case MoodLevel.good:
        return 'Хорошее';
      case MoodLevel.great:
        return 'Отличное';
      case MoodLevel.amazing:
        return 'Восхитительное';
    }
  }

  String get emoji {
    switch (this) {
      case MoodLevel.terrible:
        return '😫';
      case MoodLevel.bad:
        return '😞';
      case MoodLevel.notGreat:
        return '😕';
      case MoodLevel.normal:
        return '😐';
      case MoodLevel.good:
        return '🙂';
      case MoodLevel.great:
        return '😊';
      case MoodLevel.amazing:
        return '🤩';
    }
  }

  static MoodLevel fromValue(int value) {
    return MoodLevel.values[value.clamp(1, 7) - 1];
  }
}

/// Time of day period
enum DayPeriod {
  morning,   // Утро
  afternoon, // День
  evening,   // Вечер
  night,     // Ночь
}

extension DayPeriodExtension on DayPeriod {
  String get label {
    switch (this) {
      case DayPeriod.morning:
        return 'Утро';
      case DayPeriod.afternoon:
        return 'День';
      case DayPeriod.evening:
        return 'Вечер';
      case DayPeriod.night:
        return 'Ночь';
    }
  }

  static DayPeriod? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'morning':
      case 'утро':
        return DayPeriod.morning;
      case 'afternoon':
      case 'день':
        return DayPeriod.afternoon;
      case 'evening':
      case 'вечер':
        return DayPeriod.evening;
      case 'night':
      case 'ночь':
        return DayPeriod.night;
      default:
        return null;
    }
  }
}

/// A single mood data point
class MoodDataPoint {
  final String date; // yyyy-MM-dd
  final DayPeriod? period;
  final int moodValue; // 1-7
  final String? note;

  MoodDataPoint({
    required this.date,
    this.period,
    required this.moodValue,
    this.note,
  });

  MoodLevel get moodLevel => MoodLevelExtension.fromValue(moodValue);

  Map<String, dynamic> toJson() => {
        'date': date,
        'period': period?.name,
        'mood_value': moodValue,
        'note': note,
      };

  factory MoodDataPoint.fromJson(Map<String, dynamic> json) => MoodDataPoint(
        date: json['date'] as String,
        period: DayPeriodExtension.fromString(json['period'] as String?),
        moodValue: json['mood_value'] as int,
        note: json['note'] as String?,
      );
}

/// Custom scale data point (e.g. Energy, Anxiety)
class ScaleDataPoint {
  final String scaleName;
  final String date;
  final DayPeriod? period;
  final int value; // 1-7
  final String? note;

  ScaleDataPoint({
    required this.scaleName,
    required this.date,
    this.period,
    required this.value,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'scale_name': scaleName,
        'date': date,
        'period': period?.name,
        'value': value,
        'note': note,
      };

  factory ScaleDataPoint.fromJson(Map<String, dynamic> json) => ScaleDataPoint(
        scaleName: json['scale_name'] as String,
        date: json['date'] as String,
        period: DayPeriodExtension.fromString(json['period'] as String?),
        value: json['value'] as int,
        note: json['note'] as String?,
      );
}

/// Emotion detected by AI
class EmotionEntry {
  final String emotion;
  final String date;
  final DayPeriod? period;
  final String? relatedEvent;

  EmotionEntry({
    required this.emotion,
    required this.date,
    this.period,
    this.relatedEvent,
  });

  Map<String, dynamic> toJson() => {
        'emotion': emotion,
        'date': date,
        'period': period?.name,
        'related_event': relatedEvent,
      };

  factory EmotionEntry.fromJson(Map<String, dynamic> json) => EmotionEntry(
        emotion: json['emotion'] as String,
        date: json['date'] as String,
        period: DayPeriodExtension.fromString(json['period'] as String?),
        relatedEvent: json['related_event'] as String?,
      );
}

/// Event detected by AI
class EventEntry {
  final String event;
  final String date;
  final DayPeriod? period;
  final List<String> emotions;

  EventEntry({
    required this.event,
    required this.date,
    this.period,
    this.emotions = const [],
  });

  Map<String, dynamic> toJson() => {
        'event': event,
        'date': date,
        'period': period?.name,
        'emotions': emotions,
      };

  factory EventEntry.fromJson(Map<String, dynamic> json) => EventEntry(
        event: json['event'] as String,
        date: json['date'] as String,
        period: DayPeriodExtension.fromString(json['period'] as String?),
        emotions: (json['emotions'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
      );
}

/// Full AI analysis result
class AnalysisResult {
  final String id;
  final DateTime createdAt;
  final String rawInput;
  final bool isVoice;
  final List<MoodDataPoint> moods;
  final List<EmotionEntry> emotions;
  final List<EventEntry> events;
  final List<ScaleDataPoint> customScales;

  AnalysisResult({
    String? id,
    DateTime? createdAt,
    required this.rawInput,
    this.isVoice = false,
    this.moods = const [],
    this.emotions = const [],
    this.events = const [],
    this.customScales = const [],
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'created_at': createdAt.toIso8601String(),
        'raw_input': rawInput,
        'is_voice': isVoice,
        'moods': moods.map((m) => m.toJson()).toList(),
        'emotions': emotions.map((e) => e.toJson()).toList(),
        'events': events.map((e) => e.toJson()).toList(),
        'custom_scales': customScales.map((s) => s.toJson()).toList(),
      };

  factory AnalysisResult.fromJson(Map<String, dynamic> json) => AnalysisResult(
        id: json['id'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : null,
        rawInput: json['raw_input'] as String? ?? '',
        isVoice: json['is_voice'] as bool? ?? false,
        moods: (json['moods'] as List<dynamic>?)
                ?.map((m) => MoodDataPoint.fromJson(m as Map<String, dynamic>))
                .toList() ??
            [],
        emotions: (json['emotions'] as List<dynamic>?)
                ?.map((e) => EmotionEntry.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        events: (json['events'] as List<dynamic>?)
                ?.map((e) => EventEntry.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        customScales: (json['custom_scales'] as List<dynamic>?)
                ?.map(
                    (s) => ScaleDataPoint.fromJson(s as Map<String, dynamic>))
                .toList() ??
            [],
      );
}
