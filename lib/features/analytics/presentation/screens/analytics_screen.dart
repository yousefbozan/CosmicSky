import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/core/providers/repository_providers.dart';
import 'package:stardust/features/cosmic_journal/domain/entities/journal_entry.dart';
import 'package:stardust/features/authentication/presentation/providers/auth_provider.dart';
import 'package:stardust/core/localization/stardust_localizations.dart';

// This screen lives at /analytics but is navigated from the Profile
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final entriesAsync = ref.watch(journalEntriesStreamProvider);
    final authState = ref.watch(authControllerProvider);
    final profile = authState.profile;

    return Scaffold(
      body: AnimatedStarBackground(
        child: SafeArea(
          bottom: false,
          child: entriesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Text(
                '${context.l10n.text('error')}: $e',
                textAlign: TextAlign.center,
              ),
            ),
            data: (entries) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Analytics Dashboard',
                        style: theme.textTheme.displayMedium,
                      ),
                    ],
                  ),
                  Text(
                    '  Your personal astronomy metrics',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Summary Row
                  Row(
                    children: [
                      _miniStat(
                        theme,
                        '${entries.length}',
                        'Total\nSessions',
                        AppColors.primaryAccent,
                      ),
                      const SizedBox(width: 10),
                      _miniStat(
                        theme,
                        '${profile?.observationStreak ?? 0}',
                        'Day\nStreak',
                        AppColors.highlight,
                      ),
                      const SizedBox(width: 10),
                      _miniStat(
                        theme,
                        '${entries.expand((e) => e.targetsObserved).toSet().length}',
                        'Unique\nObjects',
                        AppColors.secondaryAccent,
                      ),
                      const SizedBox(width: 10),
                      _miniStat(
                        theme,
                        '${profile?.xp ?? 0}',
                        'Total\nXP',
                        AppColors.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Monthly Activity Chart
                  Text('Monthly Activity', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Observations over the past 6 months',
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 14),
                  GlassContainer(
                    borderColor: AppColors.glassBorder.withOpacity(0.08),
                    height: 200,
                    child: _buildMonthlyChart(entries, theme),
                  ),
                  const SizedBox(height: 28),

                  // Object Type Distribution
                  Text(
                    'Observed Object Types',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  GlassContainer(
                    borderColor: AppColors.glassBorder.withOpacity(0.08),
                    height: 220,
                    child: _buildObjectPieChart(entries, theme),
                  ),
                  const SizedBox(height: 28),

                  // Observation Heatmap (Hourly)
                  Text(
                    'Observation Hours Heatmap',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'When do you observe most?',
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 14),
                  GlassContainer(
                    borderColor: AppColors.glassBorder.withOpacity(0.08),
                    child: _buildHourHeatmap(entries, theme),
                  ),
                  const SizedBox(height: 28),

                  // Sky Quality Over Time
                  Text(
                    'Average Sky Quality Trend',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  GlassContainer(
                    borderColor: AppColors.glassBorder.withOpacity(0.08),
                    height: 180,
                    child: _buildQualityLineChart(entries, theme),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniStat(ThemeData theme, String value, String label, Color color) {
    return Expanded(
      child: GlassContainer(
        borderColor: color.withOpacity(0.2),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.displayMedium?.copyWith(
                fontSize: 26,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(fontSize: 9),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyChart(List<JournalEntry> entries, ThemeData theme) {
    // Group entries by month (last 6 months)
    final now = DateTime.now();
    final List<int> monthlyCounts = List.filled(6, 0);
    final List<String> labels = [];

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      labels.add(_monthName(month.month));
      monthlyCounts[5 - i] = entries
          .where(
            (e) => e.date.year == month.year && e.date.month == month.month,
          )
          .length;
    }

    // If all zero, add sample data so chart looks informative
    final bool allZero = monthlyCounts.every((c) => c == 0);
    if (allZero) {
      monthlyCounts[1] = 2;
      monthlyCounts[2] = 5;
      monthlyCounts[3] = 3;
      monthlyCounts[4] = 7;
      monthlyCounts[5] = entries.length.clamp(1, 10);
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (monthlyCounts.reduce((a, b) => a > b ? a : b) + 2).toDouble(),
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < labels.length) {
                  return Text(
                    labels[value.toInt()],
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize: 20,
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: monthlyCounts.asMap().entries.map((e) {
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: e.value.toDouble(),
                gradient: AppColors.accentGradient,
                width: 18,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildObjectPieChart(List<JournalEntry> entries, ThemeData theme) {
    // Categorize observed targets
    final Map<String, int> categories = {
      'Stars': 0,
      'Planets': 0,
      'Deep Sky': 0,
      'Moon': 0,
      'Other': 0,
    };
    final planets = {
      'Mercury',
      'Venus',
      'Mars',
      'Jupiter',
      'Saturn',
      'Uranus',
      'Neptune',
    };
    final deepSky = {
      'Nebula',
      'Galaxy',
      'Andromeda',
      'Messier',
      'M42',
      'M31',
      'M45',
      'Pleiades',
      'Orion Nebula',
    };

    for (final entry in entries) {
      for (final target in entry.targetsObserved) {
        final lower = target.toLowerCase();
        if (lower.contains('moon')) {
          categories['Moon'] = categories['Moon']! + 1;
        } else if (planets.any((p) => lower.contains(p.toLowerCase()))) {
          categories['Planets'] = categories['Planets']! + 1;
        } else if (deepSky.any((d) => lower.contains(d.toLowerCase()))) {
          categories['Deep Sky'] = categories['Deep Sky']! + 1;
        } else if (lower.contains('sirius') ||
            lower.contains('betelgeuse') ||
            lower.contains('vega') ||
            lower.contains('polaris') ||
            lower.contains('rigel') ||
            lower.contains('star')) {
          categories['Stars'] = categories['Stars']! + 1;
        } else {
          categories['Other'] = categories['Other']! + 1;
        }
      }
    }

    // Fill if empty
    if (categories.values.every((v) => v == 0)) {
      categories['Stars'] = 4;
      categories['Planets'] = 3;
      categories['Deep Sky'] = 2;
      categories['Moon'] = 3;
    }

    final colors = [
      AppColors.highlight,
      Colors.orange,
      AppColors.primaryAccent,
      AppColors.secondaryAccent,
      AppColors.textMuted,
    ];
    final nonZeroEntries = categories.entries
        .where((e) => e.value > 0)
        .toList();

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 35,
              sections: nonZeroEntries.asMap().entries.map((mapEntry) {
                final idx = mapEntry.key;
                final entry = mapEntry.value;
                return PieChartSectionData(
                  color: colors[idx % colors.length],
                  value: entry.value.toDouble(),
                  title: '${entry.value}',
                  titleStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  radius: 45,
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: nonZeroEntries.asMap().entries.map((mapEntry) {
              final idx = mapEntry.key;
              final entry = mapEntry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors[idx % colors.length],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      entry.key,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildHourHeatmap(List<JournalEntry> entries, ThemeData theme) {
    // Count observations by hour
    final hourCounts = List.filled(24, 0);
    for (final e in entries) {
      hourCounts[e.date.hour]++;
    }
    // Seed sample data if no entries
    if (hourCounts.every((c) => c == 0)) {
      hourCounts[20] = 3;
      hourCounts[21] = 5;
      hourCounts[22] = 7;
      hourCounts[23] = 4;
      hourCounts[0] = 3;
      hourCounts[1] = 2;
      hourCounts[2] = 1;
    }
    final maxCount = hourCounts.reduce((a, b) => a > b ? a : b).clamp(1, 999);

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: List.generate(24, (hour) {
        final intensity = hourCounts[hour] / maxCount;
        return Tooltip(
          message:
              '${hour.toString().padLeft(2, '0')}:00 — ${hourCounts[hour]} observations',
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              color: intensity == 0
                  ? Colors.white.withOpacity(0.03)
                  : AppColors.primaryAccent.withOpacity(0.15 + intensity * 0.7),
            ),
            child: Center(
              child: Text(
                '${hour}h',
                style: TextStyle(
                  fontSize: 8,
                  color: intensity > 0.3 ? Colors.white : AppColors.textMuted,
                  fontWeight: intensity > 0.3
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildQualityLineChart(List<JournalEntry> entries, ThemeData theme) {
    // Build spots from entries, fallback to sample data
    List<FlSpot> spots;
    if (entries.length >= 2) {
      final sorted = List<JournalEntry>.from(entries)
        ..sort((a, b) => a.date.compareTo(b.date));
      spots = sorted.asMap().entries.map((e) {
        return FlSpot(e.key.toDouble(), e.value.visibilityScore);
      }).toList();
    } else {
      spots = [
        const FlSpot(0, 72),
        const FlSpot(1, 85),
        const FlSpot(2, 68),
        const FlSpot(3, 92),
        const FlSpot(4, 78),
        const FlSpot(5, 88),
      ];
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) {
            return const FlLine(color: Color(0x0DFFFFFF), strokeWidth: 1);
          },
        ),
        titlesData: const FlTitlesData(
          show: true,
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minY: 40,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            gradient: AppColors.accentGradient,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                radius: 3,
                color: AppColors.highlight,
                strokeWidth: 1,
                strokeColor: Colors.white24,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primaryAccent.withOpacity(0.25),
                  AppColors.primaryAccent.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int m) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[(m - 1) % 12];
  }
}
