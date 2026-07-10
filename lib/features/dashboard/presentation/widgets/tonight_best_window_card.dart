import 'package:flutter/material.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/features/dashboard/domain/entities/observation_window.dart';

class TonightBestWindowCard extends StatelessWidget {
  final ObservationWindow window;

  const TonightBestWindowCard({super.key, required this.window});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassContainer(
      borderRadius: 20,
      borderColor: AppColors.secondaryAccent.withOpacity(0.28),
      shadows: glowShadow(
        color: AppColors.secondaryAccent,
        radius: 10,
        opacity: 0.12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.nightlight_round,
                color: AppColors.highlight,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "TONIGHT'S BEST WINDOW",
                  style: theme.textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.3,
                    color: AppColors.highlight,
                  ),
                ),
              ),
              _ScorePill(score: window.skyScore),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'En iyi gözlem aralığı: ${window.bestStartTime} - ${window.bestEndTime}',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(
                icon: Icons.track_changes_rounded,
                label: 'Önerilen hedef',
                value: window.recommendedTarget,
              ),
              _InfoChip(
                icon: Icons.tips_and_updates_rounded,
                label: 'İpucu',
                value: window.observationTip,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Neden: ${window.shortReason}',
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  final int score;

  const _ScorePill({required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.success.withOpacity(0.14),
        border: Border.all(color: AppColors.success.withOpacity(0.35)),
      ),
      child: Text(
        'Gökyüzü Puanı: %$score',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.success,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 132),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white.withOpacity(0.05),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.secondaryAccent, size: 16),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelMedium),
                Text(
                  value,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
