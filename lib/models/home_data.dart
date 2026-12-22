import 'user_profile.dart';
import 'workout_plan.dart';
import 'workout_result.dart';

/// Усе, що потрібно головному екрану після паралельного завантаження.
class HomeData {
  const HomeData({
    required this.plan,
    required this.profile,
    required this.recent,
  });

  final WorkoutPlan plan;
  final UserProfile profile;
  final List<WorkoutResult> recent;
}
