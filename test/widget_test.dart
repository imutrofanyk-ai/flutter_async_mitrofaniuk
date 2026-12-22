import 'dart:math';

import 'package:fitness_workout/main.dart';
import 'package:fitness_workout/models/workout_result.dart';
import 'package:fitness_workout/services/fake_api.dart';
import 'package:fitness_workout/services/workout_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Повертає задані числа по черзі, щоб збої були передбачуваними.
class _ScriptedRandom implements Random {
  _ScriptedRandom(this._values);

  final List<double> _values;
  int _index = 0;

  @override
  double nextDouble() => _values[_index++];

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  int nextInt(int max) => throw UnimplementedError();
}

final _result = WorkoutResult(
  id: 'test',
  title: 'Тест',
  finishedAt: DateTime(2026, 12, 22),
  duration: const Duration(minutes: 1),
  averagePulse: 120,
  maxPulse: 150,
);

String _stopwatchText(WidgetTester tester) {
  return tester.widget<Text>(find.byKey(const Key('stopwatch'))).data!;
}

void main() {
  test('після збою відправка повторюється і завершується успіхом', () async {
    final service = WorkoutService(
      api: FakeApi(failureRate: 0.5, random: _ScriptedRandom([0.1, 0.9])),
    );
    final attempt = await service.saveResult(_result);
    expect(attempt, 2);
    expect(service.pending.value, isEmpty);
  });

  test('після всіх невдалих спроб результат лишається в черзі', () async {
    final service = WorkoutService(api: FakeApi(failureRate: 1));
    var failures = 0;
    await expectLater(
      service.saveResult(
        _result,
        onFailedAttempt: (attempt, error) => failures++,
      ),
      throwsA(isA<ApiException>()),
    );
    expect(failures, WorkoutService.maxRetries + 1);
    expect(service.pending.value.single.id, 'test');
  });

  testWidgets('на паузі секундомір не змінюється', (tester) async {
    await tester.pumpWidget(const FitnessApp());
    expect(find.text('Завантажуємо план…'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.tap(find.text('Почати тренування'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    await tester.tap(find.text('Пауза'));
    await tester.pump();
    final paused = _stopwatchText(tester);
    expect(paused, isNot('00:00.0'));

    await tester.pump(const Duration(seconds: 5));
    expect(_stopwatchText(tester), paused);

    await tester.tap(find.text('Продовжити'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(_stopwatchText(tester), isNot(paused));
  });
}
