/// Профіль користувача.
class UserProfile {
  const UserProfile({required this.name, required this.weeklyGoal});

  final String name;

  /// Скільки тренувань на тиждень заплановано.
  final int weeklyGoal;
}
