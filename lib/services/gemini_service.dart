import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../models/mood_entry.dart';

class GeminiService {
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';

  final String apiKey;

  GeminiService({required this.apiKey});

  String _buildPrompt(String userInput, List<String> customScales) {
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    final weekday = DateFormat('EEEE', 'ru_RU').format(now);

    final scalesSection = customScales.isNotEmpty
        ? '''
Также пользователь отслеживает дополнительные шкалы: ${customScales.join(', ')}.
Для каждой шкалы используй ту же 7-балльную систему (1-7).
Если из текста можно определить значение по этим шкалам — добавь их в "custom_scales".
'''
        : '';

    return '''
Ты — AI-ассистент приложения Mind Voice. Твоя задача — проанализировать текст пользователя о его ментальном состоянии и вернуть структурированный JSON.

Сегодня: $today ($weekday).
Текущее время: ${DateFormat('HH:mm').format(now)}.

ПРАВИЛА ОПРЕДЕЛЕНИЯ ВРЕМЕНИ:
- Если пользователь говорит о текущем моменте ("сейчас", "чувствую") — используй сегодняшнюю дату и текущее время суток.
- Если говорит "вчера" — дата вчерашнего дня, period = null (если не уточнил время).
- Если называет день недели — вычисли дату из текущей недели.
- Если указывает время суток ("с утра", "вечером") — установи period: morning/afternoon/evening/night.
- Утро: 6:00-12:00, День: 12:00-17:00, Вечер: 17:00-22:00, Ночь: 22:00-6:00.

ШКАЛА НАСТРОЕНИЯ (1-7):
1 = Ужасное
2 = Плохое
3 = Не очень
4 = Нормальное
5 = Хорошее
6 = Отличное
7 = Восхитительное

$scalesSection

ЗАДАЧА:
1. Определи настроение (mood) пользователя для каждого упомянутого момента времени
2. Определи эмоции (emotions) — конкретные эмоции: злость, радость, тревога, грусть, воодушевление, страх, раздражение, спокойствие, благодарность и т.д.
3. Определи события (events) — конкретные события которые произошли
4. Свяжи эмоции с событиями где возможно

ВЕРНИ ТОЛЬКО ВАЛИДНЫЙ JSON БЕЗ MARKDOWN, без ```json``` оберток. Формат:

{
  "moods": [
    {
      "date": "2025-01-15",
      "period": "morning",
      "mood_value": 5,
      "note": "краткое описание"
    }
  ],
  "emotions": [
    {
      "emotion": "злость",
      "date": "2025-01-15",
      "period": "afternoon",
      "related_event": "конференция"
    }
  ],
  "events": [
    {
      "event": "конференция",
      "date": "2025-01-15",
      "period": "afternoon",
      "emotions": ["злость", "разочарование"]
    }
  ],
  "custom_scales": [
    {
      "scale_name": "Энергия",
      "date": "2025-01-15",
      "period": "morning",
      "value": 3,
      "note": "описание"
    }
  ]
}

ПРИМЕР:
Пользователь: "В среду была конференция, она плохо прошла и я злился. А сегодня с утра настроение хорошее."

Ответ:
{
  "moods": [
    {"date": "2025-01-15", "period": "afternoon", "mood_value": 2, "note": "плохо прошла конференция"},
    {"date": "2025-01-17", "period": "morning", "mood_value": 5, "note": "хорошее настроение с утра"}
  ],
  "emotions": [
    {"emotion": "злость", "date": "2025-01-15", "period": "afternoon", "related_event": "конференция"},
    {"emotion": "разочарование", "date": "2025-01-15", "period": "afternoon", "related_event": "конференция"}
  ],
  "events": [
    {"event": "конференция", "date": "2025-01-15", "period": "afternoon", "emotions": ["злость", "разочарование"]}
  ],
  "custom_scales": []
}

Текст пользователя:
"$userInput"
''';
  }

  Future<AnalysisResult> analyze(String userInput,
      {List<String> customScales = const [], bool isVoice = false}) async {
    final prompt = _buildPrompt(userInput, customScales);

    final response = await http.post(
      Uri.parse('$_baseUrl?key=$apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.3,
          'maxOutputTokens': 2048,
        }
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Gemini API error: ${response.statusCode} — ${response.body}');
    }

    final responseJson = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = responseJson['candidates'] as List<dynamic>?;

    if (candidates == null || candidates.isEmpty) {
      throw Exception('Empty response from Gemini');
    }

    final content = candidates[0]['content'] as Map<String, dynamic>;
    final parts = content['parts'] as List<dynamic>;
    var text = parts[0]['text'] as String;

    // Clean up markdown wrappers if present
    text = text.trim();
    if (text.startsWith('```json')) {
      text = text.substring(7);
    }
    if (text.startsWith('```')) {
      text = text.substring(3);
    }
    if (text.endsWith('```')) {
      text = text.substring(0, text.length - 3);
    }
    text = text.trim();

    final analysisJson = jsonDecode(text) as Map<String, dynamic>;

    return AnalysisResult(
      rawInput: userInput,
      isVoice: isVoice,
      moods: (analysisJson['moods'] as List<dynamic>?)
              ?.map((m) => MoodDataPoint.fromJson(m as Map<String, dynamic>))
              .toList() ??
          [],
      emotions: (analysisJson['emotions'] as List<dynamic>?)
              ?.map((e) => EmotionEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      events: (analysisJson['events'] as List<dynamic>?)
              ?.map((e) => EventEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      customScales: (analysisJson['custom_scales'] as List<dynamic>?)
              ?.map(
                  (s) => ScaleDataPoint.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
