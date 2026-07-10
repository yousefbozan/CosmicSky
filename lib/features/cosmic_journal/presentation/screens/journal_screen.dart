import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/core/widgets/custom_button.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/providers/repository_providers.dart';
import 'package:stardust/features/cosmic_journal/domain/entities/journal_entry.dart';

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddEntryDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _AddEntrySheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entriesAsync = ref.watch(journalEntriesStreamProvider);

    return Scaffold(
      body: AnimatedStarBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kozmik Günlük',
                            style: theme.textTheme.displayMedium,
                          ),
                          Text(
                            'Kişisel astronomi arşiviniz',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _showAddEntryDialog(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.accentGradient,
                          boxShadow: glowShadow(
                            color: AppColors.primaryAccent,
                            radius: 8,
                          ),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Tab Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassContainer(
                  padding: const EdgeInsets.all(4),
                  borderColor: AppColors.glassBorder.withOpacity(0.1),
                  borderRadius: 14,
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: AppColors.accentGradient,
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textMuted,
                    dividerColor: Colors.transparent,
                    tabs: const [
                      Tab(text: 'Zaman Çizelgesi'),
                      Tab(text: 'İstatistikler'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Tab Views
              Expanded(
                child: entriesAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(
                    child: Text(
                      'Hata: $e',
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                  data: (entries) => TabBarView(
                    controller: _tabController,
                    children: [
                      _buildTimeline(entries, theme),
                      _buildStatistics(entries, theme),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeline(List<JournalEntry> entries, ThemeData theme) {
    if (entries.isEmpty) {
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          36,
          20,
          124 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: GlassContainer(
          borderColor: AppColors.primaryAccent.withOpacity(0.18),
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryAccent.withOpacity(0.14),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: AppColors.highlight,
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Gökyüzü arşivinizi başlatın',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.highlight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Alacakaranlıktan sonra Venüs’ü, bir Ay krateri çizimini veya kısa bir ISS geçişini kaydedin. CosmicSyk her kaydı anlamlı bir gözlem rotasına dönüştürür.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: const [
                  _BadgeChip(title: 'İlk Gözlem', unlocked: false),
                  _BadgeChip(title: 'Ay Gözlemcisi', unlocked: false),
                  _BadgeChip(title: 'Gezegen Avcısı', unlocked: false),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        124 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      itemCount: entries.length,
      itemBuilder: (ctx, i) =>
          _buildTimelineCard(entries[i], i, entries.length, theme),
    );
  }

  Widget _buildTimelineCard(
    JournalEntry entry,
    int index,
    int total,
    ThemeData theme,
  ) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline connector
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.accentGradient,
                    boxShadow: glowShadow(
                      color: AppColors.primaryAccent,
                      radius: 6,
                    ),
                  ),
                ),
                if (index < total - 1)
                  Expanded(
                    child: Container(width: 1.5, color: AppColors.glassBorder),
                  ),
              ],
            ),
          ),

          // Entry card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GlassContainer(
                borderColor: AppColors.glassBorder.withOpacity(0.08),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date
                    Text(
                      DateFormat('d MMMM y, HH.mm', 'tr_TR').format(entry.date),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.secondaryAccent,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(entry.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      entry.notes,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),

                    // Targets observed tags
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: entry.targetsObserved.map((t) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: AppColors.primaryAccent.withOpacity(0.15),
                            border: Border.all(
                              color: AppColors.primaryAccent.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            t,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.highlight,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),

                    Text(
                      'Yapay zekâ notu: Açık gökyüzü ${entry.targetsObserved.take(2).join(', ')} gözlemini özellikle verimli hâle getirdi.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary.withOpacity(0.86),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Metadata row
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaPill(
                          icon: Icons.remove_red_eye_outlined,
                          text: entry.telescopeUsed,
                        ),
                        _MetaPill(
                          icon: Icons.place_outlined,
                          text:
                              '${entry.latitude.toStringAsFixed(2)}, ${entry.longitude.toStringAsFixed(2)}',
                        ),
                        const _MetaPill(
                          icon: Icons.mood_rounded,
                          text: 'Ruh hâli: Sakin',
                        ),
                        _MetaPill(
                          icon: Icons.visibility_rounded,
                          text:
                              '%${entry.visibilityScore.toStringAsFixed(0)} gökyüzü',
                          color: entry.visibilityScore >= 80
                              ? AppColors.success
                              : AppColors.highlight,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(List<JournalEntry> entries, ThemeData theme) {
    final totalObs = entries.length;
    final uniqueTargets = entries
        .expand((e) => e.targetsObserved)
        .toSet()
        .length;
    final avgVisibility = entries.isEmpty
        ? 0.0
        : entries.map((e) => e.visibilityScore).reduce((a, b) => a + b) /
              entries.length;

    // Count targets
    final targetCounts = <String, int>{};
    for (final e in entries) {
      for (final t in e.targetsObserved) {
        targetCounts[t] = (targetCounts[t] ?? 0) + 1;
      }
    }
    final sortedTargets = targetCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 124),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final cards = [
                _buildStatCard(
                  'Toplam Oturum',
                  '$totalObs',
                  Icons.science_rounded,
                  AppColors.primaryAccent,
                  theme,
                ),
                _buildStatCard(
                  'Gözlenen Cisimler',
                  '$uniqueTargets',
                  Icons.stars_rounded,
                  AppColors.highlight,
                  theme,
                ),
                _buildStatCard(
                  'Ort. Gökyüzü Kalitesi',
                  '${avgVisibility.toStringAsFixed(0)}%',
                  Icons.visibility_rounded,
                  AppColors.secondaryAccent,
                  theme,
                ),
                _buildStatCard(
                  'Kullanılan Teleskoplar',
                  '${entries.map((e) => e.telescopeUsed).toSet().length}',
                  Icons.remove_red_eye_rounded,
                  AppColors.success,
                  theme,
                ),
              ];
              final columns = constraints.maxWidth < 350 ? 1 : 2;
              final width =
                  (constraints.maxWidth - (columns - 1) * 12) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final card in cards) SizedBox(width: width, child: card),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          GlassContainer(
            borderColor: AppColors.success.withOpacity(0.18),
            child: Row(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.highlight,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gökyüzü serisi',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${entries.length.clamp(0, 7)} gözlem gecesi, 7 günlük seriye ilerliyor.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Gözlem Rozetleri', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _BadgeChip(title: 'İlk Gözlem', unlocked: entries.isNotEmpty),
              _BadgeChip(
                title: 'Ay Gözlemcisi',
                unlocked: entries.any(
                  (e) => e.targetsObserved.contains('Moon'),
                ),
              ),
              _BadgeChip(
                title: 'Gezegen Avcısı',
                unlocked: entries.any(
                  (e) => e.targetsObserved.any(
                    (target) => ['Mars', 'Venus', 'Jupiter'].contains(target),
                  ),
                ),
              ),
              const _BadgeChip(title: 'ISS Avcısı', unlocked: false),
              _BadgeChip(
                title: '7 Günlük Gökyüzü Serisi',
                unlocked: entries.length >= 7,
              ),
              _BadgeChip(
                title: 'Derin Gökyüzü Başlangıcı',
                unlocked: entries.any(
                  (e) => e.targetsObserved.join(' ').contains('Nebula'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Most observed targets
          if (sortedTargets.isNotEmpty) ...[
            Text(
              'En Çok Gözlenen Hedefler',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...sortedTargets.take(5).map((entry) {
              final maxCount = sortedTargets.first.value.toDouble();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          '${entry.value}x',
                          style: const TextStyle(
                            color: AppColors.highlight,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: entry.value / maxCount,
                        backgroundColor: Colors.white10,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primaryAccent,
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    ThemeData theme,
  ) {
    return GlassContainer(
      borderColor: color.withOpacity(0.2),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 26),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.displayMedium?.copyWith(
                  color: color,
                  fontSize: 28,
                ),
              ),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Add Entry Bottom Sheet ──────────────────────────────────────────────────
class _AddEntrySheet extends ConsumerStatefulWidget {
  const _AddEntrySheet();

  @override
  ConsumerState<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends ConsumerState<_AddEntrySheet> {
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _targetsCtrl = TextEditingController();
  String _telescope = 'Çıplak Göz';
  String _mood = 'Sakin';
  bool _isSaving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    _targetsCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(BuildContext context) async {
    if (_titleCtrl.text.trim().isEmpty) return;
    setState(() => _isSaving = true);

    final targets = _targetsCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final lat = double.parse(ref.read(userLatitudeProvider));
    final lng = double.parse(ref.read(userLongitudeProvider));

    final entry = JournalEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'mock_uid_12345',
      title: _titleCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      targetsObserved: targets.isEmpty ? ['Genel Gökyüzü'] : targets,
      latitude: lat,
      longitude: lng,
      date: DateTime.now(),
      visibilityScore: 85.0,
      telescopeUsed: '$_telescope - Ruh hâli: $_mood',
    );

    await ref.read(journalRepositoryProvider).addEntry(entry);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: GlassConfig.decoration(
        borderRadius: 24,
        borderColor: AppColors.glassBorder,
      ),
      child: GlassConfig.blur(
        borderRadius: 24,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Gözlem Kaydet', style: theme.textTheme.titleLarge),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Gözlem Başlığı',
                    prefixIcon: Icon(
                      Icons.title_rounded,
                      color: AppColors.secondaryAccent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _targetsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Gözlenen Cisimler (virgülle ayırın)',
                    hintText: 'ör. Mars, Orion Bulutsusu, Sirius',
                    prefixIcon: Icon(
                      Icons.stars_rounded,
                      color: AppColors.secondaryAccent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Gözlem Notları',
                    prefixIcon: Icon(
                      Icons.edit_note_rounded,
                      color: AppColors.secondaryAccent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _telescope,
                  dropdownColor: const Color(0xFF1A1235),
                  decoration: const InputDecoration(
                    labelText: 'Kullanılan Ekipman',
                    prefixIcon: Icon(
                      Icons.remove_red_eye_outlined,
                      color: AppColors.secondaryAccent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  items:
                      [
                            'Çıplak Göz',
                            'Dürbün',
                            'Mercekli Teleskop',
                            'Aynalı Teleskop',
                            'Dobsonian 8"',
                            'SCT 8"',
                          ]
                          .map(
                            (t) => DropdownMenuItem(value: t, child: Text(t)),
                          )
                          .toList(),
                  onChanged: (val) => setState(() => _telescope = val!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _mood,
                  dropdownColor: const Color(0xFF1A1235),
                  decoration: const InputDecoration(
                    labelText: 'Ruh Hâli',
                    prefixIcon: Icon(
                      Icons.mood_rounded,
                      color: AppColors.secondaryAccent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  items: ['Sakin', 'Meraklı', 'Hayran', 'Odaklanmış', 'Huzurlu']
                      .map(
                        (mood) =>
                            DropdownMenuItem(value: mood, child: Text(mood)),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _mood = val!),
                ),
                const SizedBox(height: 20),
                CustomButton(
                  text: 'ARŞİVE KAYDET',
                  isLoading: _isSaving,
                  icon: Icons.save_rounded,
                  onPressed: () => _save(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const _MetaPill({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: effectiveColor.withOpacity(0.12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: effectiveColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: effectiveColor),
          ),
        ],
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String title;
  final bool unlocked;

  const _BadgeChip({required this.title, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: unlocked
            ? AppColors.highlight.withOpacity(0.16)
            : Colors.white.withOpacity(0.05),
        border: Border.all(
          color: unlocked
              ? AppColors.highlight.withOpacity(0.45)
              : AppColors.glassBorder.withOpacity(0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            unlocked ? Icons.workspace_premium_rounded : Icons.lock_outline,
            color: unlocked ? AppColors.highlight : AppColors.textMuted,
            size: 14,
          ),
          const SizedBox(width: 5),
          Text(
            title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: unlocked ? AppColors.highlight : AppColors.textMuted,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
