import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stardust/core/navigation/router.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/glass_container.dart';

class FirstSetupScreen extends ConsumerWidget {
  const FirstSetupScreen({super.key});
  Future<void> _save(BuildContext context, WidgetRef ref) async {
    await ref.read(hasCompletedSetupProvider.notifier).update(true);
    ref.read(authStateProvider.notifier).setAuthenticated(true);
    if (context.mounted) context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(appLanguageCodeProvider),
        beginner = ref.watch(beginnerModeProvider),
        device = ref.watch(useDeviceLocationProvider),
        notifications = ref.watch(smartNotificationsEnabledProvider),
        dataMode = ref.watch(dataModeProvider);
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AnimatedStarBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(16, 24, 16, 24 + bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  language == 'tr'
                      ? 'Gökyüzünü sana göre hazırlayalım'
                      : 'Make the sky yours',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  language == 'tr'
                      ? 'Bunları daha sonra Ayarlar’dan değiştirebilirsin.'
                      : 'You can change these choices later in Settings.',
                ),
                const SizedBox(height: 20),
                _ChoiceCard(
                  title: 'Language / Dil',
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('İngilizce')),
                      ButtonSegment(value: 'tr', label: Text('Türkçe')),
                    ],
                    selected: {language},
                    onSelectionChanged: (v) => ref
                        .read(appLanguageCodeProvider.notifier)
                        .update(v.first),
                  ),
                ),
                _ChoiceCard(
                  title: language == 'tr' ? 'Deneyim' : 'Experience',
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Başlangıç')),
                      ButtonSegment(value: false, label: Text('Profesyonel')),
                    ],
                    selected: {beginner},
                    onSelectionChanged: (v) =>
                        ref.read(beginnerModeProvider.notifier).update(v.first),
                  ),
                ),
                _ChoiceCard(
                  title: language == 'tr' ? 'Konum' : 'Location',
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(device ? 'Cihaz Konumunu Kullan' : 'Elle Gir'),
                    subtitle: const Text(
                      'CosmicSyk yerel gökyüzünü hesaplamak için konumu kullanır. İzin reddedilirse elle konum girişi kullanılabilir.',
                    ),
                    value: device,
                    onChanged: (v) =>
                        ref.read(useDeviceLocationProvider.notifier).update(v),
                  ),
                ),
                _ChoiceCard(
                  title: language == 'tr' ? 'Bildirimler' : 'Notifications',
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Akıllı gökyüzü bildirimleri'),
                    subtitle: const Text(
                      'ISS geçişleri, meteor yağmurları ve iyi gözlem aralıkları için uyarılar.',
                    ),
                    value: notifications,
                    onChanged: (v) => ref
                        .read(smartNotificationsEnabledProvider.notifier)
                        .update(v),
                  ),
                ),
                if (kDebugMode)
                  ExpansionTile(
                    title: Text(language == 'tr' ? 'Gelişmiş' : 'Advanced'),
                    subtitle: const Text('Optional data source setting'),
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: dataMode,
                        decoration: const InputDecoration(
                          labelText: 'Data Mode',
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
                        onChanged: (v) {
                          if (v != null)
                            ref.read(dataModeProvider.notifier).update(v);
                        },
                      ),
                    ],
                  ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => _save(context, ref),
                    icon: const Icon(Icons.rocket_launch_rounded),
                    label: Text(
                      language == 'tr'
                          ? 'Kaydet ve Devam Et'
                          : 'Save and Continue',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _ChoiceCard({required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: GlassContainer(
      borderColor: AppColors.glassBorder.withOpacity(.12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: AppColors.highlight),
          ),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: child),
        ],
      ),
    ),
  );
}
