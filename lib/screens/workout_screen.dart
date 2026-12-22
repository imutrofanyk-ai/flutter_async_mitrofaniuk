import 'package:material_ui/material_ui.dart';

import '../models/heart_stats.dart';
import '../models/workout_plan.dart';
import '../services/workout_service.dart';
import '../services/workout_session.dart';
import '../widgets/formatters.dart';
import '../widgets/scenario_menu.dart';

/// Екран активного тренування. Повертає WorkoutResult після завершення
/// або null, якщо користувач вийшов без збереження.
class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key, required this.service, required this.plan});

  final WorkoutService service;
  final WorkoutPlan plan;

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final WorkoutSession _session = WorkoutSession();

  @override
  void initState() {
    super.initState();
    _session.start();
  }

  @override
  void dispose() {
    // Таймер, підписка на датчик і StreamController закриваються тут.
    _session.dispose();
    super.dispose();
  }

  void _togglePause() {
    setState(() {
      if (_session.isRunning) {
        _session.pause();
      } else {
        _session.start();
      }
    });
  }

  void _finish() {
    Navigator.of(context).pop(_session.finish(widget.plan.title));
  }

  Future<void> _confirmExit() async {
    // Поки відкрито діалог, тренування стоїть на паузі.
    final wasRunning = _session.isRunning;
    setState(_session.pause);

    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Вийти з тренування?'),
        content: const Text('Поточний результат не буде збережено.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Залишитися'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Вийти'),
          ),
        ],
      ),
    );
    if (!mounted) {
      return;
    }
    if (leave ?? false) {
      Navigator.of(context).pop();
    } else if (wasRunning) {
      setState(_session.start);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRunning = _session.isRunning;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _confirmExit();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.plan.title),
          actions: [ScenarioMenu(service: widget.service)],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StopwatchView(session: _session, isRunning: isRunning),
              const SizedBox(height: 16),
              _ExerciseCard(session: _session, plan: widget.plan),
              const SizedBox(height: 16),
              _HeartCard(session: _session),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _togglePause,
                      icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
                      label: Text(isRunning ? 'Пауза' : 'Продовжити'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _finish,
                      icon: const Icon(Icons.stop),
                      label: const Text('Завершити'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StopwatchView extends StatelessWidget {
  const _StopwatchView({required this.session, required this.isRunning});

  final WorkoutSession session;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        StreamBuilder<Duration>(
          stream: session.timeStream,
          initialData: session.elapsed,
          builder: (context, snapshot) => Text(
            formatStopwatch(snapshot.data ?? Duration.zero),
            key: const Key('stopwatch'),
            style: textTheme.displayLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Text(isRunning ? 'Тренування триває' : 'На паузі'),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.session, required this.plan});

  final WorkoutSession session;
  final WorkoutPlan plan;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: StreamBuilder<Duration>(
        stream: session.timeStream,
        initialData: session.elapsed,
        builder: (context, snapshot) {
          final progress = plan.progressAt(snapshot.data ?? Duration.zero);
          if (progress == null) {
            return const ListTile(
              leading: Icon(Icons.check_circle),
              title: Text('Усі вправи виконано'),
              subtitle: Text('Можна завершувати тренування'),
            );
          }
          return ListTile(
            leading: const Icon(Icons.fitness_center),
            title: Text(progress.exercise.name),
            subtitle: Text(
              'Вправа ${progress.index + 1} з ${plan.exercises.length}',
            ),
            trailing: Text('ще ${formatDuration(progress.left)}'),
          );
        },
      ),
    );
  }
}

class _HeartCard extends StatelessWidget {
  const _HeartCard({required this.session});

  final WorkoutSession session;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<HeartStats>(
          stream: session.heartStream,
          initialData: session.heart,
          builder: (context, snapshot) {
            final heart = snapshot.data ?? const HeartStats();
            return Row(
              children: [
                _HeartValue(label: 'Пульс', bpm: heart.current),
                _HeartValue(label: 'Середній', bpm: heart.average),
                _HeartValue(label: 'Максимальний', bpm: heart.max),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeartValue extends StatelessWidget {
  const _HeartValue({required this.label, required this.bpm});

  final String label;
  final int bpm;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(formatPulse(bpm), style: textTheme.headlineMedium),
          Text(label, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
