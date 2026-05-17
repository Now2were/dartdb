import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../domain/genre.dart';
import '../domain/role.dart';
import '../domain/subscription.dart';
import '../domain/user.dart';
import '../domain/video.dart';

import 'repositories/role_repository.dart';
import 'repositories/user_repository.dart';
import 'repositories/genre_repository.dart';
import 'repositories/video_repository.dart';
import 'repositories/subscription_repository.dart';
import 'repositories/video_genre_repository.dart';
import 'repositories/favorite_repository.dart';

class StreamingDatabase {
  final Database _db;
  
  late final RoleRepository _roles;
  late final UserRepository _users;
  late final GenreRepository _genres;
  late final VideoRepository _videos;
  late final SubscriptionRepository _subscriptions;
  late final VideoGenreRepository _videoGenres;
  late final FavoriteRepository _favorites;

  StreamingDatabase(String filePath) : _db = sqlite3.open(filePath) {
    _createTables();
    _roles = RoleRepository(_db);
    _users = UserRepository(_db);
    _genres = GenreRepository(_db);
    _videos = VideoRepository(_db);
    _subscriptions = SubscriptionRepository(_db);
    _videoGenres = VideoGenreRepository(_db);
    _favorites = FavoriteRepository(_db);
  }

  factory StreamingDatabase.inApp() {
    final path = p.join(Directory.current.path, 'streaming.db');
    return StreamingDatabase(path);
  }

  void _createTables() {
    _db.execute('PRAGMA foreign_keys = ON;');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS roles (
        id   TEXT PRIMARY KEY,
        name TEXT NOT NULL
      );
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id     TEXT PRIMARY KEY,
        name   TEXT NOT NULL,
        email  TEXT NOT NULL UNIQUE,
        roleId TEXT NOT NULL,
        FOREIGN KEY (roleId) REFERENCES roles(id) ON DELETE RESTRICT
      );
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS genres (
        id   TEXT PRIMARY KEY,
        name TEXT NOT NULL
      );
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS videos (
        id              TEXT PRIMARY KEY,
        title           TEXT NOT NULL,
        description     TEXT NOT NULL DEFAULT '',
        durationSeconds INTEGER NOT NULL
      );
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS video_genres (
        videoId TEXT NOT NULL,
        genreId TEXT NOT NULL,
        PRIMARY KEY (videoId, genreId),
        FOREIGN KEY (videoId) REFERENCES videos(id) ON DELETE CASCADE,
        FOREIGN KEY (genreId) REFERENCES genres(id) ON DELETE CASCADE
      );
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS subscriptions (
        id      TEXT PRIMARY KEY,
        userId  TEXT NOT NULL,
        status  TEXT NOT NULL,
        endDate TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
      );
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS favorites (
        userId  TEXT NOT NULL,
        videoId TEXT NOT NULL,
        PRIMARY KEY (userId, videoId),
        FOREIGN KEY (userId)  REFERENCES users(id)  ON DELETE CASCADE,
        FOREIGN KEY (videoId) REFERENCES videos(id) ON DELETE CASCADE
      );
    ''');
  }

  void insertRole(Role role) => _roles.insert(role);
  List<Role> getAllRoles() => _roles.getAll();
  Role? getRoleById(String id) => _roles.getById(id);
  void updateRole(Role role) => _roles.update(role);
  void deleteRole(String id) => _roles.delete(id);

  void insertUser(User user) => _users.insert(user);
  List<User> getAllUsers() => _users.getAll();
  User? getUserById(String id) => _users.getById(id);
  void updateUser(User user) => _users.update(user);
  void deleteUser(String id) => _users.delete(id);

  void insertGenre(Genre genre) => _genres.insert(genre);
  List<Genre> getAllGenres() => _genres.getAll();
  Genre? getGenreById(String id) => _genres.getById(id);
  void updateGenre(Genre genre) => _genres.update(genre);
  void deleteGenre(String id) => _genres.delete(id);

  void insertVideo(Video video) => _videos.insert(video);
  List<Video> getAllVideos() => _videos.getAll();
  Video? getVideoById(String id) => _videos.getById(id);
  void updateVideo(Video video) => _videos.update(video);
  void deleteVideo(String id) => _videos.delete(id);

  void assignGenreToVideo(String videoId, String genreId) => _videoGenres.assignGenreToVideo(videoId, genreId);
  void removeGenreFromVideo(String videoId, String genreId) => _videoGenres.removeGenreFromVideo(videoId, genreId);
  List<Genre> getGenresForVideo(String videoId) => _videoGenres.getGenresForVideo(videoId);

  void insertSubscription(Subscription sub) => _subscriptions.insert(sub);
  List<Subscription> getAllSubscriptions() => _subscriptions.getAll();
  Subscription? getSubscriptionById(String id) => _subscriptions.getById(id);
  void updateSubscription(Subscription sub) => _subscriptions.update(sub);
  void deleteSubscription(String id) => _subscriptions.delete(id);

  void addFavorite(String userId, String videoId) => _favorites.addFavorite(userId, videoId);
  void removeFavorite(String userId, String videoId) => _favorites.removeFavorite(userId, videoId);
  List<Video> getFavoritesForUser(String userId) => _favorites.getFavoritesForUser(userId);

  Map<String, List<dynamic>> getAllData() => {
        'roles': getAllRoles(),
        'users': getAllUsers(),
        'genres': getAllGenres(),
        'videos': getAllVideos(),
        'subscriptions': getAllSubscriptions(),
      };

  void close() => _db.dispose();
}
