import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/glass_container.dart';

class OnboardingPageData {
  final IconData icon;
  final String titleEn, titleTr, subtitleEn, subtitleTr;
  const OnboardingPageData(
    this.icon,
    this.titleEn,
    this.titleTr,
    this.subtitleEn,
    this.subtitleTr,
  );
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;
  static const _pages = [
    OnboardingPageData(
      Icons.auto_awesome_rounded,
      'AI Sky Companion',
      'Yapay Zekâ Gökyüzü Rehberi',
      'Discover the night sky with an intelligent astronomy guide.',
      'Yapay zekâ destekli gökyüzü rehberinle geceyi keşfet.',
    ),
    OnboardingPageData(
      Icons.insights_rounded,
      'Live Sky Insights',
      'Canlı Gökyüzü Bilgileri',
      'See Moon phase, planets, visibility, ISS passes and observation windows based on your location.',
      'Konumuna göre Ay fazı, gezegenler, ISS geçişleri ve en iyi gözlem saatlerini gör.',
    ),
    OnboardingPageData(
      Icons.camera_alt_rounded,
      'AR Sky View',
      'AR Gökyüzü Görünümü',
      'Point your phone at the sky and find celestial objects with guided targeting.',
      'Telefonunu göğe tut, yıldızları ve gezegenleri rehberli hedefleme ile bul.',
    ),
    OnboardingPageData(
      Icons.auto_stories_rounded,
      'Cosmic Journal',
      'Kozmik Günlük',
      'Save your observations, build your sky archive and unlock astronomy badges.',
      'Gözlemlerini kaydet, kozmik arşivini oluştur ve rozetler kazan.',
    ),
  ];

  bool get _tr => ref.read(appLanguageCodeProvider) == 'tr';
  Future<void> _finish() async {
    await ref.read(hasSeenOnboardingProvider.notifier).update(true);
    if (mounted) context.go('/setup');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedStarBackground(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finish,
                  child: Text(_tr ? 'Atla' : 'Skip'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemBuilder: (context, index) =>
                      _OnboardingPage(data: _pages[index], turkish: _tr),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    width: i == _index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? AppColors.highlight : Colors.white24,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _index == _pages.length - 1
                        ? _finish
                        : () => _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          ),
                    child: Text(
                      _index == _pages.length - 1
                          ? (_tr ? 'Başla' : 'Get Started')
                          : (_tr ? 'İleri' : 'Next'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingPageData data;
  final bool turkish;
  const _OnboardingPage({required this.data, required this.turkish});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
        child: Center(
          child: GlassContainer(
            borderColor: AppColors.primaryAccent.withOpacity(.25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.accentGradient,
                  ),
                  child: Icon(data.icon, size: 56, color: AppColors.highlight),
                ),
                const SizedBox(height: 28),
                Text(
                  turkish ? data.titleTr : data.titleEn,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 14),
                Text(
                  turkish ? data.subtitleTr : data.subtitleEn,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
