import 'dart:io';

import '../data/database.dart';
import '../domain/genre.dart';
import '../domain/role.dart';
import '../domain/subscription.dart';
import '../domain/user.dart';
import '../domain/video.dart';
import 'input_helper.dart';

void runMenu(StreamingDatabase db) {
  while (true) {
    stdout.writeln('''
╔══════════════════════════════════════╗
║      STREAMING SERVICE — МЕНЮ        ║
╠══════════════════════════════════════╣
║  РОЛИ                                ║
║   1  — список ролей                  ║
║   2  — добавить роль                 ║
║   3  — изменить роль                 ║
║   4  — удалить роль                  ║
╠══════════════════════════════════════╣
║  ПОЛЬЗОВАТЕЛИ                        ║
║   5  — список пользователей          ║
║   6  — добавить пользователя         ║
║   7  — изменить пользователя         ║
║   8  — удалить пользователя          ║
╠══════════════════════════════════════╣
║  ЖАНРЫ                               ║
║   9  — список жанров                 ║
║   10 — добавить жанр                 ║
║   11 — изменить жанр                 ║
║   12 — удалить жанр                  ║
╠══════════════════════════════════════╣
║  ВИДЕО                               ║
║   13 — список видео                  ║
║   14 — добавить видео                ║
║   15 — изменить видео                ║
║   16 — удалить видео                 ║
║   17 — назначить жанр видео          ║
║   18 — снять жанр с видео            ║
╠══════════════════════════════════════╣
║  ПОДПИСКИ                            ║
║   19 — список подписок               ║
║   20 — добавить подписку             ║
║   21 — изменить подписку             ║
║   22 — удалить подписку              ║
╠══════════════════════════════════════╣
║  ИЗБРАННОЕ                           ║
║   23 — избранное пользователя        ║
║   24 — добавить в избранное          ║
║   25 — убрать из избранного          ║
╠══════════════════════════════════════╣
║   26 — ПОКАЗАТЬ ВСЁ ИЗ БД            ║
║    0 — выход                         ║
╚══════════════════════════════════════╝''');

    final choice = readLine('Выберите пункт: ');
    stdout.writeln();

    switch (choice) {
      case '1':
        _listRoles(db);
      case '2':
        _addRole(db);
      case '3':
        _editRole(db);
      case '4':
        _deleteRole(db);
      case '5':
        _listUsers(db);
      case '6':
        _addUser(db);
      case '7':
        _editUser(db);
      case '8':
        _deleteUser(db);
      case '9':
        _listGenres(db);
      case '10':
        _addGenre(db);
      case '11':
        _editGenre(db);
      case '12':
        _deleteGenre(db);
      case '13':
        _listVideos(db);
      case '14':
        _addVideo(db);
      case '15':
        _editVideo(db);
      case '16':
        _deleteVideo(db);
      case '17':
        _assignGenreToVideo(db);
      case '18':
        _removeGenreFromVideo(db);
      case '19':
        _listSubscriptions(db);
      case '20':
        _addSubscription(db);
      case '21':
        _editSubscription(db);
      case '22':
        _deleteSubscription(db);
      case '23':
        _listFavorites(db);
      case '24':
        _addFavorite(db);
      case '25':
        _removeFavorite(db);
      case '26':
        _showAll(db);
      case '0':
        stdout.writeln('До свидания!');
        return;
      default:
        stdout.writeln('Неизвестная команда. Попробуйте ещё раз.');
    }
    stdout.writeln();
  }
}

// РОЛИ
void _listRoles(StreamingDatabase db) {
  final list = db.getAllRoles();
  if (list.isEmpty) {
    stdout.writeln('Ролей нет.');
    return;
  }
  stdout.writeln('Роли ');
  for (final r in list) {
    stdout.writeln('  id: ${r.id} | ${r.name}');
  }
}

void _addRole(StreamingDatabase db) {
  final id = readRequired('id роли: ');
  final name = readRequired('название роли: ');
  db.insertRole(Role(id: id, name: name));
  stdout.writeln('Роль сохранена.');
}

void _editRole(StreamingDatabase db) {
  _listRoles(db);
  final id = readRequired('id роли для изменения: ');
  final existing = db.getRoleById(id);
  if (existing == null) {
    stdout.writeln('Роль не найдена.');
    return;
  }
  final name = readRequired('новое название (было: ${existing.name}): ');
  db.updateRole(Role(id: id, name: name));
  stdout.writeln('Роль обновлена.');
}

void _deleteRole(StreamingDatabase db) {
  _listRoles(db);
  final id = readRequired('id роли для удаления: ');
  db.deleteRole(id);
  stdout.writeln('Роль удалена (если была в базе).');
}

