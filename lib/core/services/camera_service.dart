import 'package:camera/camera.dart';

class CameraService {
  List<CameraDescription> _cameras = [];
  bool _initialized = false;

  List<CameraDescription> get cameras => _cameras;
  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      _cameras = await availableCameras();
      _initialized = true;
    } catch (e) {
      _cameras = [];
      _initialized = false;
      // Fail silently for desktop/simulators, allowing fallback overlays
    }
  }

  CameraController? createController(CameraDescription camera) {
    try {
      return CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
    } catch (e) {
      return null;
    }
  }

  CameraDescription? getRearCamera() {
    if (_cameras.isEmpty) return null;
    for (var cam in _cameras) {
      if (cam.lensDirection == CameraLensDirection.back) {
        return cam;
      }
    }
    return _cameras.first;
  }
}
