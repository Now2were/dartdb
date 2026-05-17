import 'dart:io';

String readLine(String label) {
  stdout.write(label);
  return stdin.readLineSync()?.trim() ?? '';
}

String readRequired(String label) {
  while (true) {
    final value = readLine(label);
    if (value.isNotEmpty) return value;
    stdout.writeln('Поле обязательно — введите непустое значение.');
  }
}

int readPositiveInt(String label) {
  while (true) {
    final raw = readLine(label);
    final parsed = int.tryParse(raw);
    if (parsed != null && parsed > 0) return parsed;
    stdout.writeln('Введите целое число больше 0.');
  }
}

double readPositiveDouble(String label) {
  while (true) {
    final raw = readLine(label).replaceAll(',', '.');
    final parsed = double.tryParse(raw);
    if (parsed != null && parsed > 0) return parsed;
    stdout.writeln('Введите число больше 0 (например: 9.99).');
  }
}

DateTime readDateTime(String label) {
  while (true) {
    final raw = readLine(label);
    try {
      return DateTime.parse(raw);
    } catch (_) {
      stdout.writeln(
        'Неверный формат даты. Используйте: 2026-12-31 или 2026-12-31T23:59:00',
      );
    }
  }
}

String readOption(String label, List<String> options) {
  final lower = options.map((o) => o.toLowerCase()).toList();
  while (true) {
    final raw = readLine(label).toLowerCase();
    if (lower.contains(raw)) return options[lower.indexOf(raw)];
    stdout.writeln('Допустимые значения: ${options.join(' | ')}');
  }
}
