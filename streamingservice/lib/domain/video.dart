import 'identity.dart';

class Video implements Identity {
  @override
  final String id;
  final String title;
  final String description;
  final int durationSeconds;

  const Video({
    required this.id,
    required this.title,
    required this.description,
    required this.durationSeconds,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'durationSeconds': durationSeconds,
      };

  factory Video.fromMap(Map<String, dynamic> map) => Video(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String? ?? '',
        durationSeconds: _asInt(map['durationSeconds']),
      );

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    throw FormatException('Ожидали целое число', value);
  }

  String get durationFormatted {
    final h = durationSeconds ~/ 3600;
    final m = (durationSeconds % 3600) ~/ 60;
    final s = durationSeconds % 60;
    return '${h}ч ${m.toString().padLeft(2, '0')}м ${s.toString().padLeft(2, '0')}с';
  }

  @override
  String toString() => '$title [$durationFormatted]';
}
