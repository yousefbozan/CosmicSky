import 'package:flutter_test/flutter_test.dart';
import 'package:stardust/core/utils/astronomy_utils.dart';

void main() {
  group('Moon phase calculations', () {
    test('reference new moon is near phase zero', () {
      final phase = AstronomyUtils.calculateMoonPhase(
        DateTime.utc(2000, 1, 6, 18, 14),
      );

      expect(phase, closeTo(0, 0.001));
      expect(AstronomyUtils.getMoonPhaseName(phase), 'New Moon');
    });

    test('half a synodic month after reference is a full moon', () {
      final fullMoon = AstronomyUtils.newMoonRef.add(
        Duration(
          milliseconds: (AstronomyUtils.synodicMonth * 12 * 60 * 60 * 1000)
              .round(),
        ),
      );

      final phase = AstronomyUtils.calculateMoonPhase(fullMoon);

      expect(phase, closeTo(0.5, 0.01));
      expect(AstronomyUtils.getMoonPhaseName(phase), 'Full Moon');
    });
  });

  group('Observation planner scoring', () {
    test('advanced reflector planning at peak night scores higher', () {
      final beginnerScore = AstronomyUtils.calculateVisibilityScore(
        latitude: 37.7749,
        longitude: -122.4194,
        date: DateTime(2026, 6, 9, 14),
        moonPhase: 0.5,
        telescopeType: 'Naked Eye',
        experienceLevel: 'Beginner',
      );

      final advancedScore = AstronomyUtils.calculateVisibilityScore(
        latitude: 37.7749,
        longitude: -122.4194,
        date: DateTime(2026, 6, 9, 23),
        moonPhase: 0.0,
        telescopeType: 'Dobsonian Reflector',
        experienceLevel: 'Advanced',
      );

      expect(advancedScore, greaterThan(beginnerScore));
      expect(advancedScore, inInclusiveRange(0, 100));
    });
  });

  group('Sky map coordinate conversion', () {
    test('north celestial pole projects to canvas center', () {
      final projection = AstronomyUtils.projectTo2D(
        0,
        90,
        1,
        0,
        0,
        Size2D(400, 300),
      );

      expect(projection['x'], closeTo(200, 0.001));
      expect(projection['y'], closeTo(150, 0.001));
      expect(projection['r'], closeTo(0, 0.001));
    });

    test('pan offset moves projected coordinates', () {
      final base = AstronomyUtils.projectTo2D(6, 0, 1, 0, 0, Size2D(400, 300));
      final panned = AstronomyUtils.projectTo2D(
        6,
        0,
        1,
        24,
        -12,
        Size2D(400, 300),
      );

      expect(panned['x'], closeTo(base['x']! + 24, 0.001));
      expect(panned['y'], closeTo(base['y']! - 12, 0.001));
    });
  });
}
