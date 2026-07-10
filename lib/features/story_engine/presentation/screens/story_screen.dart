import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stardust/core/localization/stardust_localizations.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/features/story_engine/presentation/providers/story_provider.dart';

class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key});

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen> {
  bool _isPlaying = false;
  double _playProgress = 0.0;
  Timer? _playbackTimer;
  int _audioDurationSeconds = 124; // 2:04 mock narration

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  void _toggleAudio() {
    if (_isPlaying) {
      _playbackTimer?.cancel();
      setState(() {
        _isPlaying = false;
      });
    } else {
      setState(() {
        _isPlaying = true;
      });
      _playbackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _playProgress += 1.0 / _audioDurationSeconds;
          if (_playProgress >= 1.0) {
            _playProgress = 0.0;
            _isPlaying = false;
            _playbackTimer?.cancel();
          }
        });
      });
    }
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final storyState = ref.watch(storyNotifierProvider);
    final theme = Theme.of(context);

    final currentPosition = (_playProgress * _audioDurationSeconds).round();

    return Scaffold(
      body: AnimatedStarBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Custom Header Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.refresh,
                            color: AppColors.secondaryAccent,
                          ),
                          onPressed: () => ref
                              .read(storyNotifierProvider.notifier)
                              .loadDailyStory(forceRefresh: true),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.share_outlined,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.l10n.text('coordinatesCopied'),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Main loading/content switcher
              Expanded(
                child: storyState.isLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            Text(
                              context.l10n.text('aligningCosmicTelemetry'),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : storyState.errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.wifi_off_rounded,
                                color: AppColors.error,
                                size: 60,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                storyState.errorMessage!,
                                style: const TextStyle(color: Colors.white),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => ref
                                    .read(storyNotifierProvider.notifier)
                                    .loadDailyStory(forceRefresh: true),
                                child: Text(
                                  context.l10n.text('retryConnection'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          20.0,
                          10.0,
                          20.0,
                          40.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Featured Badges
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryAccent.withOpacity(
                                      0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.primaryAccent
                                          .withOpacity(0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.circle,
                                        color: AppColors.highlight,
                                        size: 8,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        storyState.story!.moonPhaseName
                                            .toUpperCase(),
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color: AppColors.highlight,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '•  ${storyState.story!.locationName}',
                                  style: theme.textTheme.labelMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Main Title
                            Text(
                              storyState.story!.title,
                              style: theme.textTheme.displayMedium?.copyWith(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Narrator Header Info
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: AppColors.secondaryAccent,
                                  child: Icon(
                                    Icons.auto_awesome,
                                    color: Colors.white,
                                    size: 12,
                                  ),
                                ),
                                Text(
                                  'CosmicSyk Hikâye Anlatıcısı',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  '•',
                                  style: TextStyle(color: Colors.white30),
                                ),
                                const Text(
                                  'Sagan Modeli V4',
                                  style: TextStyle(
                                    color: Colors.white30,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Simulated Audio Player Widget
                            GlassContainer(
                              borderColor: AppColors.glassBorder.withOpacity(
                                0.12,
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          _isPlaying
                                              ? Icons
                                                    .pause_circle_filled_rounded
                                              : Icons
                                                    .play_circle_filled_rounded,
                                          color: AppColors.highlight,
                                          size: 44,
                                        ),
                                        onPressed: _toggleAudio,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Kozmik Ortam Anlatımı',
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(fontSize: 14),
                                            ),
                                            Text(
                                              _isPlaying
                                                  ? 'Ses oluşturuluyor…'
                                                  : 'Hikâyeyi dinle',
                                              style:
                                                  theme.textTheme.labelMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  // Player progress slider
                                  Row(
                                    children: [
                                      Text(
                                        _formatTime(currentPosition),
                                        style: theme.textTheme.labelMedium,
                                      ),
                                      Expanded(
                                        child: SliderTheme(
                                          data: SliderTheme.of(context)
                                              .copyWith(
                                                activeTrackColor:
                                                    AppColors.secondaryAccent,
                                                inactiveTrackColor:
                                                    Colors.white12,
                                                thumbColor: AppColors.highlight,
                                                trackHeight: 3.0,
                                                thumbShape:
                                                    const RoundSliderThumbShape(
                                                      enabledThumbRadius: 6,
                                                    ),
                                              ),
                                          child: Slider(
                                            value: _playProgress,
                                            onChanged: (val) {
                                              setState(() {
                                                _playProgress = val;
                                              });
                                            },
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _formatTime(_audioDurationSeconds),
                                        style: theme.textTheme.labelMedium,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Story Paragraphs
                            ...storyState.story!.text.split('\n\n').map((
                              paragraph,
                            ) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 20.0),
                                child: Text(
                                  paragraph,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    height: 1.65,
                                    fontSize: 16,
                                    color: AppColors.textPrimary.withOpacity(
                                      0.9,
                                    ),
                                  ),
                                ),
                              );
                            }),

                            const SizedBox(height: 16),

                            // Featured Tag Badges list
                            Text(
                              'ÖNE ÇIKAN CİSİMLER',
                              style: theme.textTheme.labelMedium?.copyWith(
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: storyState.story!.targetsFeatured.map((
                                tag,
                              ) {
                                return Chip(
                                  label: Text(
                                    tag,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: AppColors.glassBackground,
                                  side: const BorderSide(
                                    color: Color(0x0DFFFFFF),
                                  ),
                                );
                              }).toList(),
                            ),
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
}
