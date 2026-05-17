import 'package:sqlite3/sqlite3.dart';
import '../../domain/user.dart';

class UserRepository {
  final Database _db;
  UserRepository(this._db);

  void insert(User user) {
    _db.execute(
      'INSERT OR REPLACE INTO users(id, name, email, roleId) VALUES(?, ?, ?, ?)',
      [user.id, user.name, user.email, user.roleId],
    );
  }

  List<User> getAll() {
    final rows = _db.select(
      'SELECT id, name, email, roleId FROM users',
    );
    return rows.map((row) => User.fromMap(row)).toList();
  }

  User? getById(String id) {
    final rows = _db.select(
      'SELECT id, name, email, roleId FROM users WHERE id = ?',
      [id],
    );
    return rows.isNotEmpty ? User.fromMap(rows.first) : null;
  }

  void update(User user) {
    _db.execute(
      'UPDATE users SET name = ?, email = ?, roleId = ? WHERE id = ?',
      [user.name, user.email, user.roleId, user.id],
    );
  }

  void delete(String id) {
    _db.execute(
      'DELETE FROM users WHERE id = ?',
      [id],
    );
  }
}
