import 'identity.dart';

class User implements Identity {
  @override
  final String id;
  final String name;
  final String email;
  final String roleId;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.roleId,
  });

  Map<String, dynamic> toMap() =>
      {'id': id, 'name': name, 'email': email, 'roleId': roleId};

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        roleId: map['roleId'] as String,
      );

  @override
  String toString() => '$name <$email> [role: $roleId]';
}
