import 'package:sqlite3/sqlite3.dart';
import '../../domain/genre.dart';

class GenreRepository {
  final Database _db;
  GenreRepository(this._db);

  void insert(Genre genre) {
    _db.execute(
      'INSERT OR REPLACE INTO genres(id, name) VALUES(?, ?)',
      [genre.id, genre.name],
    );
  }

  List<Genre> getAll() {
    final rows = _db.select('SELECT id, name FROM genres');
    return rows.map((row) => Genre.fromMap(row)).toList();
  }

  Genre? getById(String id) {
    final rows = _db.select(
      'SELECT id, name FROM genres WHERE id = ?',
      [id],
    );
    return rows.isNotEmpty ? Genre.fromMap(rows.first) : null;
  }

  void update(Genre genre) {
    _db.execute(
      'UPDATE genres SET name = ? WHERE id = ?',
      [genre.name, genre.id],
    );
  }

  void delete(String id) {
    _db.execute(
      'DELETE FROM genres WHERE id = ?',
      [id],
    );
  }
}
