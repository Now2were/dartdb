import 'package:sqlite3/sqlite3.dart';
import '../../domain/video.dart';

class VideoRepository {
  final Database _db;
  VideoRepository(this._db);

  void insert(Video video) {
    _db.execute(
      '''
      INSERT OR REPLACE INTO videos(
        id,
        title,
        description,
        durationSeconds
      ) VALUES(?, ?, ?, ?)
      ''',
      [
        video.id,
        video.title,
        video.description,
        video.durationSeconds,
      ],
    );
  }

  List<Video> getAll() {
    final rows = _db.select(
      'SELECT id, title, description, durationSeconds FROM videos',
    );
    return rows.map((row) => Video.fromMap(row)).toList();
  }

  Video? getById(String id) {
    final rows = _db.select(
      '''
      SELECT id, title, description, durationSeconds
      FROM videos
      WHERE id = ?
      ''',
      [id],
    );
    return rows.isNotEmpty ? Video.fromMap(rows.first) : null;
  }

  void update(Video video) {
    _db.execute(
      '''
      UPDATE videos
      SET title = ?, description = ?, durationSeconds = ?
      WHERE id = ?
      ''',
      [
        video.title,
        video.description,
        video.durationSeconds,
        video.id,
      ],
    );
  }

  void delete(String id) {
    _db.execute(
      'DELETE FROM videos WHERE id = ?',
      [id],
    );
  }
}
