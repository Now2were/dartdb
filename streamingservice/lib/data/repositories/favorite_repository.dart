import 'package:sqlite3/sqlite3.dart';
import '../../domain/video.dart';

class FavoriteRepository {
  final Database _db;
  FavoriteRepository(this._db);

  void addFavorite(String userId, String videoId) {
    _db.execute(
      'INSERT OR IGNORE INTO favorites(userId, videoId) VALUES(?, ?)',
      [userId, videoId],
    );
  }

  void removeFavorite(String userId, String videoId) {
    _db.execute(
      'DELETE FROM favorites WHERE userId = ? AND videoId = ?',
      [userId, videoId],
    );
  }

  List<Video> getFavoritesForUser(String userId) {
    final rows = _db.select(
      '''
      SELECT v.id, v.title, v.description, v.durationSeconds
      FROM videos v
      JOIN favorites f ON v.id = f.videoId
      WHERE f.userId = ?
      ''',
      [userId],
    );
    return rows.map((row) => Video.fromMap(row)).toList();
  }
}
