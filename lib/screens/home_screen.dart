import 'package:material_ui/material_ui.dart';

import '../models/home_data.dart';
import '../models/workout_plan.dart';
import '../models/workout_result.dart';
import '../services/workout_service.dart';
import '../widgets/formatters.dart';
import '../widgets/scenario_menu.dart';
import '../widgets/state_views.dart';
import 'save_screen.dart';
import 'workout_screen.dart';

/// Головний екран: профіль, план і три останні тренування.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.service});

  final WorkoutService service;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Future зберігається в полі, а не створюється в build(): інакше кожне
  // перемальовування запускало б нове завантаження.
  late Future<HomeData> _homeData;

  @override
  void initState() {
    super.initState();
    _homeData = widget.service.loadHome();
  }

  void _reload() {
    setState(() {
      _homeData = widget.service.loadHome();
    });
  }

  Future<void> _startWorkout(WorkoutPlan plan) async {
    final result = await Navigator.of(context).push<WorkoutResult>(
      MaterialPageRoute(
        builder: (context) =>
            WorkoutScreen(service: widget.service, plan: plan),
      ),
    );
    if (!mounted || result == null) {
      return;
    }
    await _openSave(result);
  }

  Future<void> _openSave(WorkoutResult result) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) =>
            SaveScreen(service: widget.service, result: result),
      ),
    );
    if (!mounted) {
      return;
    }
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Фітнес-трекер'),
        actions: [
          ScenarioMenu(service: widget.service),
          IconButton(
            tooltip: 'Оновити',
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
      body: Column(
        children: [
          _PendingBanner(service: widget.service, onSend: _openSave),
          Expanded(
            child: FutureBuilder<HomeData>(
              future: _homeData,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingView(message: 'Завантажуємо план…');
                }
                if (snapshot.hasError) {
                  return MessageView(
                    icon: Icons.cloud_off,
                    title: 'Не вдалося завантажити дані',
                    message: errorText(snapshot.error),
                    actionLabel: 'Повторити',
                    onAction: _reload,
                  );
                }
                final data = snapshot.requireData;
                if (data.plan.isEmpty) {
                  return MessageView(
                    icon: Icons.event_busy,
                    title: 'План порожній',
                    message: 'На сьогодні вправ не заплановано.',
                    actionLabel: 'Оновити',
                    onAction: _reload,
                  );
                }
                return _HomeContent(
                  data: data,
                  onStart: () => _startWorkout(data.plan),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Нагадування про результати, які ще не потрапили на сервер.
class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.service, required this.onSend});

  final WorkoutService service;
  final void Function(WorkoutResult result) onSend;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<WorkoutResult>>(
      valueListenable: service.pending,
      builder: (context, pending, child) {
        if (pending.isEmpty) {
          return const SizedBox.shrink();
        }
        return Material(
          color: Theme.of(context).colorScheme.errorContainer,
          child: ListTile(
            leading: const Icon(Icons.sync_problem),
            title: Text('Не надіслано тренувань: ${pending.length}'),
            trailing: TextButton(
              onPressed: () => onSend(pending.first),
              child: const Text('Надіслати'),
            ),
          ),
        );
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.data, required this.onStart});

  final HomeData data;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Вітаємо, ${data.profile.name}!',
          style: textTheme.headlineSmall,
        ),
        Text('Ціль: ${data.profile.weeklyGoal} тренування на тиждень'),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(data.plan.title, style: textTheme.titleLarge),
                const SizedBox(height: 8),
                for (final exercise in data.plan.exercises)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(child: Text(exercise.name)),
                        Text(formatDuration(exercise.duration)),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onStart,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Почати тренування'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Останні тренування', style: textTheme.titleMedium),
        if (data.recent.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Тренувань ще не було.'),
          ),
        for (final result in data.recent)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.fitness_center),
            title: Text(result.title),
            subtitle: Text(
              '${formatDate(result.finishedAt)}\n'
              'Пульс: сер. ${formatPulse(result.averagePulse)}, '
              'макс. ${formatPulse(result.maxPulse)}',
            ),
            isThreeLine: true,
            trailing: Text(formatDuration(result.duration)),
          ),
      ],
    );
  }
}
