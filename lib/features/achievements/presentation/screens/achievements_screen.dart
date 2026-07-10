import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/core/providers/repository_providers.dart';
import 'package:stardust/features/achievements/domain/entities/achievement.dart';
import 'package:stardust/features/authentication/presentation/providers/auth_provider.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  // Astronomer levels with thresholds
  static const List<Map<String, dynamic>> _levels = [
    {'title': 'Stargazer', 'xp': 0, 'icon': Icons.star_border_rounded},
    {'title': 'Sky Watcher', 'xp': 200, 'icon': Icons.visibility_rounded},
    {'title': 'Planet Hunter', 'xp': 500, 'icon': Icons.travel_explore_rounded},
    {'title': 'Deep Space Explorer', 'xp': 1000, 'icon': Icons.explore_rounded},
    {
      'title': 'Cosmic Navigator',
      'xp': 2000,
      'icon': Icons.auto_awesome_rounded,
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final achievementsAsync = ref.watch(achievementsStreamProvider);
    final profile = authState.profile;

    final currentXp = profile?.xp ?? 0;
    final currentLevelTitle = profile?.astronomerLevel ?? 'Stargazer';
    final currentLevelIdx = _levels.indexWhere(
      (l) => l['title'] == currentLevelTitle,
    );
    final nextLevel = currentLevelIdx < _levels.length - 1
        ? _levels[currentLevelIdx + 1]
        : null;
    final nextLevelXp = nextLevel != null ? nextLevel['xp'] as int : currentXp;
    final prevLevelXp = _levels[currentLevelIdx]['xp'] as int;
    final levelProgress = nextLevel != null
        ? (currentXp - prevLevelXp) /
              (nextLevelXp - prevLevelXp).clamp(1, 999999)
        : 1.0;

    return Scaffold(
      body: AnimatedStarBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Text('Achievements', style: theme.textTheme.displayMedium),
                Text(
                  'Your cosmic journey milestones',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),

                // Level Progress Card
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: glowShadow(
                      color: AppColors.primaryAccent,
                      radius: 12,
                      opacity: 0.25,
                    ),
                  ),
                  child: GlassContainer(
                    borderRadius: 20,
                    borderColor: AppColors.primaryAccent.withOpacity(0.3),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.accentGradient,
                                boxShadow: glowShadow(
                                  color: AppColors.primaryAccent,
                                  radius: 10,
                                ),
                              ),
                              child: Icon(
                                _levels[currentLevelIdx]['icon'] as IconData,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentLevelTitle,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: AppColors.highlight,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '$currentXp XP earned',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (nextLevel != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Next Level',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                  Text(
                                    nextLevel['title'] as String,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: AppColors.secondaryAccent,
                                    ),
                                  ),
                                  Text(
                                    '${nextLevelXp - currentXp} XP to go',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(fontSize: 10),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: levelProgress.clamp(0.0, 1.0),
                            backgroundColor: Colors.white10,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primaryAccent,
                            ),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Level Progression Road Map
                Text('Astronomer Levels', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _levels.length,
                    itemBuilder: (ctx, i) {
                      final lvl = _levels[i];
                      final unlocked = currentXp >= (lvl['xp'] as int);
                      return Container(
                        width: 110,
                        margin: const EdgeInsets.only(right: 10),
                        child: GlassContainer(
                          borderColor: unlocked
                              ? AppColors.primaryAccent.withOpacity(0.4)
                              : AppColors.glassBorder.withOpacity(0.08),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                lvl['icon'] as IconData,
                                color: unlocked
                                    ? AppColors.highlight
                                    : AppColors.textMuted,
                                size: 22,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                lvl['title'] as String,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: unlocked
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: unlocked
                                      ? AppColors.textPrimary
                                      : AppColors.textMuted,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${lvl['xp']} XP',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: unlocked
                                      ? AppColors.secondaryAccent
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),

                // Achievements Grid
                Text('Badge Collection', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                achievementsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text(
                    'Error: $e',
                    style: const TextStyle(color: AppColors.error),
                  ),
                  data: (achievements) => GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                    itemCount: achievements.length,
                    itemBuilder: (ctx, i) =>
                        _buildBadgeCard(achievements[i], theme),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadgeCard(Achievement achievement, ThemeData theme) {
    final unlocked = achievement.isUnlocked;

    return GlassContainer(
      borderColor: unlocked
          ? AppColors.highlight.withOpacity(0.3)
          : AppColors.glassBorder.withOpacity(0.08),
      shadows: unlocked
          ? glowShadow(color: AppColors.highlight, radius: 8, opacity: 0.15)
          : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Badge Icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: unlocked ? AppColors.accentGradient : null,
              color: unlocked ? null : const Color(0x0DFFFFFF),
              boxShadow: unlocked
                  ? glowShadow(color: AppColors.primaryAccent, radius: 8)
                  : null,
            ),
            child: Icon(
              _iconFor(achievement.iconName),
              color: unlocked ? Colors.white : AppColors.textMuted,
              size: 28,
            ),
          ),
          const SizedBox(height: 10),

          Text(
            achievement.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 14,
              color: unlocked ? AppColors.textPrimary : AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            achievement.description,
            style: theme.textTheme.labelMedium?.copyWith(fontSize: 10),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),

          // Progress bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: achievement.progress,
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation<Color>(
                  unlocked ? AppColors.highlight : AppColors.primaryAccent,
                ),
                minHeight: 5,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            unlocked
                ? '✓ Unlocked — ${achievement.xpValue} XP'
                : '${(achievement.progress * 100).toStringAsFixed(0)}% complete',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: unlocked ? AppColors.success : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'lens':
        return Icons.lens_rounded;
      case 'dark_mode':
        return Icons.dark_mode_rounded;
      case 'brightness_1':
        return Icons.brightness_1_rounded;
      case 'wb_sunny':
        return Icons.wb_sunny_rounded;
      case 'auto_awesome':
        return Icons.auto_awesome_rounded;
      default:
        return Icons.star_rounded;
    }
  }
}
