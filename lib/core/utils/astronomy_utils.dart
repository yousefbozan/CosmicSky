import 'dart:math';

class AstronomyUtils {
  // Synodic month period in days
  static const double synodicMonth = 29.530588853;
  // Reference New Moon: Jan 6, 2000 18:14 UTC
  static final DateTime newMoonRef = DateTime.utc(2000, 1, 6, 18, 14);

  /// Calculate moon phase fraction: 0.0 (New Moon) to 1.0 (New Moon again)
  /// 0.5 is exactly Full Moon.
  static double calculateMoonPhase(DateTime date) {
    final diffMs = date.toUtc().difference(newMoonRef).inMilliseconds;
    final synodicPeriodMs = synodicMonth * 24 * 60 * 60 * 1000;
    double phase = (diffMs / synodicPeriodMs) % 1.0;
    if (phase < 0) {
      phase += 1.0;
    }
    return phase;
  }

  /// Get the readable name for the current moon phase
  static String getMoonPhaseName(double phase) {
    if (phase < 0.03 || phase > 0.97) return 'Yeni Ay';
    if (phase >= 0.03 && phase < 0.22) return 'Büyüyen Hilal';
    if (phase >= 0.22 && phase < 0.28) return 'İlk Dördün';
    if (phase >= 0.28 && phase < 0.47) return 'Büyüyen Şişkin Ay';
    if (phase >= 0.47 && phase < 0.53) return 'Dolunay';
    if (phase >= 0.53 && phase < 0.72) return 'Küçülen Şişkin Ay';
    if (phase >= 0.72 && phase < 0.78) return 'Son Dördün';
    return 'Küçülen Hilal';
  }

  /// Retrieve the appropriate description or advice for the phase
  static String getMoonPhaseDescription(double phase) {
    if (phase < 0.03 || phase > 0.97) {
      return 'Düşük gökyüzü parlaklığı sayesinde bulutsu ve galaksi gibi soluk derin gökyüzü cisimlerini izlemek için mükemmel bir gece.';
    }
    if (phase >= 0.03 && phase < 0.47) {
      return 'Gölgeler keskin olduğu için sonlandırıcı çizgisi boyunca Ay kraterlerini gözlemlemek için harika koşullar.';
    }
    if (phase >= 0.47 && phase < 0.53) {
      return 'Ay tamamen aydınlık olduğundan yıldızları görmek zorlaşır; ancak büyük Ay denizlerini izlemek için mükemmeldir.';
    }
    return 'Ay daha geç doğduğu için gece geç saatlerde veya sabah erken yıldız gözlemi için iyi koşullar.';
  }

  /// Projects spherical coordinates (Right Ascension in hours, Declination in degrees)
  /// into 2D cartesian values (centered around a scale radius) using polar stereographic projection.
  /// Dec ranges from -90 to 90. RA ranges from 0 to 24.
  static Map<String, double> projectTo2D(
    double ra,
    double dec,
    double zoom,
    double panX,
    double panY,
    Size2D canvasSize,
  ) {
    // Center point of the canvas
    final cx = canvasSize.width / 2;
    final cy = canvasSize.height / 2;

    // Radius scale
    final maxRadius = min(cx, cy) * 0.9 * zoom;

    // Polar angle theta based on Right Ascension (0h to 24h = 0 to 2pi radians)
    // Add offset so 0h points North
    final theta = (ra / 24.0) * 2 * pi - pi / 2;

    // Distance r from center based on Declination.
    // Declination 90 is center (North Celestial Pole), 0 is equator, -90 is edge.
    // For stereographic projection: r = R * tan((90 - Dec) / 2)
    final decRad = (90.0 - dec) * pi / 180.0;
    final r = maxRadius * sin(decRad / 2);

    final x = cx + r * cos(theta) + panX;
    final y = cy + r * sin(theta) + panY;

    return {'x': x, 'y': y, 'r': r};
  }

  /// Calculate Visibility Score (0% to 100%) based on parameters
  static double calculateVisibilityScore({
    required double latitude,
    required double longitude,
    required DateTime date,
    required double moonPhase,
    required String telescopeType,
    required String experienceLevel,
  }) {
    double score = 85.0; // Base baseline visibility

    // Adjust based on Moon Phase light pollution
    // Full Moon (0.5) degrades visibility score of stars significantly
    final moonFactor = (0.5 - moonPhase)
        .abs(); // 0 is Full Moon, 0.5 is New Moon
    // Light penalty: up to -30% for Full Moon
    final moonPenalty = (0.5 - moonFactor) * 60;
    score -= moonPenalty;

    // Adjust for time of day: best visibility between 22:00 and 03:00
    final hour = date.hour;
    if (hour < 18 && hour > 6) {
      // Day time penalty
      score -= 50.0;
    } else if (hour >= 22 || hour <= 2) {
      score += 10.0; // Peak night bonus
    } else {
      score += 5.0; // Transition night bonus
    }

    // Telescope bonus (better optics increases visibility limits)
    if (telescopeType.toLowerCase().contains('reflector') ||
        telescopeType.toLowerCase().contains('dobsonian')) {
      score += 8.0;
    } else if (telescopeType.toLowerCase().contains('refractor')) {
      score += 5.0;
    } else if (telescopeType.toLowerCase().contains('binoculars')) {
      score += 2.0;
    }

    // Experience bonus (advanced stargazers can find faint targets under worse skies)
    if (experienceLevel.toLowerCase().contains('advanced') ||
        experienceLevel.toLowerCase().contains('expert')) {
      score += 5.0;
    }

    return score.clamp(10.0, 100.0);
  }
}

class Size2D {
  final double width;
  final double height;

  Size2D(this.width, this.height);
}
