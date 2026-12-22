import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/home_data.dart';
import '../models/user_profile.dart';
import '../models/workout_plan.dart';
import '../models/workout_result.dart';
import 'fake_api.dart';

/// Сценарії мережі для демонстрації станів на захисті.
enum NetworkScenario {
  stable('Стабільна мережа'),
  flaky('Збої 50 %', failureRate: 0.5),
  offline('Сервер недоступний (100 %)', failureRate: 1),
  slow('Повільна мережа (тайм-аут)', extraDelayMs: 6000),
  empty('Порожні дані');

  const NetworkScenario(
    this.label, {
    this.failureRate = 0,
    this.extraDelayMs = 0,
  });

  final String label;
  final double failureRate;
  final int extraDelayMs;
}

/// Завантажує дані для екранів і надсилає результати тренувань.
class WorkoutService {
  WorkoutService({required FakeApi api}) : _api = api;

  static const loadTimeout = Duration(seconds: 4);
  static const saveTimeout = Duration(seconds: 3);
  static const maxRetries = 3;
  static const _retryDelay = Duration(milliseconds: 500);

  final FakeApi _api;

  /// Результати, які ще не вдалося надіслати. Живуть у сервісі, а не у
  /// віджеті, тому не зникають, якщо закрити екран збереження.
  final ValueNotifier<List<WorkoutResult>> pending =
      ValueNotifier<List<WorkoutResult>>(const []);

  NetworkScenario _scenario = NetworkScenario.stable;
  NetworkScenario get scenario => _scenario;

  set scenario(NetworkScenario value) {
    _scenario = value;
    _api.failureRate = value.failureRate;
    _api.extraDelayMs = value.extraDelayMs;
  }

  /// «База даних» імітованого сервера.
  final Map<String, WorkoutResult> _server = {
    for (final result in _history) result.id: result,
  };

  Future<WorkoutPlan> fetchPlan() {
    return _api.request(
      () => WorkoutPlan(
        title: 'Кругове тренування',
        exercises:
            _scenario == NetworkScenario.empty ? const [] : _exercises,
      ),
    );
  }

  Future<UserProfile> fetchProfile() {
    return _api.request(
      () => const UserProfile(name: 'Іван', weeklyGoal: 4),
      delayMs: 500,
    );
  }

  /// Три останні тренування, найновіші першими.
  Future<List<WorkoutResult>> fetchRecent() {
    return _api.request(
      () {
        if (_scenario == NetworkScenario.empty) {
          return <WorkoutResult>[];
        }
        final all = _server.values.toList()
          ..sort((a, b) => b.finishedAt.compareTo(a.finishedAt));
        return all.take(3).toList();
      },
      delayMs: 1200,
    );
  }

  /// Паралельне завантаження: усі три запити стартують одразу, тому загальний
  /// час дорівнює найдовшому з них (1,2 с), а не сумі (2,5 с).
  Future<HomeData> loadHome() async {
    final plan = fetchPlan();
    final profile = fetchProfile();
    final recent = fetchRecent();

    await Future.wait<Object>([plan, profile, recent]).timeout(loadTimeout);

    return HomeData(
      plan: await plan,
      profile: await profile,
      recent: await recent,
    );
  }

  /// Надсилає результат: перша спроба і до [maxRetries] повторних.
  /// Кожна спроба має тайм-аут, пауза між спробами щоразу довша.
  /// Повертає номер успішної спроби.
  Future<int> saveResult(
    WorkoutResult result, {
    void Function(int attempt, Object error)? onFailedAttempt,
  }) async {
    _addPending(result);
    for (var attempt = 1;; attempt++) {
      try {
        await _api
            .request<void>(() => _server[result.id] = result)
            .timeout(saveTimeout);
        _removePending(result);
        return attempt;
      } on Exception catch (error) {
        onFailedAttempt?.call(attempt, error);
        if (attempt > maxRetries) {
          rethrow;
        }
      }
      await Future<void>.delayed(_retryDelay * attempt);
    }
  }

  void dispose() {
    pending.dispose();
  }

  void _addPending(WorkoutResult result) {
    if (pending.value.any((item) => item.id == result.id)) {
      return;
    }
    pending.value = [...pending.value, result];
  }

  void _removePending(WorkoutResult result) {
    pending.value =
        pending.value.where((item) => item.id != result.id).toList();
  }

  static const _exercises = [
    Exercise(name: 'Розминка', duration: Duration(seconds: 20)),
    Exercise(name: 'Присідання', duration: Duration(seconds: 30)),
    Exercise(name: 'Віджимання', duration: Duration(seconds: 30)),
    Exercise(name: 'Планка', duration: Duration(seconds: 30)),
    Exercise(name: 'Розтяжка', duration: Duration(seconds: 20)),
  ];

  static final _history = [
    WorkoutResult(
      id: 'seed-1',
      title: 'Біг у парку',
      finishedAt: DateTime(2026, 12, 14, 8, 30),
      duration: const Duration(minutes: 32, seconds: 10),
      averagePulse: 142,
      maxPulse: 171,
    ),
    WorkoutResult(
      id: 'seed-2',
      title: 'Силове тренування',
      finishedAt: DateTime(2026, 12, 16, 18, 5),
      duration: const Duration(minutes: 45),
      averagePulse: 128,
      maxPulse: 159,
    ),
    WorkoutResult(
      id: 'seed-3',
      title: 'Кругове тренування',
      finishedAt: DateTime(2026, 12, 18, 19, 20),
      duration: const Duration(minutes: 24, seconds: 40),
      averagePulse: 137,
      maxPulse: 168,
    ),
    WorkoutResult(
      id: 'seed-4',
      title: 'Розтяжка',
      finishedAt: DateTime(2026, 12, 20, 10),
      duration: const Duration(minutes: 18),
      averagePulse: 96,
      maxPulse: 112,
    ),
  ];
}
