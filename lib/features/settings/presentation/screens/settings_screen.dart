import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stardust/core/localization/stardust_localizations.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/custom_button.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/core/providers/service_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _geminiController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  late final TextEditingController _nasaController;
  late final TextEditingController _weatherController;
  bool _developerOptionsExpanded = false;

  @override
  void initState() {
    super.initState();
    _geminiController = TextEditingController(
      text: ref.read(geminiApiKeyProvider),
    );
    _latitudeController = TextEditingController(
      text: ref.read(userLatitudeProvider),
    );
    _longitudeController = TextEditingController(
      text: ref.read(userLongitudeProvider),
    );
    _nasaController = TextEditingController(text: ref.read(nasaApiKeyProvider));
    _weatherController = TextEditingController(
      text: ref.read(weatherApiKeyProvider),
    );
  }

  @override
  void dispose() {
    _geminiController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _nasaController.dispose();
    _weatherController.dispose();
    super.dispose();
  }

  Future<void> _saveAdvancedSettings() async {
    await ref
        .read(geminiApiKeyProvider.notifier)
        .update(_geminiController.text.trim());
    await ref
        .read(userLatitudeProvider.notifier)
        .update(_latitudeController.text.trim());
    await ref
        .read(userLongitudeProvider.notifier)
        .update(_longitudeController.text.trim());
    await ref
        .read(nasaApiKeyProvider.notifier)
        .update(_nasaController.text.trim());
    await ref
        .read(weatherApiKeyProvider.notifier)
        .update(_weatherController.text.trim());

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.text('saved'))));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final beginnerMode = ref.watch(beginnerModeProvider);
    final firebaseEnabled = ref.watch(firebaseEnabledProvider);
    final languageCode = ref.watch(appLanguageCodeProvider);
    final dataMode = ref.watch(dataModeProvider);
    final useDeviceLocation = ref.watch(useDeviceLocationProvider);
    final smartNotifications = ref.watch(smartNotificationsEnabledProvider);

    return Scaffold(
      body: AnimatedStarBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              124 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.accentGradient,
                        boxShadow: glowShadow(
                          color: AppColors.primaryAccent,
                          radius: 12,
                          opacity: 0.3,
                        ),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: AppColors.highlight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.text('settingsTitle'),
                            style: theme.textTheme.displayMedium,
                          ),
                          Text(
                            l10n.text('settingsSubtitle'),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                _SettingsSection(
                  title: l10n.text('language'),
                  icon: Icons.language_rounded,
                  child: DropdownButtonFormField<String>(
                    value: languageCode,
                    dropdownColor: AppColors.background,
                    decoration: _inputDecoration(
                      context,
                      l10n.text('languageDescription'),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'en',
                        child: Text(l10n.text('english')),
                      ),
                      DropdownMenuItem(
                        value: 'tr',
                        child: Text(l10n.text('turkish')),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      ref.read(appLanguageCodeProvider.notifier).update(value);
                    },
                  ),
                ),
                const SizedBox(height: 16),

                _SettingsSection(
                  title: l10n.text('experienceMode'),
                  icon: Icons.school_rounded,
                  child: Column(
                    children: [
                      _SettingSwitch(
                        title: beginnerMode
                            ? l10n.text('beginnerMode')
                            : l10n.text('advancedMode'),
                        subtitle: beginnerMode
                            ? l10n.text('beginnerDescription')
                            : l10n.text('advancedDescription'),
                        icon: beginnerMode
                            ? Icons.auto_awesome_rounded
                            : Icons.science_rounded,
                        value: beginnerMode,
                        onChanged: (value) {
                          ref.read(beginnerModeProvider.notifier).update(value);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                _SettingsSection(
                  title: 'Yapay Zekâ Hikâye Ayarları',
                  icon: Icons.auto_stories_rounded,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.secondaryAccent,
                    ),
                    title: const Text('Kişiselleştirilmiş kozmik hikâyeler'),
                    subtitle: const Text(
                      'Hikâyeler dilinize, deneyim modunuza ve bu gecenin gökyüzüne göre hazırlanır.',
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _SettingsSection(
                  title: l10n.text('location'),
                  icon: Icons.my_location_rounded,
                  child: Column(
                    children: [
                      _SettingSwitch(
                        title: 'Cihaz Konumunu Kullan',
                        subtitle:
                            'CosmicSyk, şehrinizden görünen gökyüzünü hesaplamak için konumunuzu kullanır.',
                        icon: Icons.gps_fixed_rounded,
                        value: useDeviceLocation,
                        onChanged: (value) => ref
                            .read(useDeviceLocationProvider.notifier)
                            .update(value),
                      ),
                      if (useDeviceLocation) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.my_location_rounded),
                            label: const Text('Cihaz Konumunu Kullan'),
                            onPressed: () async {
                              final proceed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Konum Erişimi'),
                                  content: const Text(
                                    'CosmicSyk, şehrinizden görünen gökyüzünü hesaplamak için konumunuzu kullanır.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Şimdi Değil'),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Devam'),
                                    ),
                                  ],
                                ),
                              );
                              if (proceed != true) return;
                              try {
                                final location = await ref
                                    .read(locationServiceProvider)
                                    .current();
                                _latitudeController.text =
                                    '${location.latitude}';
                                _longitudeController.text =
                                    '${location.longitude}';
                                ref
                                    .read(userLocationNameProvider.notifier)
                                    .update(location.displayName);
                                await _saveAdvancedSettings();
                              } catch (_) {
                                if (context.mounted)
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Konum kullanılamıyor. Elle girilen koordinatlarınız kullanılmaya devam ediyor.',
                                      ),
                                    ),
                                  );
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _latitudeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: _inputDecoration(
                          context,
                          l10n.text('latitude'),
                        ).copyWith(labelText: l10n.text('latitude')),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Konum, CosmicSyk’in yerel gökyüzünü, hava durumunu, doğuş saatlerini ve gözlem aralıklarını hesaplamasını sağlar.',
                        style: theme.textTheme.labelMedium,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _longitudeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: _inputDecoration(
                          context,
                          l10n.text('longitude'),
                        ).copyWith(labelText: l10n.text('longitude')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                _SettingsSection(
                  title: l10n.text('notifications'),
                  icon: Icons.notifications_active_rounded,
                  child: _SettingSwitch(
                    title: l10n.text('smartNotifications'),
                    subtitle: l10n.text('smartNotificationsDescription'),
                    icon: Icons.satellite_alt_rounded,
                    value: smartNotifications,
                    onChanged: (value) => ref
                        .read(smartNotificationsEnabledProvider.notifier)
                        .update(value),
                  ),
                ),
                const SizedBox(height: 16),

                _SettingsSection(
                  title: l10n.text('themeSelection'),
                  icon: Icons.palette_rounded,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.dark_mode_rounded,
                      color: AppColors.highlight,
                    ),
                    title: Text(l10n.text('deepSpacePremium')),
                    subtitle: Text(l10n.text('comingSoon')),
                  ),
                ),
                const SizedBox(height: 20),

                _SettingsSection(
                  title: 'Gizlilik',
                  icon: Icons.privacy_tip_outlined,
                  child: const ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Veri ve izinler'),
                    subtitle: Text(
                      'Konum ve kamera izinlerini cihaz ayarlarından yönetebilirsiniz.',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _SettingsSection(
                  title: 'Hakkında',
                  icon: Icons.info_outline_rounded,
                  child: const ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('CosmicSyk'),
                    subtitle: Text(
                      'Yapay zekâ destekli gökyüzü gözlem yardımcısı · Sürüm 1.0.0',
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                if (kDebugMode)
                  GlassContainer(
                    borderColor: AppColors.glassBorder.withOpacity(0.1),
                    child: Theme(
                      data: theme.copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: EdgeInsets.zero,
                        initiallyExpanded: _developerOptionsExpanded,
                        onExpansionChanged: (value) {
                          setState(() => _developerOptionsExpanded = value);
                        },
                        leading: const Icon(
                          Icons.developer_mode_rounded,
                          color: AppColors.secondaryAccent,
                        ),
                        title: Text(
                          'DEVELOPER OPTIONS',
                          style: theme.textTheme.labelLarge?.copyWith(
                            letterSpacing: 1.2,
                            color: AppColors.highlight,
                          ),
                        ),
                        subtitle: Text(
                          'Advanced app data and backend controls',
                          style: theme.textTheme.labelMedium,
                        ),
                        children: [
                          DropdownButtonFormField<String>(
                            value: dataMode,
                            dropdownColor: AppColors.background,
                            decoration: _inputDecoration(
                              context,
                              'Live mode always falls back to cached or demo data.',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'mock',
                                child: Text('Mock Mode'),
                              ),
                              DropdownMenuItem(
                                value: 'live',
                                child: Text('Live Data Mode'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null)
                                ref
                                    .read(dataModeProvider.notifier)
                                    .update(value);
                            },
                          ),
                          if (dataMode == AppDataMode.live.name &&
                              _nasaController.text.trim().isEmpty)
                            const ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.info_outline,
                                color: AppColors.highlight,
                              ),
                              title: Text('Live mode is safe to use'),
                              subtitle: Text(
                                'NASA content will use demo data until an API key is added. Weather needs no key.',
                              ),
                            ),
                          const Divider(color: Colors.white12),
                          TextField(
                            controller: _nasaController,
                            obscureText: true,
                            decoration: _inputDecoration(
                              context,
                              'Optional. Get a key from api.nasa.gov.',
                            ).copyWith(labelText: 'NASA API Key'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _weatherController,
                            obscureText: true,
                            decoration: _inputDecoration(
                              context,
                              'Optional; current Open-Meteo weather does not require one.',
                            ).copyWith(labelText: 'Weather API Key'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _geminiController,
                            obscureText: true,
                            decoration: _inputDecoration(
                              context,
                              'Optional. CosmicSyk works in demo mode without API keys.',
                            ).copyWith(labelText: 'Gemini API Key'),
                          ),
                          _SettingSwitch(
                            title: firebaseEnabled
                                ? l10n.text('firebaseMode')
                                : l10n.text('mockMode'),
                            subtitle: firebaseEnabled
                                ? 'Use connected backend services where available.'
                                : 'Use local mock data so CosmicSyk runs instantly.',
                            icon: firebaseEnabled
                                ? Icons.cloud_done_rounded
                                : Icons.storage_rounded,
                            value: firebaseEnabled,
                            onChanged: (value) {
                              ref
                                  .read(firebaseEnabledProvider.notifier)
                                  .update(value);
                            },
                          ),
                          const Divider(color: Colors.white12),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.restart_alt_rounded,
                              color: AppColors.highlight,
                            ),
                            title: const Text('Reset local data'),
                            subtitle: const Text(
                              'Clears cached mock entries and local settings later.',
                            ),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Reset hook ready for local storage services.',
                                  ),
                                ),
                              );
                            },
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.secondaryAccent,
                            ),
                            title: const Text('Debug info'),
                            subtitle: Text(
                              'Mode: ${firebaseEnabled ? 'Backend' : 'Mock'} | AI: Gemini ${_geminiController.text.trim().isEmpty ? 'not configured' : 'configured'}',
                            ),
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.slideshow_rounded,
                              color: AppColors.highlight,
                            ),
                            title: const Text('Reset onboarding'),
                            subtitle: const Text(
                              'Show the introduction again.',
                            ),
                            onTap: () => ref
                                .read(hasSeenOnboardingProvider.notifier)
                                .update(false),
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.tune_rounded,
                              color: AppColors.highlight,
                            ),
                            title: const Text('Reset first-time setup'),
                            subtitle: const Text(
                              'Run the experience setup again.',
                            ),
                            onTap: () => ref
                                .read(hasCompletedSetupProvider.notifier)
                                .update(false),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 20),

                CustomButton(
                  text: l10n.text('save').toUpperCase(),
                  icon: Icons.save_rounded,
                  onPressed: _saveAdvancedSettings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(BuildContext context, String helperText) {
    return InputDecoration(
      helperText: helperText,
      helperStyle: Theme.of(context).textTheme.labelMedium,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.glassBorder.withOpacity(0.3)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: AppColors.secondaryAccent),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassContainer(
      borderColor: AppColors.glassBorder.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.secondaryAccent, size: 18),
              const SizedBox(width: 8),
              Text(
                title.toUpperCase(),
                style: theme.textTheme.labelLarge?.copyWith(
                  letterSpacing: 1.2,
                  color: AppColors.highlight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SettingSwitch extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingSwitch({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      activeColor: AppColors.highlight,
      activeTrackColor: AppColors.primaryAccent.withOpacity(0.6),
      secondary: Icon(icon, color: AppColors.secondaryAccent),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}
