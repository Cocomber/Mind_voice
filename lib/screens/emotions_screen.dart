import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/mood_entry.dart';
import '../theme.dart';

class EmotionsScreen extends StatelessWidget {
  const EmotionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final emotions = provider.allEmotions;
    final events = provider.allEvents;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Эмоции и события'),
      ),
      body: (emotions.isEmpty && events.isEmpty)
          ? const Center(
              child: Text(
                'Пока нет данных об эмоциях и событиях.',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (events.isNotEmpty) ...[
                  const _SectionHeader(title: 'События'),
                  const SizedBox(height: 8),
                  ...events.map((event) => _EventCard(event: event)),
                  const SizedBox(height: 24),
                ],
                if (emotions.isNotEmpty) ...[
                  const _SectionHeader(title: 'Эмоции'),
                  const SizedBox(height: 8),
                  ...emotions.map((emotion) => _EmotionCard(emotion: emotion)),
                ],
              ],
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventEntry event;

  const _EventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event_note_rounded,
                    color: AppTheme.accent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    event.event,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded,
                    color: AppTheme.textMuted, size: 14),
                const SizedBox(width: 4),
                Text(
                  _formatDate(event.date),
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12),
                ),
                if (event.period != null) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.access_time_rounded,
                      color: AppTheme.textMuted, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    event.period!.label,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12),
                  ),
                ],
              ],
            ),
            if (event.emotions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: event.emotions
                    .map((e) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.accent.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            e,
                            style: const TextStyle(
                                color: AppTheme.accent, fontSize: 12),
                          ),
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmotionCard extends StatelessWidget {
  final EmotionEntry emotion;

  const _EmotionCard({required this.emotion});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Icon(Icons.psychology_rounded,
                    color: AppTheme.accent, size: 22),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    emotion.emotion,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        _formatDate(emotion.date),
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12),
                      ),
                      if (emotion.period != null) ...[
                        const Text(' · ',
                            style:
                                TextStyle(color: AppTheme.textMuted)),
                        Text(
                          emotion.period!.label,
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12),
                        ),
                      ],
                      if (emotion.relatedEvent != null) ...[
                        const Text(' · ',
                            style:
                                TextStyle(color: AppTheme.textMuted)),
                        Flexible(
                          child: Text(
                            emotion.relatedEvent!,
                            style: const TextStyle(
                                color: AppTheme.textMuted, fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(String date) {
  try {
    final dt = DateTime.parse(date);
    return DateFormat('d MMMM', 'ru_RU').format(dt);
  } catch (_) {
    return date;
  }
}
