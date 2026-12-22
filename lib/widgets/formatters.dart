import 'dart:async';

String _two(int value) => value.toString().padLeft(2, '0');

/// 00:00
String formatDuration(Duration value) {
  return '${_two(value.inMinutes)}:${_two(value.inSeconds % 60)}';
}

/// 00:00.0
String formatStopwatch(Duration value) {
  final tenths = value.inMilliseconds % 1000 ~/ 100;
  return '${formatDuration(value)}.$tenths';
}

/// 22.12.2026 18:05
String formatDate(DateTime value) {
  return '${_two(value.day)}.${_two(value.month)}.${value.year} '
      '${_two(value.hour)}:${_two(value.minute)}';
}

/// Нуль означає, що вимірів ще не було.
String formatPulse(int bpm) => bpm == 0 ? '—' : '$bpm';

String errorText(Object? error) {
  if (error is TimeoutException) {
    return 'Сервер не відповів вчасно';
  }
  return error?.toString() ?? 'Невідома помилка';
}
