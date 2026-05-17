import 'package:sqlite3/sqlite3.dart';
import '../../domain/genre.dart';

class VideoGenreRepository {
  final Database _db;
  VideoGenreRepository(this._db);

  void assignGenreToVideo(String videoId, String genreId) {
    _db.execute(
      'INSERT OR IGNORE INTO video_genres(videoId, genreId) VALUES(?, ?)',
      [videoId, genreId],
    );
  }

  void removeGenreFromVideo(String videoId, String genreId) {
    _db.execute(
      'DELETE FROM video_genres WHERE videoId = ? AND genreId = ?',
      [videoId, genreId],
    );
  }

  List<Genre> getGenresForVideo(String videoId) {
    final rows = _db.select(
      '''
      SELECT g.id, g.name
      FROM genres g
      JOIN video_genres vg ON g.id = vg.genreId
      WHERE vg.videoId = ?
      ''',
      [videoId],
    );
    return rows.map((row) => Genre.fromMap(row)).toList();
  }
}
