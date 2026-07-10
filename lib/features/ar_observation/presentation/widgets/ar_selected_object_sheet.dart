import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/custom_button.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/features/ar_observation/domain/entities/ar_sky_object.dart';

class ArSelectedObjectSheet extends StatelessWidget {
  final ArSkyObject object;

  const ArSelectedObjectSheet({super.key, required this.object});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassContainer(
      borderColor: AppColors.primaryAccent.withOpacity(0.28),
      borderRadius: 22,
      shadows: glowShadow(
        color: AppColors.primaryAccent,
        radius: 12,
        opacity: 0.16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(object.icon, color: object.color, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(object.name, style: theme.textTheme.titleLarge),
                    Text(
                      object.type,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.secondaryAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            object.beginnerExplanation,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Meta(text: 'Yükseklik: ${object.altitude.toStringAsFixed(0)}°'),
              _Meta(text: 'Azimut: ${object.azimuth.toStringAsFixed(0)}°'),
              _Meta(text: object.visibilityStatus),
              _Meta(text: 'En iyi: ${object.bestTime}'),
            ],
          ),
          const SizedBox(height: 14),
          CustomButton(
            height: 42,
            text: 'REHBERLİ GÖZLEMİ BAŞLAT',
            icon: Icons.route_rounded,
            onPressed: () => context.push('/guided-tour'),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final String text;

  const _Meta({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withOpacity(0.06),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}
