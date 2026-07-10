import 'package:flutter/material.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/features/cosmic_feed/domain/entities/cosmic_feed_item.dart';

class CosmicFeedCard extends StatefulWidget {
  final CosmicFeedItem item;

  const CosmicFeedCard({super.key, required this.item});

  @override
  State<CosmicFeedCard> createState() => _CosmicFeedCardState();
}

class _CosmicFeedCardState extends State<CosmicFeedCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassContainer(
      borderColor: AppColors.glassBorder.withOpacity(0.1),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              widget.item.imageUrl,
              height: 150,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 150,
                color: AppColors.primaryAccent.withOpacity(0.2),
                child: const Icon(Icons.public_rounded, size: 44),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: AppColors.secondaryAccent.withOpacity(0.16),
                  ),
                  child: Text(
                    widget.item.category,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.secondaryAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(widget.item.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  widget.item.summary,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  icon: Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.highlight,
                  ),
                  label: const Text('Neden önemli?'),
                ),
                if (_expanded)
                  Text(
                    widget.item.whyItMatters,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary.withOpacity(0.9),
                      height: 1.45,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