// ПОЛЬЗОВАТЕЛИ
void _listUsers(StreamingDatabase db) {
  final list = db.getAllUsers();
  if (list.isEmpty) {
    stdout.writeln('Пользователей нет.');
    return;
  }
  stdout.writeln('Пользователи');
  for (final u in list) {
    stdout.writeln('  id: ${u.id} | ${u.name} | ${u.email} | роль: ${u.roleId}');
  }
}

void _addUser(StreamingDatabase db) {
  stdout.writeln('Доступные роли:');
  _listRoles(db);
  final id = readRequired('id пользователя: ');
  final name = readRequired('имя: ');
  final email = readRequired('email: ');
  final roleId = readRequired('id роли: ');
  db.insertUser(User(id: id, name: name, email: email, roleId: roleId));
  stdout.writeln('Пользователь сохранён.');
}

void _editUser(StreamingDatabase db) {
  _listUsers(db);
  final id = readRequired('id пользователя для изменения: ');
  final existing = db.getUserById(id);
  if (existing == null) {
    stdout.writeln('Пользователь не найден.');
    return;
  }
  stdout.writeln('Доступные роли:');
  _listRoles(db);
  final name = readRequired('новое имя (было: ${existing.name}): ');
  final email = readRequired('новый email (было: ${existing.email}): ');
  final roleId = readRequired('новый id роли (было: ${existing.roleId}): ');
  db.updateUser(User(id: id, name: name, email: email, roleId: roleId));
  stdout.writeln('Пользователь обновлён.');
}

void _deleteUser(StreamingDatabase db) {
  _listUsers(db);
  final id = readRequired('id пользователя для удаления: ');
  db.deleteUser(id);
  stdout.writeln('Пользователь удалён (если был в базе).');
}

// ЖАНРЫ
void _listGenres(StreamingDatabase db) {
  final list = db.getAllGenres();
  if (list.isEmpty) {
    stdout.writeln('Жанров нет.');
    return;
  }
  stdout.writeln('Жанры');
  for (final g in list) {
    stdout.writeln('  id: ${g.id} | ${g.name}');
  }
}

void _addGenre(StreamingDatabase db) {
  final id = readRequired('id жанра: ');
  final name = readRequired('название жанра: ');
  db.insertGenre(Genre(id: id, name: name));
  stdout.writeln('Жанр сохранён.');
}

void _editGenre(StreamingDatabase db) {
  _listGenres(db);
  final id = readRequired('id жанра для изменения: ');
  final existing = db.getGenreById(id);
  if (existing == null) {
    stdout.writeln('Жанр не найден.');
    return;
  }
  final name = readRequired('новое название (было: ${existing.name}): ');
  db.updateGenre(Genre(id: id, name: name));
  stdout.writeln('✓ Жанр обновлён.');
}

void _deleteGenre(StreamingDatabase db) {
  _listGenres(db);
  final id = readRequired('id жанра для удаления: ');
  db.deleteGenre(id);
  stdout.writeln('✓ Жанр удалён (если был в базе).');
}

// ВИДЕО
void _listVideos(StreamingDatabase db) {
  final list = db.getAllVideos();
  if (list.isEmpty) {
    stdout.writeln('Видео нет.');
    return;
  }
  stdout.writeln('Видео');
  for (final v in list) {
    final genres = db.getGenresForVideo(v.id).map((g) => g.name).join(', ');
    stdout.writeln(
      '  id: ${v.id} | ${v.title} | ${v.durationFormatted}'
      '${genres.isNotEmpty ? " | жанры: $genres" : ""}',
    );
  }
}

void _addVideo(StreamingDatabase db) {
  final id = readRequired('id видео: ');
  final title = readRequired('название: ');
  final description = readLine('описание (можно пропустить): ');
  final duration = readPositiveInt('длительность в секундах (> 0): ');
  db.insertVideo(Video(
    id: id,
    title: title,
    description: description,
    durationSeconds: duration,
  ));
  stdout.writeln('✓ Видео сохранено.');
}

void _editVideo(StreamingDatabase db) {
  _listVideos(db);
  final id = readRequired('id видео для изменения: ');
  final existing = db.getVideoById(id);
  if (existing == null) {
    stdout.writeln('Видео не найдено.');
    return;
  }
  final title = readRequired('новое название (было: ${existing.title}): ');
  final description = readLine('новое описание (было: ${existing.description}): ');
  final duration = readPositiveInt(
    'новая длительность в секундах (было: ${existing.durationSeconds}): ',
  );
  db.updateVideo(Video(
    id: id,
    title: title,
    description: description,
    durationSeconds: duration,
  ));
  stdout.writeln('Видео обновлено.');
}

