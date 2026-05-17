import 'identity.dart';

class Genre implements Identity {
  @override
  final String id;
  final String name;

  const Genre({required this.id, required this.name});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory Genre.fromMap(Map<String, dynamic> map) => Genre(
        id: map['id'] as String,
        name: map['name'] as String,
      );

  @override
  String toString() => '$id — $name';
}
