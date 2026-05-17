import 'package:sqlite3/sqlite3.dart';
import '../../domain/role.dart';

class RoleRepository {
  final Database _db;
  RoleRepository(this._db);

  void insert(Role role) {
    _db.execute(
      'INSERT OR REPLACE INTO roles(id, name) VALUES(?, ?)',
      [role.id, role.name],
    );
  }

  List<Role> getAll() {
    final rows = _db.select('SELECT id, name FROM roles');
    return rows.map((row) => Role.fromMap(row)).toList();
  }

  Role? getById(String id) {
    final rows = _db.select(
      'SELECT id, name FROM roles WHERE id = ?',
      [id],
    );
    return rows.isNotEmpty ? Role.fromMap(rows.first) : null;
  }

  void update(Role role) {
    _db.execute(
      'UPDATE roles SET name = ? WHERE id = ?',
      [role.name, role.id],
    );
  }

  void delete(String id) {
    _db.execute(
      'DELETE FROM roles WHERE id = ?',
      [id],
    );
  }
}
