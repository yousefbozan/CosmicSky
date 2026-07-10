import 'package:flutter/material.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/features/ar_observation/domain/entities/ar_sky_object.dart';

class ArObjectLabel extends StatelessWidget {
  final ArSkyObject object;
  final bool locked;
  final VoidCallback onTap;

  const ArObjectLabel({
    super.key,
    required this.object,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            object.icon,
            color: locked ? AppColors.success : object.color,
            size: locked ? 24 : 18,
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.52),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: locked
                    ? AppColors.success.withOpacity(0.7)
                    : object.color.withOpacity(0.45),
              ),
            ),
            child: Text(
              object.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: locked ? AppColors.success : Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
