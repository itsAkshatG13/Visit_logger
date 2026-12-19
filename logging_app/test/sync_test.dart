import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging_app/data/sqlite_visit_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  late Directory dir;
  late String path;
  late Database db;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp();
    path = '${dir.path}/visits.db';
    db = await openVisits(path);
    await db.insert('visits', {
      'shop': 'Corner',
      'outcome': 'Closed',
      'note': 'Return tomorrow',
      'photo': Uint8List.fromList([1, 2]),
      'time': 1,
    });
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });
  test('acknowledged visits are skipped on subsequent sync', () async {
    final sent = <VisitRow>[];
    final queue = SyncQueue(db, (visit) async {
      sent.add(visit);
    });
    await queue.flush();
    await queue.flush();
    expect(sent, hasLength(1));
    expect((await db.query('visits')).single['synced'], 1);
  });
  test(
    'failed upload retains photo and retries after reopening database',
    () async {
      await SyncQueue(
        db,
        (_) async => throw const SocketException('Offline'),
      ).flush();
      await db.close();
      db = await openVisits(path);
      final pending = (await db.query('visits')).single;
      expect(pending['synced'], 0);
      expect(pending['photo'], [1, 2]);
      final sent = <VisitRow>[];
      await SyncQueue(db, (visit) async {
        sent.add(visit);
      }).flush();
      expect(sent.single, pending);
      expect((await db.query('visits')).single['synced'], 1);
    },
  );
}
