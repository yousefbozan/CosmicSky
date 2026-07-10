import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/providers/service_providers.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/custom_button.dart';
import 'package:stardust/core/widgets/glass_container.dart';

class GuidedSkyTourScreen extends ConsumerStatefulWidget {
  const GuidedSkyTourScreen({super.key});

  @override
  ConsumerState<GuidedSkyTourScreen> createState() =>
      _GuidedSkyTourScreenState();
}

class _GuidedSkyTourScreenState extends ConsumerState<GuidedSkyTourScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tour = ref
        .watch(guidedSkyTourServiceProvider)
        .tonightTour(beginnerMode: ref.watch(beginnerModeProvider));
    final step = tour.steps[_index];
    final progress = (_index + 1) / tour.steps.length;

    return Scaffold(
      body: AnimatedStarBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => context.pop(),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tour.title, style: theme.textTheme.titleLarge),
                          Text(
                            tour.subtitle,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.white10,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.highlight,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: GlassContainer(
                    borderRadius: 22,
                    borderColor: AppColors.primaryAccent.withOpacity(0.28),
                    padding: const EdgeInsets.all(20),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${tour.steps.length} ADIMDAN ${_index + 1}. ADIM',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: AppColors.highlight,
                              letterSpacing: 1.3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Icon(
                            Icons.explore_rounded,
                            color: AppColors.secondaryAccent,
                            size: 44,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            step.title,
                            style: theme.textTheme.displayMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            step.targetName,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.highlight,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _TourInfo(
                            icon: Icons.navigation_rounded,
                            text: step.direction,
                          ),
                          _TourInfo(
                            icon: Icons.timer_outlined,
                            text: step.estimatedTime,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            step.beginnerExplanation,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          CustomButton(
                            text: step.actionLabel.toUpperCase(),
                            icon: step.actionRoute == '/ar-observation'
                                ? Icons.camera_alt_rounded
                                : Icons.map_rounded,
                            onPressed: () => context.push(step.actionRoute),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'ÖNCEKİ',
                        isSecondary: true,
                        onPressed: _index == 0
                            ? () {}
                            : () => setState(() => _index--),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: _index == tour.steps.length - 1
                            ? 'BİTİR'
                            : 'SONRAKİ',
                        onPressed: () {
                          if (_index == tour.steps.length - 1) {
                            context.pop();
                          } else {
                            setState(() => _index++);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TourInfo extends StatelessWidget {
  final IconData icon;
  final String text;

  const _TourInfo({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.secondaryAccent, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
