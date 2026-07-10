import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stardust/core/providers/service_providers.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/features/ar_observation/domain/entities/ar_sky_object.dart';
import 'package:stardust/features/ar_observation/presentation/widgets/ar_guidance_hint.dart';
import 'package:stardust/features/ar_observation/presentation/widgets/ar_object_label.dart';
import 'package:stardust/features/ar_observation/presentation/widgets/ar_selected_object_sheet.dart';
import 'package:stardust/features/ar_observation/presentation/widgets/ar_target_reticle.dart';
import 'package:stardust/features/sky_map/data/celestial_catalog.dart';

class ArObservationScreen extends ConsumerStatefulWidget {
  const ArObservationScreen({super.key});

  @override
  ConsumerState<ArObservationScreen> createState() =>
      _ArObservationScreenState();
}

class _ArObservationScreenState extends ConsumerState<ArObservationScreen> {
  CameraController? _cameraController;
  bool _cameraInitialized = false;
  bool _showCalibration = false;
  double _azimuthOffset = 0.0;
  double _altitudeOffset = 0.0;
  double _simulatedAzimuth = 180.0;
  double _simulatedAltitude = 15.0;
  ArSkyObject? _selectedTarget;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _explainCamera());
  }

  Future<void> _explainCamera() async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kamera izni'),
        content: const Text(
          'AR Görünümü, yıldızları, gezegenleri ve uyduları gökyüzünde göstermek için kameranızı kullanır.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Şimdi Değil'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Devam'),
          ),
        ],
      ),
    );
    if (proceed == true && mounted) await _initCamera();
  }

  Future<void> _initCamera() async {
    final cameraService = ref.read(cameraServiceProvider);
    await cameraService.initialize();
    final rearCam = cameraService.getRearCamera();
    final controller = rearCam == null
        ? null
        : cameraService.createController(rearCam);
    if (controller == null) return;

    _cameraController = controller;
    try {
      await controller.initialize();
      if (mounted) setState(() => _cameraInitialized = true);
    } catch (_) {
      // The simulator backdrop below keeps AR useful without camera access.
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.paddingOf(context).top;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final orientationAsync = ref.watch(orientationStreamProvider);
    var activeAzimuth = _simulatedAzimuth;
    var activeAltitude = _simulatedAltitude;

    orientationAsync.whenData((orientation) {
      activeAzimuth = orientation.azimuth;
      activeAltitude = orientation.altitude;
    });

    final calibratedAzimuth = (activeAzimuth + _azimuthOffset) % 360.0;
    final calibratedAltitude = (activeAltitude + _altitudeOffset).clamp(
      -90.0,
      90.0,
    );
    final targets = _buildTargets();
    final lockedTarget = _nearestTarget(
      targets,
      calibratedAzimuth,
      calibratedAltitude,
    );
    final selectedTarget = _selectedTarget ?? lockedTarget;
    final guidance = _guidanceFor(
      lockedTarget,
      targets,
      calibratedAzimuth,
      calibratedAltitude,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          return Stack(
            fit: StackFit.expand,
            children: [
              _cameraInitialized && _cameraController != null
                  ? CameraPreview(_cameraController!)
                  : _buildSimulatedSpaceBackdrop(),
              ArTargetReticle(locked: lockedTarget != null),
              _buildARMarkers(
                size,
                calibratedAzimuth,
                calibratedAltitude,
                targets,
                lockedTarget,
              ),
              Positioned(
                top: safeTop + (size.width < 360 ? 126 : 76),
                left: 20,
                right: 20,
                child: Center(
                  child: ArGuidanceHint(
                    text: guidance,
                    locked: lockedTarget != null,
                  ),
                ),
              ),
              _buildHudMetadata(calibratedAzimuth, calibratedAltitude),
              if (_showCalibration)
                Positioned(
                  bottom: (selectedTarget == null ? 176 : 300) + safeBottom,
                  left: 20,
                  right: 20,
                  child: _buildCalibrationPanel(),
                ),
              if (selectedTarget != null)
                Positioned(
                  bottom: 124 + safeBottom,
                  left: 16,
                  right: 16,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: size.height * .42),
                    child: SingleChildScrollView(
                      child: ArSelectedObjectSheet(object: selectedTarget),
                    ),
                  ),
                ),
              Positioned(
                bottom: 104 + safeBottom,
                left: 20,
                right: 20,
                child: _buildControlDock(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSimulatedSpaceBackdrop() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.cosmicGradient),
      child: Center(
        child: Opacity(
          opacity: 0.1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                color: Colors.white,
                size: 80,
              ),
              const SizedBox(height: 12),
              Text(
                'Gözlemevi kamera görüntüsü simüle ediliyor',
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHudMetadata(
    double calibratedAzimuth,
    double calibratedAltitude,
  ) {
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 12,
      left: 16,
      right: 16,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final items = <Widget>[
            _HudPill(
              icon: Icons.compass_calibration_outlined,
              label: 'PUSULA YÖNÜ',
              value:
                  '${calibratedAzimuth.toStringAsFixed(0)}° ${_getCompassDirection(calibratedAzimuth)}',
              color: AppColors.highlight,
            ),
            _HudPill(
              icon: Icons.explore_outlined,
              label: 'YÜKSEKLİK AÇISI',
              value: '${calibratedAltitude.toStringAsFixed(0)}°',
              color: AppColors.secondaryAccent,
            ),
          ];
          if (constraints.maxWidth < 328)
            return Column(
              children: [items[0], const SizedBox(height: 6), items[1]],
            );
          return Row(
            children: [
              Expanded(child: items[0]),
              const SizedBox(width: 8),
              Expanded(child: items[1]),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCalibrationPanel() {
    final theme = Theme.of(context);
    return GlassContainer(
      borderColor: AppColors.primaryAccent.withOpacity(0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'AR Sensör Kalibrasyonu',
                  maxLines: 2,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white70),
                onPressed: () => setState(() => _showCalibration = false),
              ),
            ],
          ),
          Text(
            'Etiketler yıldızlarla hizalanmıyorsa hedef sapmalarını ayarlayın.',
            style: theme.textTheme.labelMedium,
          ),
          const SizedBox(height: 10),
          _CalibrationSlider(
            label: 'Yatay',
            value: _azimuthOffset,
            min: -30,
            max: 30,
            onChanged: (value) => setState(() => _azimuthOffset = value),
          ),
          _CalibrationSlider(
            label: 'Dikey',
            value: _altitudeOffset,
            min: -20,
            max: 20,
            onChanged: (value) => setState(() => _altitudeOffset = value),
          ),
        ],
      ),
    );
  }

  Widget _buildControlDock() {
    void clearAndUpdate(VoidCallback update) {
      setState(() {
        _selectedTarget = null;
        update();
      });
    }

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 2,
      runSpacing: 6,
      children: [
        IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white70,
          ),
          onPressed: () => context.pop(),
        ),
        if (!_cameraInitialized) ...[
          IconButton(
            icon: const Icon(
              Icons.keyboard_arrow_left_rounded,
              color: Colors.white54,
            ),
            onPressed: () => clearAndUpdate(
              () => _simulatedAzimuth = (_simulatedAzimuth - 5) % 360,
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.keyboard_arrow_up_rounded,
              color: Colors.white54,
            ),
            onPressed: () => clearAndUpdate(
              () =>
                  _simulatedAltitude = (_simulatedAltitude + 3).clamp(-90, 90),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white54,
            ),
            onPressed: () => clearAndUpdate(
              () =>
                  _simulatedAltitude = (_simulatedAltitude - 3).clamp(-90, 90),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.keyboard_arrow_right_rounded,
              color: Colors.white54,
            ),
            onPressed: () => clearAndUpdate(
              () => _simulatedAzimuth = (_simulatedAzimuth + 5) % 360,
            ),
          ),
        ],
        GestureDetector(
          onTap: () => setState(() => _showCalibration = !_showCalibration),
          child: GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            borderRadius: 20,
            borderColor: _showCalibration
                ? AppColors.highlight.withOpacity(0.5)
                : AppColors.glassBorder.withOpacity(0.1),
            child: Row(
              children: [
                Icon(
                  Icons.tune_rounded,
                  color: _showCalibration ? AppColors.highlight : Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'KALİBRE ET',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _showCalibration
                        ? AppColors.highlight
                        : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildARMarkers(
    Size size,
    double currentAzimuth,
    double currentAltitude,
    List<ArSkyObject> targets,
    ArSkyObject? lockedTarget,
  ) {
    const pixelPerDegree = 12.0;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final markers = <Widget>[];

    for (final target in targets) {
      var dAzimuth = target.azimuth - currentAzimuth;
      if (dAzimuth > 180.0) dAzimuth -= 360.0;
      if (dAzimuth < -180.0) dAzimuth += 360.0;
      final dAltitude = target.altitude - currentAltitude;
      if (dAzimuth.abs() >= 25.0 || dAltitude.abs() >= 35.0) continue;

      final rawX = cx + dAzimuth * pixelPerDegree - 50;
      final rawY = cy - dAltitude * pixelPerDegree - 50;
      final x = rawX.clamp(8.0, size.width - 108.0);
      final minY =
          MediaQuery.paddingOf(context).top + (size.width < 360 ? 184 : 132);
      final maxY = size.height - MediaQuery.paddingOf(context).bottom - 236;
      final y = rawY.clamp(minY, maxY < minY ? minY : maxY);
      final locked = lockedTarget?.name == target.name;
      markers.add(
        Positioned(
          left: x,
          top: y,
          child: SizedBox(
            width: 100,
            height: 100,
            child: ArObjectLabel(
              object: target,
              locked: locked,
              onTap: () => setState(() {
                _selectedTarget = target;
                _showCalibration = false;
              }),
            ),
          ),
        ),
      );
    }

    return Stack(children: markers);
  }

  List<ArSkyObject> _buildTargets() {
    final targets = CelestialCatalog.objects.map((obj) {
      final altitude = obj.dec * 0.8 + 10.0;
      final azimuth = (obj.ra * 15.0 + 80.0) % 360.0;
      final visible = altitude > 0;
      return ArSkyObject(
        name: obj.commonName,
        type: _typeLabel(obj.type),
        altitude: altitude,
        azimuth: azimuth,
        visibilityStatus: visible ? 'Şimdi görünür' : 'Ufkun altında',
        bestTime: visible ? 'Şimdi' : '23.40',
        beginnerExplanation: obj.description,
        color: obj.color,
        icon: obj.type == CelestialType.planet
            ? Icons.public_rounded
            : obj.type == CelestialType.star
            ? Icons.star_rounded
            : Icons.blur_on_rounded,
      );
    }).toList();

    targets.add(
      const ArSkyObject(
        name: 'ISS Geçişi',
        type: 'Uydu',
        altitude: 27,
        azimuth: 185,
        visibilityStatus: 'Kısa geçiş',
        bestTime: '21:18',
        beginnerExplanation:
            'Uluslararası Uzay İstasyonu, gökyüzünde hızla ilerleyen parlak ve sabit bir nokta gibi görünür.',
        color: AppColors.highlight,
        icon: Icons.satellite_alt_rounded,
      ),
    );
    return targets;
  }

  ArSkyObject? _nearestTarget(
    List<ArSkyObject> targets,
    double currentAzimuth,
    double currentAltitude,
  ) {
    final nearest = _nearestTargetLoose(
      targets,
      currentAzimuth,
      currentAltitude,
    );
    if (nearest == null) return null;
    final score = _targetScore(nearest, currentAzimuth, currentAltitude);
    return score < 30 ? nearest : null;
  }

  ArSkyObject? _nearestTargetLoose(
    List<ArSkyObject> targets,
    double currentAzimuth,
    double currentAltitude,
  ) {
    ArSkyObject? nearest;
    var nearestScore = 9999.0;
    for (final target in targets) {
      final score = _targetScore(target, currentAzimuth, currentAltitude);
      if (score < nearestScore) {
        nearestScore = score;
        nearest = target;
      }
    }
    return nearest;
  }

  double _targetScore(
    ArSkyObject target,
    double currentAzimuth,
    double currentAltitude,
  ) {
    var dAzimuth = target.azimuth - currentAzimuth;
    if (dAzimuth > 180.0) dAzimuth -= 360.0;
    if (dAzimuth < -180.0) dAzimuth += 360.0;
    final dAltitude = target.altitude - currentAltitude;
    return (dAzimuth * dAzimuth) + (dAltitude * dAltitude);
  }

  String _guidanceFor(
    ArSkyObject? lockedTarget,
    List<ArSkyObject> targets,
    double currentAzimuth,
    double currentAltitude,
  ) {
    if (lockedTarget != null) return 'Hedef kilitlendi';
    final target = _nearestTargetLoose(
      targets,
      currentAzimuth,
      currentAltitude,
    );
    if (target == null) return 'Ufku yavaşça tarayın';
    var dAzimuth = target.azimuth - currentAzimuth;
    if (dAzimuth > 180.0) dAzimuth -= 360.0;
    if (dAzimuth < -180.0) dAzimuth += 360.0;
    final dAltitude = target.altitude - currentAltitude;
    if (target.altitude < 0) return 'Cisim ufkun altında';
    if (dAzimuth.abs() > dAltitude.abs()) {
      return dAzimuth > 0
          ? 'Biraz sağa hareket edin'
          : 'Biraz sola hareket edin';
    }
    return dAltitude > 0 ? 'Telefonunuzu yükseltin' : 'Telefonunuzu alçaltın';
  }

  String _typeLabel(CelestialType type) {
    return switch (type) {
      CelestialType.planet => 'Gezegen',
      CelestialType.star => 'Yıldız',
      CelestialType.messier => 'Galaksi / Bulutsu',
    };
  }

  String _getCompassDirection(double azimuth) {
    if (azimuth >= 337.5 || azimuth < 22.5) return 'N';
    if (azimuth >= 22.5 && azimuth < 67.5) return 'NE';
    if (azimuth >= 67.5 && azimuth < 112.5) return 'E';
    if (azimuth >= 112.5 && azimuth < 157.5) return 'SE';
    if (azimuth >= 157.5 && azimuth < 202.5) return 'S';
    if (azimuth >= 202.5 && azimuth < 247.5) return 'SW';
    if (azimuth >= 247.5 && azimuth < 292.5) return 'W';
    return 'NW';
  }
}

class _HudPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _HudPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      borderColor: AppColors.glassBorder.withOpacity(0.1),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(fontSize: 8),
                ),
                Text(
                  value,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: color, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CalibrationSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _CalibrationSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          child: Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
        Expanded(
          child: Slider(
            min: min,
            max: max,
            value: value,
            activeColor: AppColors.secondaryAccent,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 46,
          child: Text(
            value.toStringAsFixed(1),
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}
