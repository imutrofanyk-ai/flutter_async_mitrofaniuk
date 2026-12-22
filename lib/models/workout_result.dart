/// Результат завершеного тренування.
class WorkoutResult {
  const WorkoutResult({
    required this.id,
    required this.title,
    required this.finishedAt,
    required this.duration,
    required this.averagePulse,
    required this.maxPulse,
  });

  /// Унікальний ключ: повторна відправка не створює дубліката на сервері.
  final String id;
  final String title;
  final DateTime finishedAt;
  final Duration duration;
  final int averagePulse;
  final int maxPulse;
}
