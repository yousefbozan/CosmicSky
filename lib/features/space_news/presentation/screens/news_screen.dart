import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stardust/core/providers/service_providers.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/features/cosmic_feed/presentation/widgets/cosmic_feed_card.dart';

class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      body: AnimatedStarBackground(
        child: SafeArea(
          child: FutureBuilder(
            future: ref.watch(cosmicFeedServiceProvider).latest(),
            builder: (context, snapshot) {
              final items = snapshot.data ?? [];
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 6),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_rounded),
                            onPressed: () => context.pop(),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kozmik Akış',
                                  style: theme.textTheme.displayMedium,
                                ),
                                Text(
                                  'APOD, ISS uyarıları, Ay olayları ve gökyüzü haberleri',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                      sliver: SliverList.separated(
                        itemCount: items.length,
                        itemBuilder: (context, index) =>
                            CosmicFeedCard(item: items[index]),
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