void _deleteVideo(StreamingDatabase db) {
  _listVideos(db);
  final id = readRequired('id видео для удаления: ');
  db.deleteVideo(id);
  stdout.writeln('Видео удалено (если было в базе).');
}

void _assignGenreToVideo(StreamingDatabase db) {
  _listVideos(db);
  _listGenres(db);
  final videoId = readRequired('id видео: ');
  final genreId = readRequired('id жанра: ');
  db.assignGenreToVideo(videoId, genreId);
  stdout.writeln('Жанр назначен.');
}

void _removeGenreFromVideo(StreamingDatabase db) {
  _listVideos(db);
  _listGenres(db);
  final videoId = readRequired('id видео: ');
  final genreId = readRequired('id жанра для снятия: ');
  db.removeGenreFromVideo(videoId, genreId);
  stdout.writeln('Жанр снят.');
}

// ПОДПИСКИ
void _listSubscriptions(StreamingDatabase db) {
  final list = db.getAllSubscriptions();
  if (list.isEmpty) {
    stdout.writeln('Подписок нет.');
    return;
  }
  stdout.writeln('Подписки');
  for (final s in list) {
    stdout.writeln(
      '  id: ${s.id} | пользователь: ${s.userId} | статус: ${s.status} | до: ${s.endDate.toLocal()}',
    );
  }
}

void _addSubscription(StreamingDatabase db) {
  stdout.writeln('Доступные пользователи:');
  _listUsers(db);
  final id = readRequired('id подписки: ');
  final userId = readRequired('id пользователя: ');
  final status = readOption(
    'статус (active | trial | expired): ',
    ['active', 'trial', 'expired'],
  );
  final endDate = readDateTime(
    'дата окончания (например 2027-01-01 или 2027-01-01T00:00:00): ',
  );
  db.insertSubscription(Subscription(
    id: id,
    userId: userId,
    status: status,
    endDate: endDate,
  ));
  stdout.writeln('Подписка сохранена.');
}

void _editSubscription(StreamingDatabase db) {
  _listSubscriptions(db);
  final id = readRequired('id подписки для изменения: ');
  final existing = db.getSubscriptionById(id);
  if (existing == null) {
    stdout.writeln('Подписка не найдена.');
    return;
  }
  final userId = readRequired('новый id пользователя (было: ${existing.userId}): ');
  final status = readOption(
    'новый статус (active | trial | expired): ',
    ['active', 'trial', 'expired'],
  );
  final endDate = readDateTime(
    'новая дата окончания (было: ${existing.endDate}): ',
  );
  db.updateSubscription(Subscription(
    id: id,
    userId: userId,
    status: status,
    endDate: endDate,
  ));
  stdout.writeln('Подписка обновлена.');
}

void _deleteSubscription(StreamingDatabase db) {
  _listSubscriptions(db);
  final id = readRequired('id подписки для удаления: ');
  db.deleteSubscription(id);
  stdout.writeln('Подписка удалена (если была в базе).');
}

// ИЗБРАННЫЕ
void _listFavorites(StreamingDatabase db) {
  final userId = readRequired('id пользователя: ');
  final list = db.getFavoritesForUser(userId);
  if (list.isEmpty) {
    stdout.writeln('Избранного нет.');
    return;
  }
  stdout.writeln('Избранное пользователя $userId');
  for (final v in list) {
    stdout.writeln('  id: ${v.id} | ${v.title} | ${v.durationFormatted}');
  }
}

void _addFavorite(StreamingDatabase db) {
  _listUsers(db);
  _listVideos(db);
  final userId = readRequired('id пользователя: ');
  final videoId = readRequired('id видео: ');
  db.addFavorite(userId, videoId);
  stdout.writeln('Добавлено в избранное.');
}

void _removeFavorite(StreamingDatabase db) {
  final userId = readRequired('id пользователя: ');
  final videoId = readRequired('id видео для удаления из избранного: ');
  db.removeFavorite(userId, videoId);
  stdout.writeln('Убрано из избранного.');
}

// ПОКАЗБД
void _showAll(StreamingDatabase db) {
  stdout.writeln('          ВСЁ ИЗ БАЗЫ ДАННЫХ           ');
  stdout.writeln('\n[ РОЛИ ]');
  _listRoles(db);
  stdout.writeln('\n[ ПОЛЬЗОВАТЕЛИ ]');
  _listUsers(db);
  stdout.writeln('\n[ ЖАНРЫ ]');
  _listGenres(db);
  stdout.writeln('\n[ ВИДЕО ]');
  _listVideos(db);
  stdout.writeln('\n[ ПОДПИСКИ ]');
  _listSubscriptions(db);
}
