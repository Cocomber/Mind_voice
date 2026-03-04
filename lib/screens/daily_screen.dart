import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/mood_entry.dart';
import '../theme.dart';

class DailyScreen extends StatelessWidget {
  const DailyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final dates = provider.datesWithData;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('По дням'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: AppTheme.textSecondary),
            onPressed: () => _showScalesDialog(context, provider),
          ),
        ],
      ),
      body: dates.isEmpty
          ? const Center(
              child: Text(
                'Пока нет данных по дням.',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: dates.length,
              itemBuilder: (context, index) {
                final date = dates[index];
                return _DayCard(
                  date: date,
                  data: provider.getDataForDate(date),
                );
              },
            ),
    );
  }

  void _showScalesDialog(BuildContext context, AppProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: const Text('Пользовательские шкалы',
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Добавьте свои шкалы для отслеживания (например: Энергия, Тревога, Продуктивность)',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: const TextStyle(
                          color: AppTheme.textPrimary, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Название шкалы...',
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add_circle_rounded,
                        color: AppTheme.accent),
                    onPressed: () {
                      if (controller.text.trim().isNotEmpty) {
                        provider.addCustomScale(controller.text.trim());
                        controller.clear();
                        setState(() {});
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...provider.customScales.map((scale) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(scale,
                        style: const TextStyle(
                            color: AppTheme.textPrimary, fontSize: 14)),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: Colors.red, size: 20),
                      onPressed: () {
                        provider.removeCustomScale(scale);
                        setState(() {});
                      },
                    ),
                  )),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Готово'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  final String date;
  final Map<String, dynamic> data;

  const _DayCard({required this.date, required this.data});

  @override
  Widget build(BuildContext context) {
    final moods = data['moods'] as List<MoodDataPoint>;
    final emotions = data['emotions'] as List<EmotionEntry>;
    final events = data['events'] as List<EventEntry>;
    final scales = data['scales'] as List<ScaleDataPoint>;

    String dateLabel;
    try {
      final dt = DateTime.parse(date);
      dateLabel = DateFormat('d MMMM, EEEE', 'ru_RU').format(dt);
    } catch (_) {
      dateLabel = date;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          title: Text(
            dateLabel,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Row(
            children: [
              if (moods.isNotEmpty) _miniChip(moods.first.moodLevel.emoji),
              if (emotions.isNotEmpty)
                _miniChip('${emotions.length} эмоций'),
              if (events.isNotEmpty)
                _miniChip('${events.length} событий'),
            ],
          ),
          children: [
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (moods.isNotEmpty) ...[
                    const _DaySectionTitle(title: 'Настроение'),
                    const SizedBox(height: 4),
                    ...moods.map((m) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Text(m.moodLevel.emoji,
                                  style: const TextStyle(fontSize: 16)),
                              const SizedBox(width: 6),
                              Text(
                                m.moodLevel.label,
                                style: TextStyle(
                                  color: AppTheme.moodColor(m.moodValue),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (m.period != null) ...[
                                const SizedBox(width: 6),
                                Text(
                                  '(${m.period!.label})',
                                  style: const TextStyle(
                                      color: AppTheme.textMuted, fontSize: 12),
                                ),
                              ],
                              if (m.note != null) ...[
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    m.note!,
                                    style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 12),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        )),
                    const SizedBox(height: 8),
                  ],
                  if (emotions.isNotEmpty) ...[
                    const _DaySectionTitle(title: 'Эмоции'),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: emotions
                          .map((e) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.accent.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${e.emotion}${e.period != null ? ' (${e.period!.label})' : ''}',
                                  style: const TextStyle(
                                      color: AppTheme.accent, fontSize: 12),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (events.isNotEmpty) ...[
                    const _DaySectionTitle(title: 'События'),
                    const SizedBox(height: 4),
                    ...events.map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ',
                                  style: TextStyle(
                                      color: AppTheme.accent, fontSize: 13)),
                              Expanded(
                                child: Text(
                                  '${e.event}${e.period != null ? ' (${e.period!.label})' : ''}'
                                  '${e.emotions.isNotEmpty ? ' — ${e.emotions.join(", ")}' : ''}',
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                  if (scales.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    const _DaySectionTitle(title: 'Шкалы'),
                    const SizedBox(height: 4),
                    ...scales.map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Text(
                                '${s.scaleName}: ',
                                style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 13),
                              ),
                              Text(
                                '${s.value}/7',
                                style: const TextStyle(
                                    color: AppTheme.accent,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600),
                              ),
                              if (s.period != null)
                                Text(
                                  ' (${s.period!.label})',
                                  style: const TextStyle(
                                      color: AppTheme.textMuted, fontSize: 12),
                                ),
                            ],
                          ),
                        )),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniChip(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Text(
        text,
        style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
      ),
    );
  }
}

class _DaySectionTitle extends StatelessWidget {
  final String title;

  const _DaySectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }
}
