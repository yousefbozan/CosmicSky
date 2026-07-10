import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/core/widgets/custom_button.dart';
import 'package:stardust/core/utils/astronomy_utils.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/features/sky_map/data/celestial_catalog.dart';

class PlannerTarget {
  final String name;
  final String type;
  final double visibilityScore;
  final String bestTime;
  final String difficulty;
  final String telescope;
  final String description;
  final double magnitude;

  const PlannerTarget({
    required this.name,
    required this.type,
    required this.visibilityScore,
    required this.bestTime,
    required this.difficulty,
    required this.telescope,
    required this.description,
    required this.magnitude,
  });
}

class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  String _selectedTelescope = 'Naked Eye';
  String _selectedLevel = 'Beginner';
  DateTime _selectedDate = DateTime.now();
  bool _hasCalculated = false;
  List<PlannerTarget> _recommendations = [];

  final List<String> _telescopeOptions = [
    'Naked Eye',
    'Binoculars 10x50',
    'Refractor 70mm',
    'Reflector 114mm',
    'Dobsonian 8"',
    'SCT 8"',
  ];

  final List<String> _levelOptions = ['Beginner', 'Intermediate', 'Advanced'];

  void _calculate() {
    final lat = double.parse(ref.read(userLatitudeProvider));
    final lng = double.parse(ref.read(userLongitudeProvider));
    final moonPhase = AstronomyUtils.calculateMoonPhase(_selectedDate);

    final baseScore = AstronomyUtils.calculateVisibilityScore(
      latitude: lat,
      longitude: lng,
      date: _selectedDate,
      moonPhase: moonPhase,
      telescopeType: _selectedTelescope,
      experienceLevel: _selectedLevel,
    );

    // Generate ranked target recommendations from catalog
    final targets = <PlannerTarget>[];

    for (final obj in CelestialCatalog.objects) {
      double objScore = baseScore;

      // Magnitude bonus: bright objects easier for all scopes
      if (obj.magnitude < 0) objScore += 10;
      if (obj.magnitude > 4) objScore -= 15;

      // Telescope-based deep-sky bonus
      if (obj.type == CelestialType.messier) {
        if (_selectedTelescope.contains('Dobsonian') ||
            _selectedTelescope.contains('SCT')) {
          objScore += 12;
        } else if (_selectedTelescope == 'Naked Eye' ||
            _selectedTelescope.contains('Binoculars')) {
          objScore -= 20;
        }
      }

      // Experience adjustments
      if (_selectedLevel == 'Beginner' && obj.type == CelestialType.messier) {
        objScore -= 10;
      }
      if (_selectedLevel == 'Advanced' && obj.type == CelestialType.star) {
        objScore -= 5;
      }

      objScore = objScore.clamp(10, 100);

      final String diff = objScore >= 80
          ? 'Easy'
          : objScore >= 60
          ? 'Moderate'
          : 'Challenging';

      final String typeLabel = obj.type == CelestialType.star
          ? 'Star'
          : obj.type == CelestialType.planet
          ? 'Planet'
          : 'Deep Sky Object';

      targets.add(
        PlannerTarget(
          name: obj.commonName,
          type: typeLabel,
          visibilityScore: objScore,
          bestTime: _selectedDate.hour >= 20 || _selectedDate.hour < 6
              ? 'Tonight'
              : 'After Sunset',
          difficulty: diff,
          telescope: _selectedTelescope,
          description: obj.description,
          magnitude: obj.magnitude,
        ),
      );
    }

    targets.sort((a, b) => b.visibilityScore.compareTo(a.visibilityScore));

    setState(() {
      _recommendations = targets.take(8).toList();
      _hasCalculated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locationName = ref.watch(userLocationNameProvider);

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
                Text(
                  'Observation Planner',
                  style: theme.textTheme.displayMedium,
                ),
                Text(
                  'Professional target planning for $locationName',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),

                // Input Card
                GlassContainer(
                  borderColor: AppColors.glassBorder.withOpacity(0.12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.tune_rounded,
                            color: AppColors.highlight,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Observation Parameters',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Date Picker
                      _buildSectionLabel(theme, 'Observation Date'),
                      GestureDetector(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 7),
                            ),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                            builder: (ctx, child) => Theme(
                              data: Theme.of(ctx).copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: AppColors.primaryAccent,
                                  surface: Color(0xFF1A1235),
                                ),
                              ),
                              child: child!,
                            ),
                          );
                          if (picked != null)
                            setState(() => _selectedDate = picked);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                color: AppColors.secondaryAccent,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Telescope Selector
                      _buildSectionLabel(theme, 'Equipment'),
                      DropdownButtonFormField<String>(
                        value: _selectedTelescope,
                        dropdownColor: const Color(0xFF1A1235),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.remove_red_eye_outlined,
                            color: AppColors.secondaryAccent,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _telescopeOptions
                            .map(
                              (opt) => DropdownMenuItem(
                                value: opt,
                                child: Text(opt),
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedTelescope = val!),
                      ),
                      const SizedBox(height: 16),

                      // Experience Level
                      _buildSectionLabel(theme, 'Experience Level'),
                      Row(
                        children: _levelOptions.map((level) {
                          final active = _selectedLevel == level;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedLevel = level),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: active
                                      ? AppColors.primaryAccent.withOpacity(
                                          0.35,
                                        )
                                      : const Color(0x0DFFFFFF),
                                  border: Border.all(
                                    color: active
                                        ? AppColors.primaryAccent
                                        : Colors.white12,
                                  ),
                                ),
                                child: Text(
                                  level,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: active
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: active
                                        ? AppColors.highlight
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),

                      CustomButton(
                        text: 'CALCULATE BEST TARGETS',
                        icon: Icons.auto_fix_high_rounded,
                        onPressed: _calculate,
                      ),
                    ],
                  ),
                ),

                // Results Section
                if (_hasCalculated) ...[
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      const Icon(
                        Icons.stars_rounded,
                        color: AppColors.highlight,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Recommended Targets',
                        style: theme.textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_recommendations.length} objects ranked for your conditions',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ..._recommendations.asMap().entries.map((e) {
                    return _buildTargetCard(e.key + 1, e.value, theme);
                  }),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(ThemeData theme, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildTargetCard(int rank, PlannerTarget target, ThemeData theme) {
    final Color diffColor = target.difficulty == 'Easy'
        ? AppColors.success
        : target.difficulty == 'Moderate'
        ? AppColors.highlight
        : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GlassContainer(
        padding: const EdgeInsets.all(14),
        borderColor: AppColors.glassBorder.withOpacity(0.08),
        child: Row(
          children: [
            // Rank badge
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: rank <= 3 ? AppColors.accentGradient : null,
                color: rank > 3 ? Colors.white10 : null,
              ),
              child: Center(
                child: Text(
                  '#$rank',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: rank <= 3 ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          target.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        target.type,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.secondaryAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    target.description,
                    style: theme.textTheme.labelMedium?.copyWith(height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Visibility score bar
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Visibility',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontSize: 10,
                                  ),
                                ),
                                Text(
                                  '${target.visibilityScore.toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.secondaryAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: target.visibilityScore / 100,
                                backgroundColor: Colors.white10,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.secondaryAccent,
                                ),
                                minHeight: 5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: diffColor.withOpacity(0.15),
                        ),
                        child: Text(
                          target.difficulty,
                          style: TextStyle(
                            color: diffColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
