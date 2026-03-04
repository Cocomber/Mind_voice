import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final entries = provider.entries;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('История записей'),
      ),
      body: entries.isEmpty
          ? const Center(
              child: Text(
                'Пока нет записей.',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Dismissible(
                  key: Key(entry.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade800,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete_outline,
                        color: Colors.white),
                  ),
                  onDismissed: (_) => provider.deleteEntry(entry.id),
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _showEntryDetail(context, entry),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  entry.isVoice
                                      ? Icons.mic_rounded
                                      : Icons.edit_note_rounded,
                                  color: AppTheme.accent,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('d MMM yyyy, HH:mm', 'ru_RU')
                                      .format(entry.createdAt),
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const Spacer(),
                                _buildBadge(
                                    '${entry.moods.length}',
                                    Icons.mood_rounded),
                                const SizedBox(width: 6),
                                _buildBadge(
                                    '${entry.emotions.length}',
                                    Icons.psychology_rounded),
                                const SizedBox(width: 6),
                                _buildBadge(
                                    '${entry.events.length}',
                                    Icons.event_note_rounded),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              entry.rawInput,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildBadge(String count, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppTheme.textMuted),
        const SizedBox(width: 2),
        Text(count,
            style:
                const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
      ],
    );
  }

  void _showEntryDetail(BuildContext context, dynamic entry) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (ctx, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              DateFormat('d MMMM yyyy, HH:mm', 'ru_RU')
                  .format(entry.createdAt),
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            const Text('Ваш текст:',
                style: TextStyle(
                    color: AppTheme.textMuted, fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              entry.rawInput,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            if (entry.moods.isNotEmpty) ...[
              const Text('Настроения:',
                  style: TextStyle(
                      color: AppTheme.accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...entry.moods.map<Widget>((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${m.moodLevel.emoji} ${m.moodLevel.label} — ${m.date}${m.period != null ? ' (${m.period!.label})' : ''}${m.note != null ? '\n   ${m.note}' : ''}',
                      style: const TextStyle(
                          color: AppTheme.textPrimary, fontSize: 13),
                    ),
                  )),
              const SizedBox(height: 16),
            ],
            if (entry.emotions.isNotEmpty) ...[
              const Text('Эмоции:',
                  style: TextStyle(
                      color: AppTheme.accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...entry.emotions.map<Widget>((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${e.emotion} — ${e.date}${e.period != null ? ' (${e.period!.label})' : ''}${e.relatedEvent != null ? ' → ${e.relatedEvent}' : ''}',
                      style: const TextStyle(
                          color: AppTheme.textPrimary, fontSize: 13),
                    ),
                  )),
              const SizedBox(height: 16),
            ],
            if (entry.events.isNotEmpty) ...[
              const Text('События:',
                  style: TextStyle(
                      color: AppTheme.accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...entry.events.map<Widget>((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${e.event} — ${e.date}${e.period != null ? ' (${e.period!.label})' : ''}\n   Эмоции: ${e.emotions.join(', ')}',
                      style: const TextStyle(
                          color: AppTheme.textPrimary, fontSize: 13),
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}
