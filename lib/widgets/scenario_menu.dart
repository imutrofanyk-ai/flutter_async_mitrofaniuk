import 'package:material_ui/material_ui.dart';

import '../services/workout_service.dart';

/// Меню вибору поведінки мережі для демонстрації.
/// Новий сценарій діє на наступні запити.
class ScenarioMenu extends StatelessWidget {
  const ScenarioMenu({super.key, required this.service});

  final WorkoutService service;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<NetworkScenario>(
      tooltip: 'Сценарій мережі',
      icon: const Icon(Icons.network_check),
      onSelected: (scenario) {
        service.scenario = scenario;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Мережа: ${scenario.label}'),
              duration: const Duration(seconds: 1),
            ),
          );
      },
      itemBuilder: (context) => [
        for (final scenario in NetworkScenario.values)
          CheckedPopupMenuItem<NetworkScenario>(
            value: scenario,
            checked: scenario == service.scenario,
            child: Text(scenario.label),
          ),
      ],
    );
  }
}
