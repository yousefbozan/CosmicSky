import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/core/widgets/custom_button.dart';
import 'package:stardust/core/utils/astronomy_utils.dart';
import 'package:stardust/features/cosmic_feed/presentation/widgets/cosmic_feed_card.dart';
import 'package:stardust/features/dashboard/presentation/widgets/tonight_best_window_card.dart';

// Providers
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/providers/repository_providers.dart';
import 'package:stardust/core/providers/service_providers.dart';

// Widgets
import 'package:stardust/features/dashboard/presentation/widgets/moon_phase_painter.dart';
import 'package:stardust/features/sky_assistant/presentation/screens/sky_assistant_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userProfile = ref.watch(userProfileProvider).value;
    final beginnerMode = ref.watch(beginnerModeProvider);
    final locationName = ref.watch(userLocationNameProvider);
    final lat = double.tryParse(ref.watch(userLatitudeProvider)) ?? 37.7749;
    final lng = double.tryParse(ref.watch(userLongitudeProvider)) ?? -122.4194;
    final weatherData = ref.watch(weatherVisibilityProvider).value;
    final moonData = ref.watch(moonPhaseDataProvider).value;
    final planetData = ref.watch(visiblePlanetsProvider).value;

    final now = DateTime.now();
    final dateString = DateFormat('d MMMM EEEE', 'tr_TR').format(now);

    // Calculate dynamic values
    final moonPhase = AstronomyUtils.calculateMoonPhase(now);
    final calculatedVisibilityScore = AstronomyUtils.calculateVisibilityScore(
      latitude: lat,
      longitude: lng,
      date: now,
      moonPhase: moonPhase,
      telescopeType: 'Naked Eye',
      experienceLevel: beginnerMode ? 'Beginner' : 'Advanced',
    );
    final visibilityScore =
        (weatherData?.observationQualityScore ?? calculatedVisibilityScore)
            .toDouble();
    final observationWindow = ref
        .watch(observationWindowServiceProvider)
        .calculate(
          date: now,
          latitude: lat,
          longitude: lng,
          moonPhase: moonPhase,
          visibilityScore: visibilityScore,
          beginnerMode: beginnerMode,
        );

    final visiblePlanets = (planetData ?? const [])
        .map(
          (p) => <String, Object>{
            'name': p.name,
            'mag': p.magnitude.toStringAsFixed(1),
            'time': p.bestViewingTime == null
                ? 'Bu gece'
                : DateFormat.jm().format(p.bestViewingTime!),
            'visible': p.isVisible,
            'color': p.name == 'Mars'
                ? Colors.orangeAccent
                : p.name == 'Venüs'
                ? AppColors.highlight
                : AppColors.secondaryAccent,
          },
        )
        .toList();

    return Scaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: 92 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Tooltip(
          message: 'Gökyüzüne Sor',
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: .92, end: 1),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutBack,
            builder: (context, value, child) =>
                Transform.scale(scale: value, child: child),
            child: GestureDetector(
              onTap: () => _openAiChat(context),
              child: GlassContainer(
                width: 52,
                height: 52,
                padding: EdgeInsets.zero,
                borderRadius: 26,
                borderColor: AppColors.secondaryAccent.withOpacity(.45),
                shadows: glowShadow(
                  color: AppColors.secondaryAccent,
                  radius: 14,
                  opacity: .28,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.secondaryAccent,
                ),
              ),
            ),
          ),
        ),
      ),
      body: AnimatedStarBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              124 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dateString,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.textSecondary.withOpacity(0.8),
                            letterSpacing: 1.0,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.secondaryAccent,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              locationName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => context.push('/profile'),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryAccent,
                            width: 1.5,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.glassBackground,
                          backgroundImage: userProfile?.photoUrl != null
                              ? NetworkImage(userProfile!.photoUrl!)
                              : null,
                          child: userProfile?.photoUrl == null
                              ? const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                if (weatherData != null)
                  Text(
                    '${weatherData.shortReason} Güncellendi: ${DateFormat.Hm('tr_TR').format(weatherData.updatedAt)}${weatherData.isFallback ? ' · son bilinen/demo verisi kullanılıyor' : ''}',
                    style: theme.textTheme.labelMedium,
                  ),
                if (moonData != null)
                  Text(
                    '${moonData.phaseName} · %${moonData.illuminationPercent.toStringAsFixed(0)} aydınlık',
                    style: theme.textTheme.labelMedium,
                  ),
                const SizedBox(height: 8),

                // Gamification Progress Bar Card
                if (userProfile != null) ...[
                  GlassContainer(
                    borderColor: AppColors.glassBorder.withOpacity(0.1),
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryAccent.withOpacity(0.2),
                          ),
                          child: const Icon(
                            Icons.stars_rounded,
                            color: AppColors.highlight,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    userProfile.astronomerLevel,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: AppColors.highlight,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  Text(
                                    '${userProfile.xp} XP',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: (userProfile.xp % 500) / 500.0,
                                  backgroundColor: Colors.white10,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        AppColors.primaryAccent,
                                      ),
                                  minHeight: 6,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${userProfile.observationStreak} Günlük Yıldız Gözlemi Serisi!',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Daily Cosmic Story Card
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: glowShadow(
                      color: AppColors.primaryAccent,
                      radius: 10,
                      opacity: 0.2,
                    ),
                  ),
                  child: GlassContainer(
                    borderRadius: 20,
                    borderColor: AppColors.primaryAccent.withOpacity(0.3),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.auto_stories_rounded,
                              color: AppColors.highlight,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'GÜNÜN KOZMİK HİKÂYESİ',
                              style: theme.textTheme.labelLarge?.copyWith(
                                letterSpacing: 1.5,
                                color: AppColors.highlight,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Venüs’ün Kadim Yıldız Işığı',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Bu gece Venüs’ü görmek için batıya bakın. Gözlerinize ulaşan parlak gezegen ışığı, Güneş’ten başlayıp karbondioksit bulutlarından yansıyan yolculuğuna çıktı…',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary.withOpacity(0.9),
                            height: 1.4,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 16),
                        CustomButton(
                          text: 'EVRENİ DİNLE',
                          height: 44,
                          onPressed: () => context.push('/story'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                TonightBestWindowCard(window: observationWindow),
                const SizedBox(height: 16),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final moonCard = _SkyMetricCard(
                      title: 'AY EVRESİ',
                      indicator: MoonPhaseWidget(phase: moonPhase, size: 52),
                      value: AstronomyUtils.getMoonPhaseName(moonPhase),
                      explanation:
                          '%${(moonPhase * 100).toStringAsFixed(0)} aydınlık',
                    );
                    final visibilityCard = _SkyMetricCard(
                      title: 'GÖRÜŞ PUANI',
                      indicator: SizedBox.square(
                        dimension: 56,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: visibilityScore / 100,
                              strokeWidth: 5,
                              backgroundColor: Colors.white10,
                              color: AppColors.secondaryAccent,
                            ),
                            Text(
                              '%${visibilityScore.toStringAsFixed(0)}',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      value: visibilityScore >= 80
                          ? 'Mükemmel Gökyüzü'
                          : visibilityScore >= 60
                          ? 'İyi Gökyüzü'
                          : 'Düşük Görüş',
                      explanation: beginnerMode
                          ? 'Yıldız gözlemi için ideal'
                          : 'Düşük ışık kirliliği',
                      valueColor: visibilityScore >= 60
                          ? AppColors.success
                          : AppColors.error,
                    );
                    if (constraints.maxWidth < 370) {
                      return Column(
                        children: [
                          moonCard,
                          const SizedBox(height: 12),
                          visibilityCard,
                        ],
                      );
                    }
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: moonCard),
                          const SizedBox(width: 12),
                          Expanded(child: visibilityCard),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Quick Navigation Grid
                Text(
                  'GÖZLEM ARAÇLARI',
                  style: theme.textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.2,
                  children: [
                    _buildQuickActionCard(
                      context,
                      title: 'Gökyüzüne Sor',
                      subtitle: 'Yapay zekâ gözlem rehberi',
                      icon: Icons.auto_awesome_rounded,
                      route: '/ask-the-sky',
                      color: AppColors.secondaryAccent,
                    ),
                    _buildQuickActionCard(
                      context,
                      title: '5 Dakikalık Tur',
                      subtitle: 'Başlangıç gökyüzü rotası',
                      icon: Icons.route_rounded,
                      route: '/guided-tour',
                      color: AppColors.highlight,
                    ),
                    _buildQuickActionCard(
                      context,
                      title: 'Gökyüzü Haritası',
                      subtitle: 'Takımyıldızları bul',
                      icon: Icons.map_rounded,
                      route: '/sky-map',
                      color: AppColors.secondaryAccent,
                    ),
                    _buildQuickActionCard(
                      context,
                      title: 'AR Görünümü',
                      subtitle: 'Gökyüzü katmanını tara',
                      icon: Icons.camera_alt_rounded,
                      route: '/ar-observation',
                      color: AppColors.primaryAccent,
                    ),
                    _buildQuickActionCard(
                      context,
                      title: 'Olaylar',
                      subtitle: 'Kavuşumlar ve geçişler',
                      icon: Icons.calendar_month_rounded,
                      route: '/events',
                      color: AppColors.highlight,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Visible Planets Tonight
                Text(
                  'BU GECE GÖRÜLEBİLEN GEZEGENLER',
                  style: theme.textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: visiblePlanets.length,
                    itemBuilder: (context, idx) {
                      final p = visiblePlanets[idx];
                      return Container(
                        width: 120,
                        margin: const EdgeInsets.only(right: 12),
                        child: GlassContainer(
                          borderColor: AppColors.glassBorder.withOpacity(0.08),
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    p['name'] as String,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                  ),
                                  Icon(
                                    Icons.circle,
                                    color: p['color'] as Color,
                                    size: 10,
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Kadir: ${p['mag']}',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                  Text(
                                    p['time'] as String,
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(color: AppColors.highlight),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Cosmic Feed Preview
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'KOZMİK AKIŞ',
                      style: theme.textTheme.labelLarge?.copyWith(
                        letterSpacing: 1.5,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/news'),
                      child: const Text(
                        'Tümünü Gör',
                        style: TextStyle(
                          color: AppColors.secondaryAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                FutureBuilder(
                  future: ref.watch(cosmicFeedServiceProvider).latest(),
                  builder: (context, snapshot) {
                    final item = snapshot.data?.first;
                    if (item == null) {
                      return const SizedBox(
                        height: 120,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return GestureDetector(
                      onTap: () => context.push('/news'),
                      child: CosmicFeedCard(item: item),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String route,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => context.push(route),
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        borderColor: AppColors.glassBorder.withOpacity(0.08),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.15),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.labelMedium?.copyWith(fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openAiChat(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < 600) {
      context.push('/ai-chat');
      return;
    }
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: FractionallySizedBox(
          widthFactor: .88,
          heightFactor: .55,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: const SkyAssistantScreen(),
          ),
        ),
      ),
    );
  }
}

class _SkyMetricCard extends StatelessWidget {
  final String title, value, explanation;
  final Widget indicator;
  final Color? valueColor;
  const _SkyMetricCard({
    required this.title,
    required this.indicator,
    required this.value,
    required this.explanation,
    this.valueColor,
  });
  @override
  Widget build(BuildContext context) => GlassContainer(
    borderColor: AppColors.glassBorder.withOpacity(.1),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(letterSpacing: 1),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 60, maxHeight: 60),
          child: indicator,
        ),
        const SizedBox(height: 9),
        Text(
          value,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          explanation,
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ],
    ),
  );
}
