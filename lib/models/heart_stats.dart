/// Показники пульсу: поточний, середній і максимальний.
/// Об'єкт незмінний: кожен новий вимір створює нову копію.
class HeartStats {
  const HeartStats({
    this.current = 0,
    this.max = 0,
    this.sum = 0,
    this.count = 0,
  });

  final int current;
  final int max;
  final int sum;
  final int count;

  int get average => count == 0 ? 0 : (sum / count).round();

  HeartStats add(int bpm) {
    return HeartStats(
      current: bpm,
      max: bpm > max ? bpm : max,
      sum: sum + bpm,
      count: count + 1,
    );
  }
}
