import 'identity.dart';

class Subscription implements Identity {
  @override
  final String id;
  final String userId;
  final String status;
  final DateTime endDate;

  const Subscription({
    required this.id,
    required this.userId,
    required this.status,
    required this.endDate,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'status': status,
        'endDate': endDate.toIso8601String(),
      };

  factory Subscription.fromMap(Map<String, dynamic> map) => Subscription(
        id: map['id'] as String,
        userId: map['userId'] as String,
        status: map['status'] as String,
        endDate: DateTime.parse(map['endDate'] as String),
      );

  @override
  String toString() =>
      'Подписка $id | пользователь: $userId | статус: $status | до: ${endDate.toLocal()}';
}
