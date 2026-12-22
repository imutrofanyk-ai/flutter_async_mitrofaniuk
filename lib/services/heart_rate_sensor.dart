import 'dart:math';

/// Імітація датчика пульсу.
class HeartRateSensor {
  HeartRateSensor({Random? random}) : _random = random ?? Random();

  static const _target = 140;

  final Random _random;
  int _bpm = 95;

  /// Новий вимір щосекунди. Таймер усередині Stream.periodic існує лише
  /// доти, доки є підписка: скасували підписку - датчик зупинився.
  Stream<int> readings() {
    return Stream<int>.periodic(const Duration(seconds: 1), (_) => _next());
  }

  /// Пульс поступово наближається до цільового з випадковими коливаннями.
  int _next() {
    final drift = ((_target - _bpm) * 0.1).round();
    final noise = _random.nextInt(13) - 6;
    _bpm = (_bpm + drift + noise).clamp(80, 185);
    return _bpm;
  }
}
