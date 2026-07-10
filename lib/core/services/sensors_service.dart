import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

class SensorOrientation {
  final double azimuth; // 0 to 360 degrees (yaw)
  final double altitude; // -90 to 90 degrees (pitch)

  SensorOrientation({required this.azimuth, required this.altitude});
}

class SensorsService {
  StreamSubscription? _gyroscopeSubscription;
  StreamSubscription? _accelerometerSubscription;

  double _currentAzimuth = 0.0;
  double _currentAltitude = 0.0;

  final _orientationController =
      StreamController<SensorOrientation>.broadcast();
  Stream<SensorOrientation> get orientationStream =>
      _orientationController.stream;

  void startListening() {
    // Gyroscope updates change in yaw and pitch
    try {
      _gyroscopeSubscription = gyroscopeEventStream().listen((
        GyroscopeEvent event,
      ) {
        // Simple integration: rate of rotation * dt
        // Assuming ~50Hz stream, dt is approx 0.02s
        const double dt = 0.02;

        // Convert radians/sec to degrees
        final double dyaw = event.z * (180 / 3.14159) * dt;
        final double dpitch = event.x * (180 / 3.14159) * dt;

        _currentAzimuth = (_currentAzimuth - dyaw) % 360.0;
        if (_currentAzimuth < 0) _currentAzimuth += 360.0;

        _currentAltitude = (_currentAltitude + dpitch).clamp(-90.0, 90.0);

        _orientationController.add(
          SensorOrientation(
            azimuth: _currentAzimuth,
            altitude: _currentAltitude,
          ),
        );
      });
    } catch (_) {
      // Gyroscope not supported or simulator environment
      // We fall back to standard stream updates via manual sliders
    }

    try {
      _accelerometerSubscription = accelerometerEventStream().listen((
        AccelerometerEvent event,
      ) {
        // Adjust altitude pitch offset based on gravity vector fallback
        // pitch = atan2(-y, z)
        // This coordinates system aligns sensors fallback when stationary
        // double pitch = (180 / 3.14159) * (event.y / 9.8).clamp(-1.0, 1.0);
        // Can be used for sensor fusion logic
      });
    } catch (_) {}
  }

  void stopListening() {
    _gyroscopeSubscription?.cancel();
    _accelerometerSubscription?.cancel();
  }

  void simulateMovement(double azimuthDelta, double altitudeDelta) {
    _currentAzimuth = (_currentAzimuth + azimuthDelta) % 360.0;
    _currentAltitude = (_currentAltitude + altitudeDelta).clamp(-90.0, 90.0);
    _orientationController.add(
      SensorOrientation(azimuth: _currentAzimuth, altitude: _currentAltitude),
    );
  }
}
