import 'package:flutter/material.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/glass_container.dart';

class ArGuidanceHint extends StatelessWidget {
  final String text;
  final bool locked;

  const ArGuidanceHint({super.key, required this.text, required this.locked});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      borderRadius: 999,
      borderColor: locked
          ? AppColors.success.withOpacity(0.45)
          : AppColors.glassBorder.withOpacity(0.16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            locked ? Icons.lock_rounded : Icons.explore_rounded,
            color: locked ? AppColors.success : AppColors.highlight,
            size: 16,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: locked ? AppColors.success : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
