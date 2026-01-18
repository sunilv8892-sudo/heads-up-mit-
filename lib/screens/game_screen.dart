import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart' as sensors;
import 'package:camera/camera.dart';

import '../camera_service.dart';
import '../models/game_models.dart';
import '../video_player_screen.dart';

class GameScreen extends StatefulWidget {
  final Deck selectedDeck;
  final int roundTime;

  const GameScreen({super.key, required this.selectedDeck, this.roundTime = 60});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  final CameraService _cameraService = CameraService();
  StreamSubscription? _gyroSub;
  bool _permissionsGranted = false;
  bool _isRecording = false;
  List<String> _words = [];
  int _index = 0;
  int _score = 0;
  int _timeLeft = 0;
  bool _canTilt = true;
  double? _lastYawRate;
  bool _feedbackVisible = false;
  Color _feedbackColor = Colors.transparent;
  String _feedbackText = '';
  bool _calibrated = true; // Gyro doesn't need calibration
  double _yawThreshold = 0.8; // More sensitive (was 1.5) rad/s rotation rate threshold
  int _countdown = 3;
  bool _isCountingDown = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timeLeft = widget.roundTime;
    _initGame();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _gyroSub?.cancel();
    _cameraService.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _cameraService.dispose();
    }
  }

  Future<void> _initGame() async {
    _words = List<String>.from(widget.selectedDeck.words);
    _words.shuffle();

    _permissionsGranted = await _cameraService.requestPermissions();
    if (_permissionsGranted) {
      await _cameraService.initializeCamera();
      // Start countdown first
      _startCountdown();
    }
  }

  void _startCountdown() {
    if (_countdown > 0) {
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() {
          _countdown--;
        });
        _startCountdown();
      });
    } else {
      _startGame();
    }
  }

  void _startGame() async {
    await _cameraService.startRecording();
    setState(() {
      _isRecording = true;
      _isCountingDown = false;
    });
    _startTimer();
    _startAccel();
  }

  void _startTimer() async {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _timeLeft--;
      });
      if (_timeLeft > 0) {
        _startTimer();
      } else {
        _endGame();
      }
    });
  }

  void _startAccel() {
    try {
      // Use gyroscope to detect head rotation (YAW around Z axis)
      // Positive Z rotation = RIGHT turn = CORRECT
      // Negative Z rotation = LEFT turn = PASS
      _gyroSub = sensors.gyroscopeEvents.listen(
        (event) {
          if (!_canTilt) return;

          final zRotation = event.z; // Rotation around Z axis (yaw) in rad/s
          _lastYawRate = zRotation;

          // Detect rotation threshold crossings
          // Positive rotation (head turning right) = CORRECT
          if (zRotation > _yawThreshold) {
            _onCorrect();
          }
          // Negative rotation (head turning left) = PASS
          else if (zRotation < -_yawThreshold) {
            _onPass();
          }
        },
        onError: (e) {
          print('Gyroscope error: $e');
        },
      );
    } catch (e) {
      print('Failed to initialize gyroscope: $e');
    }
  }

  void _onCorrect() {
    if (!_canTilt) return;
    _canTilt = false;
    _showFeedback(isCorrect: true);
  }

  void _onPass() {
    if (!_canTilt) return;
    _canTilt = false;
    _showFeedback(isCorrect: false);
  }

  void _showFeedback({required bool isCorrect}) {
    setState(() {
      _feedbackVisible = true;
      _feedbackColor = isCorrect ? Colors.green.withOpacity(0.92) : Colors.red.withOpacity(0.92);
      _feedbackText = isCorrect ? 'Correct' : 'Pass';
      if (isCorrect) _score++;
    });

    // Keep feedback visible briefly then advance
    Timer(const Duration(milliseconds: 600), () {
      setState(() {
        _feedbackVisible = false;
        _feedbackColor = Colors.transparent;
        _feedbackText = '';
      });
      _nextWord();
      // Re-enable tilt after a short debounce
      Timer(const Duration(milliseconds: 350), () {
        _canTilt = true;
      });
    });
  }

  void _nextWord() {
    setState(() {
      _index++;
    });
    if (_index >= _words.length) {
      _endGame();
    }
  }

  Future<void> _endGame() async {
    _gyroSub?.cancel();
    final path = await _cameraService.stopRecording();
    setState(() {
      _isRecording = false;
    });

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Round Complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Score: $_score'),
            const SizedBox(height: 8),
            if (path != null) Text('Saved: ${path.split('/').last}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Back'),
          ),
          if (path != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => VideoPlayerScreen(videoPath: path)),
                );
              },
              child: const Text('Watch Video'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isCountingDown) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _countdown > 0 ? '$_countdown' : 'GO!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 120,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Hold phone to forehead!',
                style: TextStyle(color: Colors.white70, fontSize: 24),
              ),
            ],
          ),
        ),
      );
    }

    final current = _index < _words.length ? _words[_index] : '';
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Dimmed camera preview in background
            if (_cameraService.controller != null && _cameraService.controller!.value.isInitialized)
              Opacity(opacity: 0.12, child: CameraPreview(_cameraService.controller!)),

            // Main content
            Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        Icon(_isRecording ? Icons.videocam : Icons.videocam_off, color: _isRecording ? Colors.red : Colors.white70),
                        const SizedBox(width: 8),
                        if (_lastYawRate != null) Text('Yaw: ${_lastYawRate!.toStringAsFixed(2)} rad/s', style: const TextStyle(color: Colors.white70)),
                        const SizedBox(width: 8),
                        Text('Threshold: ±${_yawThreshold.toStringAsFixed(2)} rad/s', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                      ]),

                      Text('Time: $_timeLeft', style: const TextStyle(color: Colors.white, fontSize: 18)),
                    ],
                  ),
                ),

                // Word display area
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(_feedbackVisible ? 0.0 : 0.95),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(28),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            current,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _feedbackVisible ? Colors.white : Colors.black,
                              fontSize: 84,
                              fontWeight: FontWeight.w800,
                              shadows: _feedbackVisible
                                  ? [BoxShadow(color: Colors.black.withOpacity(0.45), blurRadius: 10, offset: const Offset(0, 4))]
                                  : [],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom controls
                Padding(
                  padding: const EdgeInsets.only(bottom: 18.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Score: $_score', style: const TextStyle(color: Colors.white, fontSize: 16)),
                      const SizedBox(width: 28),
                      ElevatedButton(
                        onPressed: _endGame,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.white24),
                        child: const Text('End', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Fullscreen feedback overlay (green/red) shown when correct/pass
            AnimatedOpacity(
              opacity: _feedbackVisible ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 220),
              child: IgnorePointer(
                ignoring: !_feedbackVisible,
                child: Container(
                  color: _feedbackColor,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _feedbackText,
                          style: const TextStyle(color: Colors.white, fontSize: 56, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _feedbackText == 'Correct' ? '+1' : '',
                          style: const TextStyle(color: Colors.white70, fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
