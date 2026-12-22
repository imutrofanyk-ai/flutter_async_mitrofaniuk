import 'dart:math';

/// Помилка імітованого сервера.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Імітація мережі: затримка та керована частота збоїв.
class FakeApi {
  FakeApi({this.failureRate = 0.2, Random? random})
      : _random = random ?? Random();

  /// Частота збоїв: 0.0 - ніколи, 1.0 - завжди.
  double failureRate;

  /// Додаткова затримка, щоб показати спрацювання тайм-ауту.
  int extraDelayMs = 0;

  final Random _random;

  Future<T> request<T>(T Function() respond, {int delayMs = 800}) async {
    await Future<void>.delayed(
      Duration(milliseconds: delayMs + extraDelayMs),
    );
    if (_random.nextDouble() < failureRate) {
      throw const ApiException('Сервер недоступний');
    }
    return respond();
  }
}
