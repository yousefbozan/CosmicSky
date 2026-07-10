import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/core/widgets/custom_button.dart';
import 'package:stardust/core/providers/config_providers.dart';
import 'package:stardust/core/utils/astronomy_utils.dart';
import 'package:stardust/features/sky_map/data/celestial_catalog.dart';
import 'package:stardust/features/sky_map/presentation/widgets/sky_map_painter.dart';

class SkyMapScreen extends ConsumerStatefulWidget {
  const SkyMapScreen({super.key});

  @override
  ConsumerState<SkyMapScreen> createState() => _SkyMapScreenState();
}

class _SkyMapScreenState extends ConsumerState<SkyMapScreen> {
  // Navigation mapping parameters
  double _zoom = 1.0;
  double _baseZoom = 1.0;
  Offset _panOffset = Offset.zero;
  Offset _basePanOffset = Offset.zero;

  CelestialObject? _selectedObject;
  bool _showConstellations = true;
  bool _showGrid = true;

  void _handleTap(TapUpDetails details, Size widgetSize) {
    final tapPos = details.localPosition;
    final canvasSize = Size2D(widgetSize.width, widgetSize.height);

    CelestialObject? closest;
    double minDistance = 30.0; // Touch threshold radius in pixels

    for (var obj in CelestialCatalog.objects) {
      final projection = AstronomyUtils.projectTo2D(
        obj.ra,
        obj.dec,
        _zoom,
        _panOffset.dx,
        _panOffset.dy,
        canvasSize,
      );

      final dx = projection['x']! - tapPos.dx;
      final dy = projection['y']! - tapPos.dy;
      final distance = sqrt(dx * dx + dy * dy);

      if (distance < minDistance) {
        minDistance = distance;
        closest = obj;
      }
    }

    setState(() {
      _selectedObject = closest;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBeginnerMode = ref.watch(beginnerModeProvider);
    final size = MediaQuery.of(context).size;
    final safeTop = MediaQuery.paddingOf(context).top;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // 1. Interactive Canvas Layer
          GestureDetector(
            onTapUp: (details) =>
                _handleTap(details, Size(size.width, size.height)),
            onScaleStart: (details) {
              _baseZoom = _zoom;
              _basePanOffset = _panOffset;
            },
            onScaleUpdate: (details) {
              setState(() {
                if (details.scale != 1.0) {
                  _zoom = (_baseZoom * details.scale).clamp(0.5, 4.0);
                }
                _panOffset = _basePanOffset + details.focalPointDelta;
              });
            },
            child: Container(
              color: Colors.transparent,
              width: double.infinity,
              height: double.infinity,
              child: CustomPaint(
                painter: SkyMapPainter(
                  objects: CelestialCatalog.objects,
                  zoom: _zoom,
                  panOffset: _panOffset,
                  selectedObject: _selectedObject,
                  showConstellations: _showConstellations,
                  showGrid: _showGrid,
                ),
              ),
            ),
          ),

          // 2. Map Toggle Buttons Layer (Top Right)
          Positioned(
            top: safeTop + 12,
            right: 16,
            child: Column(
              children: [
                _buildMapToggle(
                  icon: Icons.grid_goldenratio_rounded,
                  active: _showGrid,
                  onTap: () => setState(() => _showGrid = !_showGrid),
                ),
                const SizedBox(height: 12),
                _buildMapToggle(
                  icon: Icons.insights_rounded,
                  active: _showConstellations,
                  onTap: () => setState(
                    () => _showConstellations = !_showConstellations,
                  ),
                ),
                const SizedBox(height: 12),
                _buildMapToggle(
                  icon: Icons.filter_center_focus_rounded,
                  active: false,
                  onTap: () {
                    setState(() {
                      _zoom = 1.0;
                      _panOffset = Offset.zero;
                      _selectedObject = null;
                    });
                  },
                ),
              ],
            ),
          ),

          // 3. User Mode Indicators Banner (Top Left)
          Positioned(
            top: safeTop + 12,
            left: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassContainer(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  borderColor: AppColors.glassBorder.withOpacity(0.08),
                  borderRadius: 20,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.psychology_outlined,
                        color: AppColors.highlight,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isBeginnerMode ? 'BAŞLANGIÇ MODU' : 'GELİŞMİŞ MOD',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.highlight,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => context.push('/guided-tour'),
                  child: GlassContainer(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    borderColor: AppColors.secondaryAccent.withOpacity(0.18),
                    borderRadius: 18,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.route_rounded,
                          color: AppColors.secondaryAccent,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '5 Dakikalık Tur',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.secondaryAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 4. Stargazing Info Details Overlay (Bottom)
          if (_selectedObject != null)
            Positioned(
              bottom: 112 + safeBottom,
              left: 16,
              right: 16,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: GlassContainer(
                  borderColor: AppColors.primaryAccent.withOpacity(0.25),
                  borderWidth: 1.0,
                  shadows: glowShadow(
                    color: AppColors.primaryAccent,
                    radius: 10,
                    opacity: 0.15,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedObject!.commonName,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontSize: 18,
                                  ),
                                ),
                                Text(
                                  _selectedObject!.name,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Colors.white60,
                            ),
                            onPressed: () =>
                                setState(() => _selectedObject = null),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Parameter metadata
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildMetadataItem(
                            context,
                            label: 'Kadir',
                            value: _selectedObject!.magnitude.toString(),
                            icon: Icons.star_border_rounded,
                          ),
                          _buildMetadataItem(
                            context,
                            label: 'Uzaklık',
                            value: _selectedObject!.distance,
                            icon: Icons.settings_ethernet_rounded,
                          ),
                          _buildMetadataItem(
                            context,
                            label: 'Tür',
                            value: _selectedObject!.type.name.toUpperCase(),
                            icon: Icons.category_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: Colors.white12),
                      const SizedBox(height: 8),

                      // Beginner vs Advanced description toggles
                      Text(
                        isBeginnerMode
                            ? _selectedObject!.description
                            : _selectedObject!.scientificDetails,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary.withOpacity(0.9),
                          height: 1.45,
                        ),
                      ),

                      const SizedBox(height: 16),
                      CustomButton(
                        text: 'BU GÖZLEMİ KAYDET',
                        height: 40,
                        icon: Icons.edit_note_rounded,
                        onPressed: () {
                          // Prefill navigation coordinates to Journal creation
                          context.go(
                            '/journal',
                            extra: _selectedObject!.commonName,
                          );
                        },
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

  Widget _buildMapToggle({
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: EdgeInsets.zero,
        width: 40,
        height: 40,
        borderRadius: 12,
        color: active
            ? AppColors.primaryAccent.withOpacity(0.4)
            : AppColors.glassBackground,
        borderColor: active
            ? AppColors.primaryAccent.withOpacity(0.5)
            : AppColors.glassBorder.withOpacity(0.08),
        child: Icon(
          icon,
          color: active ? AppColors.highlight : Colors.white,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildMetadataItem(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: AppColors.secondaryAccent, size: 16),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(fontSize: 9),
            ),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
