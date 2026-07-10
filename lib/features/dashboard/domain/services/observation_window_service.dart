import 'package:intl/intl.dart';
import 'package:stardust/features/dashboard/domain/entities/observation_window.dart';

abstract class ObservationWindowService {
  ObservationWindow calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double moonPhase,
    required double visibilityScore,
    required bool beginnerMode,
  });
}

class MockObservationWindowService implements ObservationWindowService {
  const MockObservationWindowService();

  @override
  ObservationWindow calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double moonPhase,
    required double visibilityScore,
    required bool beginnerMode,
  }) {
    final score = (visibilityScore - (moonPhase * 10)).clamp(45, 96).round();
    final duskOffset = latitude.abs() > 45 ? 2 : 1;
    final start = DateTime(
      date.year,
      date.month,
      date.day,
      20 + duskOffset,
      40,
    );
    final end = start.add(Duration(minutes: beginnerMode ? 45 : 70));
    final target = score > 78 ? 'Venüs' : 'Ay';

    return ObservationWindow(
      bestStartTime: DateFormat('HH:mm').format(start),
      bestEndTime: DateFormat('HH:mm').format(end),
      skyScore: score,
      recommendedTarget: target,
      shortReason: moonPhase < 0.55
          ? 'Düşük Ay parlaklığı, dengeli görüş ve temiz bir batı gökyüzü.'
          : 'Ay parlak olduğu için gezegenler ve yüksek kontrastlı hedeflerle başlayın.',
      observationTip: target == 'Venüs'
          ? 'Alacakaranlıktan sonra batıya bakın ve doğrudan sokak ışıklarından kaçının.'
          : 'Gözlerinizin 10 dakika karanlığa alışmasını bekleyin, ardından Ay çevresini tarayın.',
    );
  }
}
