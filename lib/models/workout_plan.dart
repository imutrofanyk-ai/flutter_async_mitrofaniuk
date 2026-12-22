/// Одна вправа плану.
class Exercise {
  const Exercise({required this.name, required this.duration});

  final String name;
  final Duration duration;
}

/// Вправа, що виконується зараз, її номер і час до її завершення.
class ExerciseProgress {
  const ExerciseProgress({
    required this.exercise,
    required this.index,
    required this.left,
  });

  final Exercise exercise;
  final int index;
  final Duration left;
}

/// План тренування: назва та список вправ.
class WorkoutPlan {
  const WorkoutPlan({required this.title, required this.exercises});

  final String title;
  final List<Exercise> exercises;

  bool get isEmpty => exercises.isEmpty;

  /// Визначає поточну вправу за часом секундоміра.
  /// Повертає null, якщо всі вправи плану вже виконано.
  ExerciseProgress? progressAt(Duration elapsed) {
    var end = Duration.zero;
    for (var i = 0; i < exercises.length; i++) {
      end += exercises[i].duration;
      if (elapsed < end) {
        return ExerciseProgress(
          exercise: exercises[i],
          index: i,
          left: end - elapsed,
        );
      }
    }
    return null;
  }
}
