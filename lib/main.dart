import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/fake_api.dart';
import 'services/workout_service.dart';

void main() {
  runApp(const FitnessApp());
}

class FitnessApp extends StatefulWidget {
  const FitnessApp({super.key});

  @override
  State<FitnessApp> createState() => _FitnessAppState();
}

class _FitnessAppState extends State<FitnessApp> {
  // Початкова частота збоїв. Під час роботи її змінює меню сценаріїв.
  final WorkoutService _service = WorkoutService(api: FakeApi(failureRate: 0));

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Фітнес-трекер',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: HomeScreen(service: _service),
    );
  }
}
