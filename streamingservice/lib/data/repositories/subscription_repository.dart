import 'package:sqlite3/sqlite3.dart';
import '../../domain/subscription.dart';

class SubscriptionRepository {
  final Database _db;
  SubscriptionRepository(this._db);

  void insert(Subscription subscription) {
    _db.execute(
      '''
      INSERT OR REPLACE INTO subscriptions(
        id,
        userId,
        status,
        endDate
      ) VALUES(?, ?, ?, ?)
      ''',
      [
        subscription.id,
        subscription.userId,
        subscription.status,
        subscription.endDate.toIso8601String(),
      ],
    );
  }

  List<Subscription> getAll() {
    final rows = _db.select(
      'SELECT id, userId, status, endDate FROM subscriptions',
    );
    return rows.map((row) => Subscription.fromMap(row)).toList();
  }

  Subscription? getById(String id) {
    final rows = _db.select(
      '''
      SELECT id, userId, status, endDate
      FROM subscriptions
      WHERE id = ?
      ''',
      [id],
    );
    return rows.isNotEmpty ? Subscription.fromMap(rows.first) : null;
  }

  void update(Subscription subscription) {
    _db.execute(
      '''
      UPDATE subscriptions
      SET userId = ?, status = ?, endDate = ?
      WHERE id = ?
      ''',
      [
        subscription.userId,
        subscription.status,
        subscription.endDate.toIso8601String(),
        subscription.id,
      ],
    );
  }

  void delete(String id) {
    _db.execute(
      'DELETE FROM subscriptions WHERE id = ?',
      [id],
    );
  }
}
