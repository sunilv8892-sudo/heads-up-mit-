import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraService {
  CameraController? _controller;
  bool _isRecording = false;
  String? _currentVideoPath;

  Future<bool> requestPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final microphoneStatus = await Permission.microphone.request();

    return cameraStatus.isGranted && microphoneStatus.isGranted;
  }

  Future<void> initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first, // Fallback to first camera if no front camera
    );

    _controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: true,
    );

    await _controller!.initialize();
  }

  Future<void> startRecording() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      throw Exception('Camera not initialized');
    }

    if (_isRecording) return;

    await _controller!.startVideoRecording();
    _isRecording = true;
  }

  Future<String?> stopRecording() async {
    if (_controller == null || !_isRecording) return null;

    final videoFile = await _controller!.stopVideoRecording();
    _isRecording = false;

    // Save to permanent location
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final savedPath = '${directory.path}/game_video_$timestamp.mp4';

    await videoFile.saveTo(savedPath);
    _currentVideoPath = savedPath;

    return savedPath;
  }

  Future<void> dispose() async {
    if (_isRecording) {
      await stopRecording();
    }
    await _controller?.dispose();
    _controller = null;
  }

  bool get isRecording => _isRecording;
  CameraController? get controller => _controller;
  String? get currentVideoPath => _currentVideoPath;
}