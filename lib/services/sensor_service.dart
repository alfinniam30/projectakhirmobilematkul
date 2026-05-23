import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class SensorService {
  StreamSubscription<AccelerometerEvent>? _subscription;
  DateTime? _lastShakeTime;

  void startShakeDetection({
    required Function() onShake,
  }) {
    _subscription = accelerometerEventStream().listen((event) {
      final acceleration = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );

      if (acceleration > 18) {
        final now = DateTime.now();

        if (_lastShakeTime == null ||
            now.difference(_lastShakeTime!).inMilliseconds > 1200) {
          _lastShakeTime = now;
          onShake();
        }
      }
    });
  }

  void stopShakeDetection() {
    _subscription?.cancel();
  }
}