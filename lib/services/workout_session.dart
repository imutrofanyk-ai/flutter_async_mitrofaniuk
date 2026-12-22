import 'dart:async';

import '../models/heart_stats.dart';
import '../models/workout_result.dart';
import 'heart_rate_sensor.dart';

/// Активне тренування: секундомір і пульс у вигляді потоків.
class WorkoutSession {
  WorkoutSession({HeartRateSensor? sensor})
      : _sensor = sensor ?? HeartRateSensor();

  static const _tick = Duration(milliseconds: 100);

  final HeartRateSensor _sensor;

  // broadcast, бо час слухають два StreamBuilder: секундомір і вправа.
  final _timeController = StreamController<Duration>.broadcast();
  final _heartController = StreamController<HeartStats>.broadcast();

  Timer? _timer;
  StreamSubscription<int>? _sensorSubscription;

  Duration _elapsed = Duration.zero;
  HeartStats _heart = const HeartStats();

  Stream<Duration> get timeStream => _timeController.stream;
  Stream<HeartStats> get heartStream => _heartController.stream;

  Duration get elapsed => _elapsed;
  HeartStats get heart => _heart;
  bool get isRunning => _timer != null;

  /// Запускає або продовжує тренування.
  void start() {
    if (isRunning || _timeController.isClosed) {
      return;
    }
    _timer = Timer.periodic(_tick, (_) {
      _elapsed += _tick;
      _timeController.add(_elapsed);
    });
    _sensorSubscription = _sensor.readings().listen((bpm) {
      _heart = _heart.add(bpm);
      _heartController.add(_heart);
    });
  }

  /// Пауза зупиняє самі джерела подій: таймер скасовано, підписку на датчик
  /// закрито. Накопичені час і пульс лишаються в полях класу.
  void pause() {
    _timer?.cancel();
    _timer = null;
    _sensorSubscription?.cancel();
    _sensorSubscription = null;
  }

  /// Зупиняє тренування і формує результат.
  WorkoutResult finish(String title) {
    pause();
    final now = DateTime.now();
    return WorkoutResult(
      id: 'workout-${now.microsecondsSinceEpoch}',
      title: title,
      finishedAt: now,
      duration: _elapsed,
      averagePulse: _heart.average,
      maxPulse: _heart.max,
    );
  }

  /// Звільняє таймер, підписку та обидва контролери.
  void dispose() {
    pause();
    _timeController.close();
    _heartController.close();
  }
}
