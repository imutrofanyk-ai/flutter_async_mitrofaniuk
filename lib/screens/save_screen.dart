import 'package:material_ui/material_ui.dart';

import '../models/workout_result.dart';
import '../services/workout_service.dart';
import '../widgets/formatters.dart';
import '../widgets/scenario_menu.dart';

/// Підсумок тренування та відправка результату на сервер.
class SaveScreen extends StatefulWidget {
  const SaveScreen({super.key, required this.service, required this.result});

  final WorkoutService service;
  final WorkoutResult result;

  @override
  State<SaveScreen> createState() => _SaveScreenState();
}

class _SaveScreenState extends State<SaveScreen> {
  /// Журнал невдалих спроб поточної відправки.
  final List<String> _failures = [];

  late Future<int> _saving;

  @override
  void initState() {
    super.initState();
    _saving = _send();
  }

  Future<int> _send() {
    return widget.service.saveResult(
      widget.result,
      onFailedAttempt: (attempt, error) {
        // Екран могли закрити, поки тривала спроба.
        if (!mounted) {
          return;
        }
        setState(() {
          _failures.add('Спроба $attempt: ${errorText(error)}');
        });
      },
    );
  }

  void _retry() {
    setState(() {
      _failures.clear();
      _saving = _send();
    });
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Результат'),
        actions: [ScenarioMenu(service: widget.service)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: Text(result.title),
                    subtitle: Text(formatDate(result.finishedAt)),
                  ),
                  _ResultRow('Тривалість', formatDuration(result.duration)),
                  _ResultRow(
                    'Середній пульс',
                    formatPulse(result.averagePulse),
                  ),
                  _ResultRow(
                    'Максимальний пульс',
                    formatPulse(result.maxPulse),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final failure in _failures)
              ListTile(
                dense: true,
                leading: const Icon(Icons.error_outline),
                title: Text(failure),
              ),
            FutureBuilder<int>(
              future: _saving,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return ListTile(
                    leading: const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                    title: Text(
                      'Надсилаємо: спроба ${_failures.length + 1} '
                      'з ${WorkoutService.maxRetries + 1}',
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return _SaveFailed(onRetry: _retry);
                }
                return _SaveDone(attempt: snapshot.requireData);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _SaveFailed extends StatelessWidget {
  const _SaveFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ListTile(
          leading: Icon(Icons.cloud_off),
          title: Text('Не вдалося зберегти'),
          subtitle: Text('Результат не втрачено, відправку можна повторити.'),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Повторити'),
        ),
      ],
    );
  }
}

class _SaveDone extends StatelessWidget {
  const _SaveDone({required this.attempt});

  final int attempt;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(Icons.cloud_done),
          title: const Text('Збережено на сервері'),
          subtitle: Text('Успішна спроба: $attempt'),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('На головну'),
        ),
      ],
    );
  }
}
