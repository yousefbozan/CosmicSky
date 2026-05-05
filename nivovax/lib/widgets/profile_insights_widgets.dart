import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:nivovax/data/profile_radar_categories.dart';

/// Son 365 gün: her sütun 1 hafta, satırlar üstten alta (GitHub benzeri ısı).
class ReadingHeatMapGit extends StatelessWidget {
  const ReadingHeatMapGit({super.key, required this.levels});

  /// Uzunluk 365, [0] = en eski gün (bugünden 364 gün önce).
  final List<int> levels;

  static const _colors = [
    Color(0xFFEBEDF0),
    Color(0xFF9BE9A8),
    Color(0xFF40C463),
    Color(0xFF30A14E),
    Color(0xFF216E39),
  ];

  @override
  Widget build(BuildContext context) {
    if (levels.length < 365) {
      return const SizedBox.shrink();
    }
    const cols = 53;
    const rows = 7;
    const cell = 11.0;
    const gap = 3.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(rows, (row) {
              return Padding(
                padding: const EdgeInsets.only(bottom: gap),
                child: Row(
                  children: List.generate(cols, (col) {
                    final idx = col * rows + row;
                    if (idx >= levels.length) {
                      return SizedBox(width: cell + gap, height: cell);
                    }
                    final lev = levels[idx].clamp(0, 4);
                    return Container(
                      width: cell + gap,
                      height: cell,
                      alignment: Alignment.center,
                      child: Container(
                        width: cell,
                        height: cell,
                        decoration: BoxDecoration(
                          color: _colors[lev],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class FavoriteGenresRadar extends StatelessWidget {
  const FavoriteGenresRadar({
    super.key,
    required this.values,
  });

  /// [profileRadarAxes] ile aynı uzunlukta, 0–10 arası normalize.
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    if (values.length != profileRadarAxes.length) {
      return const SizedBox.shrink();
    }
    final hasData = values.any((v) => v > 0.05);
    if (!hasData) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Kitap eklerken tür seç; kütüphanene göre grafik dolacak.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
      );
    }

    final entries = values.map((v) => RadarEntry(value: v)).toList();

    return SizedBox(
      height: 280,
      child: RadarChart(
        RadarChartData(
          radarShape: RadarShape.polygon,
          tickCount: 5,
          ticksTextStyle: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 9,
          ),
          titleTextStyle: TextStyle(
            color: Colors.grey.shade800,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          getTitle: (index, angle) {
            if (index < profileRadarAxes.length) {
              return RadarChartTitle(
                text: profileRadarAxes[index].label,
                angle: angle,
              );
            }
            return const RadarChartTitle(text: '');
          },
          dataSets: [
            RadarDataSet(
              fillColor: const Color(0xFF6366F1).withValues(alpha: 0.25),
              borderColor: const Color(0xFF6366F1),
              borderWidth: 2,
              entryRadius: 3,
              dataEntries: entries,
            ),
          ],
          gridBorderData: BorderSide(color: Colors.grey.shade300, width: 1),
          radarBorderData: BorderSide(color: Colors.grey.shade400, width: 1),
          tickBorderData: BorderSide(color: Colors.grey.shade300),
          radarTouchData: RadarTouchData(enabled: false),
        ),
      ),
    );
  }
}

class ReadingBadgesRow extends StatelessWidget {
  const ReadingBadgesRow({super.key, required this.badges});

  final List<Map<String, dynamic>> badges;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: badges.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final b = badges[i];
          final unlocked = b['unlocked'] == true;
          return Container(
            width: 118,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: unlocked
                  ? const Color(0xFFEEF2FF)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: unlocked
                    ? const Color(0xFF6366F1).withValues(alpha: 0.4)
                    : Colors.grey.shade300,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  unlocked ? Icons.military_tech_rounded : Icons.lock_outline,
                  color: unlocked ? const Color(0xFF6366F1) : Colors.grey,
                  size: 28,
                ),
                const SizedBox(height: 8),
                Text(
                  b['title']?.toString() ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: unlocked ? Colors.black87 : Colors.grey.shade600,
                  ),
                ),
                const Spacer(),
                Text(
                  unlocked ? 'Açıldı' : 'Kilitli',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: unlocked ? Colors.green.shade700 : Colors.grey,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
