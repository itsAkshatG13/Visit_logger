import 'dart:typed_data';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../domain/visit.dart';
import '../domain/visit_repository.dart';
import 'package:sqflite/sqflite.dart';

typedef VisitRow = Map<String, Object?>;

Future<Database> openVisits(String path) => openDatabase(
  path,
  version: 1,
  onCreate: (db, _) => db.execute('''
CREATE TABLE visits (
 id INTEGER PRIMARY KEY, shop TEXT NOT NULL, outcome TEXT NOT NULL,
 note TEXT NOT NULL, time INTEGER NOT NULL, photo BLOB,
 synced INTEGER NOT NULL DEFAULT 0)
'''),
);

class StubEndpoint {
  final received = <int>{};
  Future<void> send(VisitRow visit) async {
    final networks = await Connectivity().checkConnectivity();
    if (!networks.any((n) => n != ConnectivityResult.none)) {
      throw StateError('Offline');
    }
    await Future<void>.delayed(const Duration(milliseconds: 350));
    received.add(visit['id'] as int);
  }
}

class SyncQueue {
  SyncQueue(this.db, this.send);
  final Database db;
  final Future<void> Function(VisitRow) send;

  Future<void> flush() async {
    final ids = await db.query('visits', columns: ['id'], where: 'synced=0');
    for (final row in ids) {
      final args = [row['id']];
      final visit = (await db.query(
        'visits',
        where: 'id=?',
        whereArgs: args,
      )).single;
      try {
        await send(visit).timeout(const Duration(seconds: 10));
      } catch (_) {
        continue;
      }
      await db.update('visits', {'synced': 1}, where: 'id=?', whereArgs: args);
    }
  }
}

class SqliteVisitRepository implements VisitRepository {
  SqliteVisitRepository(this.db, Future<void> Function(VisitRow) send)
    : queue = SyncQueue(db, send);
  final Database db;
  final SyncQueue queue;

  @override
  Future<void> save(Visit visit) async {
    await db.insert('visits', {
      'shop': visit.shop,
      'outcome': visit.outcome,
      'note': visit.note,
      'time': visit.time.millisecondsSinceEpoch,
      'photo': visit.photo,
    });
  }

  @override
  Future<List<Visit>> forDay(DateTime day) async {
    final rows = await db.query(
      'visits',
      where: 'time>=? AND time<?',
      whereArgs: [
        DateTime(day.year, day.month, day.day).millisecondsSinceEpoch,
        DateTime(day.year, day.month, day.day + 1).millisecondsSinceEpoch,
      ],
      orderBy: 'time DESC, id DESC',
    );
    return [
      for (final row in rows)
        Visit(
          shop: row['shop'] as String,
          outcome: row['outcome'] as String,
          note: row['note'] as String,
          time: DateTime.fromMillisecondsSinceEpoch(row['time'] as int),
          photo: row['photo'] as Uint8List?,
          synced: row['synced'] == 1,
        ),
    ];
  }

  @override
  Future<void> syncPending() => queue.flush();
}
