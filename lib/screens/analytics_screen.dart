import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/mood_entry.dart';
import '../theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedScale = 'Настроение';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final scales = ['Настроение', ...provider.customScales];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Аналитика'),
      ),
      body: Column(
        children: [
          // Scale selector
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: scales.length,
              itemBuilder: (context, index) {
                final scale = scales[index];
                final isSelected = scale == _selectedScale;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(scale),
                    selected: isSelected,
                    onSelected: (_) =>
                        setState(() => _selectedScale = scale),
                    backgroundColor: AppTheme.surfaceLight,
                    selectedColor: AppTheme.accent.withOpacity(0.2),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppTheme.accent
                          : AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? AppTheme.accent.withOpacity(0.5)
                          : Colors.transparent,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Chart
          Expanded(
            child: _selectedScale == 'Настроение'
                ? _buildMoodChart(provider)
                : _buildScaleChart(provider, _selectedScale),
          ),

          // Legend
          _buildLegend(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildMoodChart(AppProvider provider) {
    final moods = provider.allMoods;
    if (moods.isEmpty) {
      return const Center(
        child: Text(
          'Пока нет данных.\nРасскажите о своём состоянии на главном экране.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textMuted, fontSize: 15),
        ),
      );
    }

    final spots = <FlSpot>[];
    final labels = <int, String>{};

    for (var i = 0; i < moods.length; i++) {
      spots.add(FlSpot(i.toDouble(), moods[i].moodValue.toDouble()));
      labels[i] = _formatDateLabel(moods[i].date, moods[i].period);
    }

    return _buildChart(spots, labels, moods.length);
  }

  Widget _buildScaleChart(AppProvider provider, String scaleName) {
    final data = provider.allCustomScaleData
        .where((s) => s.scaleName == scaleName)
        .toList();

    if (data.isEmpty) {
      return Center(
        child: Text(
          'Нет данных по шкале "$scaleName"',
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 15),
        ),
      );
    }

    final spots = <FlSpot>[];
    final labels = <int, String>{};

    for (var i = 0; i < data.length; i++) {
      spots.add(FlSpot(i.toDouble(), data[i].value.toDouble()));
      labels[i] = _formatDateLabel(data[i].date, data[i].period);
    }

    return _buildChart(spots, labels, data.length);
  }

  Widget _buildChart(
      List<FlSpot> spots, Map<int, String> labels, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InteractiveViewer(
        minScale: 1.0,
        maxScale: 3.0,
        child: LineChart(
          LineChartData(
            minY: 0.5,
            maxY: 7.5,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 1,
              getDrawingHorizontalLine: (value) => FlLine(
                color: AppTheme.surfaceLight,
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  reservedSize: 30,
                  getTitlesWidget: (value, meta) {
                    if (value < 1 || value > 7) return const SizedBox.shrink();
                    return Text(
                      value.toInt().toString(),
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (!labels.containsKey(idx)) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        labels[idx]!,
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 9,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),
              ),
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.3,
                color: AppTheme.accent,
                barWidth: 2.5,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) {
                    return FlDotCirclePainter(
                      radius: 4,
                      color: AppTheme.moodColor(spot.y.toInt()),
                      strokeWidth: 2,
                      strokeColor: AppTheme.background,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.accent.withOpacity(0.15),
                      AppTheme.accent.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => AppTheme.surfaceLight,
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) {
                    final moodLevel =
                        MoodLevelExtension.fromValue(spot.y.toInt());
                    return LineTooltipItem(
                      '${moodLevel.emoji} ${moodLevel.label}\n${labels[spot.x.toInt()] ?? ''}',
                      const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 12,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: List.generate(7, (i) {
          final level = MoodLevel.values[i];
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppTheme.moodColors[i],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                level.label,
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 10,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  String _formatDateLabel(String date, DayPeriod? period) {
    try {
      final dt = DateTime.parse(date);
      final dayStr = DateFormat('dd.MM').format(dt);
      if (period != null) {
        return '$dayStr\n${period.label}';
      }
      return dayStr;
    } catch (_) {
      return date;
    }
  }
}
