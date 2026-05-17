import 'package:test/test.dart';
import 'package:streamingservice/streamingservice.dart';

StreamingDatabase _makeDb() => StreamingDatabase(':memory:');

void main() {
  group('Role', () {
    test('toMap / fromMap — round-trip', () {
      const r = Role(id: 'r1', name: 'Premium');
      final map = r.toMap();
      final r2 = Role.fromMap(map);
      expect(r2.id, equals('r1'));
      expect(r2.name, equals('Premium'));
    });
  });

  group('Video', () {
    test('durationFormatted форматирует корректно', () {
      const v = Video(
        id: 'v1',
        title: 'Test',
        description: '',
        durationSeconds: 3661,
      );
      expect(v.durationFormatted, equals('1ч 01м 01с'));
    });

    test('fromMap — числовые поля парсятся без ошибок', () {
      final map = {
        'id': 'v2',
        'title': 'Film',
        'description': 'Desc',
        'durationSeconds': 5400,
      };
      final v = Video.fromMap(map);
      expect(v.durationSeconds, equals(5400));
    });

    test('fromMap бросает FormatException при нечисловом durationSeconds', () {
      final map = {
        'id': 'v3',
        'title': 'Bad',
        'description': '',
        'durationSeconds': 'oops',
      };
      expect(() => Video.fromMap(map), throwsA(isA<FormatException>()));
    });
  });

  group('Subscription', () {
    test('toMap / fromMap сохраняет DateTime без потери точности', () {
      final dt = DateTime.utc(2027, 6, 15, 12, 0, 0);
      final s = Subscription(
        id: 's1',
        userId: 'u1',
        status: 'active',
        endDate: dt,
      );
      final s2 = Subscription.fromMap(s.toMap());
      expect(s2.endDate, equals(dt));
    });

    test('fromMap бросает исключение на неверную дату', () {
      final map = {
        'id': 's2',
        'userId': 'u1',
        'status': 'trial',
        'endDate': 'not-a-date',
      };
      expect(() => Subscription.fromMap(map), throwsA(isA<FormatException>()));
    });
  });

  group('StreamingDatabase — roles CRUD', () {
    late StreamingDatabase db;
    setUp(() => db = _makeDb());
    tearDown(() => db.close());
    test('insert + getAll', () {
      db.insertRole(const Role(id: 'r1', name: 'Guest'));
      expect(db.getAllRoles().length, equals(1));
    });

    test('getById возвращает null для несуществующего id', () {
      expect(db.getRoleById('nope'), isNull);
    });

    test('update меняет имя', () {
      db.insertRole(const Role(id: 'r1', name: 'Old'));
      db.updateRole(const Role(id: 'r1', name: 'New'));
      expect(db.getRoleById('r1')!.name, equals('New'));
    });

    test('delete удаляет запись', () {
      db.insertRole(const Role(id: 'r1', name: 'ToDelete'));
      db.deleteRole('r1');
      expect(db.getAllRoles(), isEmpty);
    });
  });

  group('StreamingDatabase — users CRUD', () {
    late StreamingDatabase db;
    setUp(() {
      db = _makeDb();
      db.insertRole(const Role(id: 'r1', name: 'Member'));
    });
    tearDown(() => db.close());
    test('insert + getById', () {
      db.insertUser(
        const User(
            id: 'u1', name: 'Anna', email: 'anna@x.com', roleId: 'r1'),
      );
      final u = db.getUserById('u1');
      expect(u?.name, equals('Anna'));
    });

    test('update email', () {
      db.insertUser(
        const User(
            id: 'u1', name: 'Anna', email: 'old@x.com', roleId: 'r1'),
      );
      db.updateUser(
        const User(
            id: 'u1', name: 'Anna', email: 'new@x.com', roleId: 'r1'),
      );
      expect(db.getUserById('u1')!.email, equals('new@x.com'));
    });

    test('delete удаляет пользователя', () {
      db.insertUser(
        const User(
            id: 'u1', name: 'Bob', email: 'bob@x.com', roleId: 'r1'),
      );
      db.deleteUser('u1');
      expect(db.getUserById('u1'), isNull);
    });
  });

  group('StreamingDatabase — videos CRUD', () {
    late StreamingDatabase db;
    setUp(() => db = _makeDb());
    tearDown(() => db.close());
    test('insert + getAll', () {
      db.insertVideo(const Video(
        id: 'v1',
        title: 'Inception',
        description: 'Dream',
        durationSeconds: 8820,
      ));
      expect(db.getAllVideos().length, equals(1));
    });

    test('update title', () {
      db.insertVideo(const Video(
        id: 'v1',
        title: 'Old Title',
        description: '',
        durationSeconds: 3600,
      ));
      db.updateVideo(const Video(
        id: 'v1',
        title: 'New Title',
        description: '',
        durationSeconds: 3600,
      ));
      expect(db.getVideoById('v1')!.title, equals('New Title'));
    });

    test('delete удаляет видео', () {
      db.insertVideo(const Video(
        id: 'v1',
        title: 'Del',
        description: '',
        durationSeconds: 1,
      ));
      db.deleteVideo('v1');
      expect(db.getVideoById('v1'), isNull);
    });
  });

  group('StreamingDatabase — genres CRUD', () {
    late StreamingDatabase db;
    setUp(() => db = _makeDb());
    tearDown(() => db.close());
    test('insert + getAll', () {
      db.insertGenre(const Genre(id: 'g1', name: 'Action'));
      db.insertGenre(const Genre(id: 'g2', name: 'Drama'));
      expect(db.getAllGenres().length, equals(2));
    });

    test('update genre name', () {
      db.insertGenre(const Genre(id: 'g1', name: 'Thriller'));
      db.updateGenre(const Genre(id: 'g1', name: 'Horror'));
      expect(db.getGenreById('g1')!.name, equals('Horror'));
    });
  });

  group('StreamingDatabase — video_genres (many-to-many)', () {
    late StreamingDatabase db;
    setUp(() {
      db = _makeDb();
      db.insertGenre(const Genre(id: 'g1', name: 'Sci-Fi'));
      db.insertGenre(const Genre(id: 'g2', name: 'Action'));
      db.insertVideo(const Video(
        id: 'v1',
        title: 'Matrix',
        description: '',
        durationSeconds: 8160,
      ));
    });
    tearDown(() => db.close());
    test('assign + getGenresForVideo', () {
      db.assignGenreToVideo('v1', 'g1');
      db.assignGenreToVideo('v1', 'g2');
      final genres = db.getGenresForVideo('v1');
      expect(genres.length, equals(2));
    });

    test('повторный assign не создаёт дубликат', () {
      db.assignGenreToVideo('v1', 'g1');
      db.assignGenreToVideo('v1', 'g1');
      expect(db.getGenresForVideo('v1').length, equals(1));
    });

    test('removeGenreFromVideo убирает связь', () {
      db.assignGenreToVideo('v1', 'g1');
      db.removeGenreFromVideo('v1', 'g1');
      expect(db.getGenresForVideo('v1'), isEmpty);
    });
  });

  group('StreamingDatabase — subscriptions CRUD', () {
    late StreamingDatabase db;
    setUp(() {
      db = _makeDb();
      db.insertRole(const Role(id: 'r1', name: 'Member'));
      db.insertUser(
        const User(
            id: 'u1', name: 'Ivan', email: 'i@x.com', roleId: 'r1'),
      );
    });
    tearDown(() => db.close());
    test('insert + getById', () {
      db.insertSubscription(Subscription(
        id: 's1',
        userId: 'u1',
        status: 'active',
        endDate: DateTime.utc(2027, 1, 1),
      ));
      expect(db.getSubscriptionById('s1')?.status, equals('active'));
    });

    test('update status', () {
      db.insertSubscription(Subscription(
        id: 's1',
        userId: 'u1',
        status: 'trial',
        endDate: DateTime.utc(2027, 1, 1),
      ));
      db.updateSubscription(Subscription(
        id: 's1',
        userId: 'u1',
        status: 'expired',
        endDate: DateTime.utc(2027, 1, 1),
      ));
      expect(db.getSubscriptionById('s1')!.status, equals('expired'));
    });

    test('delete subscription', () {
      db.insertSubscription(Subscription(
        id: 's1',
        userId: 'u1',
        status: 'active',
        endDate: DateTime.utc(2027, 6, 1),
      ));
      db.deleteSubscription('s1');
      expect(db.getSubscriptionById('s1'), isNull);
    });

    test('cascade: удаление пользователя удаляет его подписки', () {
      db.insertSubscription(Subscription(
        id: 's1',
        userId: 'u1',
        status: 'active',
        endDate: DateTime.utc(2027, 1, 1),
      ));
      db.deleteUser('u1');
      expect(db.getAllSubscriptions(), isEmpty);
    });
  });

  group('StreamingDatabase — favorites (many-to-many)', () {
    late StreamingDatabase db;
    setUp(() {
      db = _makeDb();
      db.insertRole(const Role(id: 'r1', name: 'Member'));
      db.insertUser(
        const User(
            id: 'u1', name: 'Olga', email: 'o@x.com', roleId: 'r1'),
      );
      db.insertVideo(const Video(
        id: 'v1',
        title: 'Interstellar',
        description: '',
        durationSeconds: 10020,
      ));
      db.insertVideo(const Video(
        id: 'v2',
        title: 'Dune',
        description: '',
        durationSeconds: 9360,
      ));
    });
    tearDown(() => db.close());
    test('addFavorite + getFavoritesForUser', () {
      db.addFavorite('u1', 'v1');
      db.addFavorite('u1', 'v2');
      expect(db.getFavoritesForUser('u1').length, equals(2));
    });

    test('повторное добавление не создаёт дубликат', () {
      db.addFavorite('u1', 'v1');
      db.addFavorite('u1', 'v1');
      expect(db.getFavoritesForUser('u1').length, equals(1));
    });

    test('removeFavorite убирает видео из избранного', () {
      db.addFavorite('u1', 'v1');
      db.removeFavorite('u1', 'v1');
      expect(db.getFavoritesForUser('u1'), isEmpty);
    });
  });

  group('getAllData — агрегированный вывод', () {
    late StreamingDatabase db;
    setUp(() {
      db = _makeDb();
      db.insertRole(const Role(id: 'r1', name: 'Admin'));
      db.insertGenre(const Genre(id: 'g1', name: 'Comedy'));
      db.insertUser(
        const User(
            id: 'u1', name: 'Test', email: 't@t.com', roleId: 'r1'),
      );
      db.insertVideo(const Video(
        id: 'v1',
        title: 'Funny Movie',
        description: '',
        durationSeconds: 5400,
      ));
      db.insertSubscription(Subscription(
        id: 's1',
        userId: 'u1',
        status: 'active',
        endDate: DateTime.utc(2028, 1, 1),
      ));
    });
    tearDown(() => db.close());
    test('возвращает все 5 ключей', () {
      final data = db.getAllData();
      expect(data.keys,
          containsAll(['roles', 'users', 'genres', 'videos', 'subscriptions']));
    });

    test('каждый раздел содержит данные', () {
      final data = db.getAllData();
      expect(data['roles'], isNotEmpty);
      expect(data['users'], isNotEmpty);
      expect(data['genres'], isNotEmpty);
      expect(data['videos'], isNotEmpty);
      expect(data['subscriptions'], isNotEmpty);
    });
  });

  group('Нагрузочный тест — insertVideo', () {
    late StreamingDatabase db;
    const int n = 10000;
    setUp(() => db = _makeDb());
    tearDown(() => db.close());
    test('вставка $n видео выполняется менее чем за 5 секунд', () {
      final sw = Stopwatch()..start();
      for (var i = 0; i < n; i++) {
        db.insertVideo(Video(
          id: 'v$i',
          title: 'Video #$i',
          description: 'Auto-generated video number $i',
          durationSeconds: 60 + i,
        ));
      }
      sw.stop();
      final ms = sw.elapsedMilliseconds;
      print('\n  ⏱ $n вставок выполнено за ${ms} мс');
      expect(db.getAllVideos().length, equals(n));
      expect(sw.elapsed, lessThan(const Duration(seconds: 5)));
    });

    test('чтение $n видео выполняется менее чем за 2 секунды', () {
      for (var i = 0; i < n; i++) {
        db.insertVideo(Video(
          id: 'v$i',
          title: 'Video #$i',
          description: '',
          durationSeconds: 120,
        ));
      }
      final sw = Stopwatch()..start();
      final videos = db.getAllVideos();
      sw.stop();
      final ms = sw.elapsedMilliseconds;
      print('\n  ⏱ чтение $n записей за ${ms} мс');
      expect(videos.length, equals(n));
      expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
    });
  });
}
