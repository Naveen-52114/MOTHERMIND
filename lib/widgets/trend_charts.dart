import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/assessment_model.dart';
import '../models/mood_log.dart';

class MoodSleepTrendChart extends StatelessWidget {
  final List<MoodLog> logs;

  const MoodSleepTrendChart({super.key, required this.logs});

  @override
  Widget build(BuildContext context) {
    final ordered = logs.take(7).toList().reversed.toList();
    if (ordered.isEmpty) {
      return const SizedBox(
        height: 160,
        child: Center(
          child: Text('Log your daily mood to see mood & sleep patterns here.'),
        ),
      );
    }

    final moodSpots = <FlSpot>[];
    final sleepSpots = <FlSpot>[];
    for (int i = 0; i < ordered.length; i++) {
      moodSpots.add(FlSpot(i.toDouble(), ordered[i].moodScore.toDouble()));
      sleepSpots.add(
        FlSpot(i.toDouble(), (ordered[i].sleepHours / 2.0).clamp(0.5, 5.0)),
      );
    }

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: 0.5,
          maxY: 5.5,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (value) => const FlLine(
              color: AppColors.borderSoft,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 1,
                getTitlesWidget: (val, meta) {
                  if (val % 1 != 0 || val < 1 || val > 5) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    val.toInt().toString(),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (val, meta) {
                  final idx = val.toInt();
                  if (idx < 0 || idx >= ordered.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      DateFormat('E').format(ordered[idx].createdAt),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: moodSpots,
              isCurved: true,
              color: AppColors.primaryPurple,
              barWidth: 3.5,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.lavender.withValues(alpha: 0.25),
              ),
            ),
            LineChartBarData(
              spots: sleepSpots,
              isCurved: true,
              color: AppColors.secondaryViolet,
              barWidth: 2.5,
              dashArray: [6, 4],
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}

class AssessmentHistoryChart extends StatelessWidget {
  final List<AssessmentRecord> records;

  const AssessmentHistoryChart({super.key, required this.records});

  @override
  Widget build(BuildContext context) {
    final ordered = records.take(8).toList().reversed.toList();
    if (ordered.isEmpty) {
      return const SizedBox(
        height: 150,
        child: Center(
          child: Text('Completed assessments will appear here over time.'),
        ),
      );
    }

    return SizedBox(
      height: 190,
      child: BarChart(
        BarChartData(
          maxY: 100,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 25,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.borderSoft,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 34,
                interval: 25,
                getTitlesWidget: (v, _) => Text(
                  '${v.toInt()}%',
                  style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, _) {
                  final idx = val.toInt();
                  if (idx < 0 || idx >= ordered.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      DateFormat('MM/dd').format(ordered[idx].createdAt),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(ordered.length, (i) {
            final pct = (ordered[i].normalizedRatio * 100).clamp(2.0, 100.0);
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: pct,
                  width: 18,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(8),
                  ),
                  color: ordered[i].safetyTriggered
                      ? AppColors.urgentRed
                      : AppColors.secondaryViolet,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
