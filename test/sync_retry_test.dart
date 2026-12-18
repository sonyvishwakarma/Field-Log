import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:field_log/data/sync_client.dart';
import 'package:field_log/data/visit_db.dart';
import 'package:field_log/data/visit_repository.dart';
import 'package:field_log/models/shop_visit.dart';

void main() {
  test(
    'offline save, failed sync, retry, synced and duplicate UUID idempotency',
    () async {
      final raw = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 3,
          onCreate: (db, _) async {
            await db.execute(
              'CREATE TABLE visits (id TEXT PRIMARY KEY, shop_name TEXT NOT NULL, outcome TEXT NOT NULL, note TEXT, visited_at TEXT NOT NULL, sync_status TEXT NOT NULL, retry_count INTEGER NOT NULL DEFAULT 0, last_error TEXT, photo_path TEXT)',
            );
          },
        ),
      );
      final db = VisitDb(database: raw);
      final client = FakeSyncClient(latency: Duration.zero)
        ..simulateFailure = true;
      final repo = VisitRepository(db, client);
      final v = await repo.saveLocalFirst(
        shopName: 'Corner Shop',
        outcome: VisitOutcome.sale,
      );
      expect(v.syncStatus, SyncStatus.pending);
      expect(v.id, isNotEmpty);
      await repo.syncPending();
      var stored = (await repo.getVisits()).single;
      expect(stored.syncStatus, SyncStatus.failed);
      expect(stored.retryCount, 1);
      expect(stored.lastError, isNotNull);
      client.simulateFailure = false;
      await repo.retryVisit(v.id);
      stored = (await repo.getVisits()).single;
      expect(stored.syncStatus, SyncStatus.synced);
      expect(stored.retryCount, 1);
      await repo.retryVisit(v.id);
      expect(client.acceptedIds, {v.id});
      expect((await repo.getVisits()).length, 1);
      await raw.close();
    },
  );

  test(
    'Sync Now retries every failed shop and leaves synced shops unchanged',
    () async {
      final raw = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 3,
          onCreate: (db, _) async {
            await db.execute(
              'CREATE TABLE visits (id TEXT PRIMARY KEY, shop_name TEXT NOT NULL, outcome TEXT NOT NULL, note TEXT, visited_at TEXT NOT NULL, sync_status TEXT NOT NULL, retry_count INTEGER NOT NULL DEFAULT 0, last_error TEXT, photo_path TEXT)',
            );
          },
        ),
      );
      final db = VisitDb(database: raw);
      final client = FakeSyncClient(latency: Duration.zero)
        ..simulateFailure = true;
      final repo = VisitRepository(db, client);
      final shops = <ShopVisit>[];
      for (final name in ['North Shop', 'Market Shop', 'Corner Shop']) {
        shops.add(
          await repo.saveLocalFirst(shopName: name, outcome: VisitOutcome.sale),
        );
      }
      await repo.syncPending();
      expect((await repo.getVisits()).map((v) => v.syncStatus).toSet(), {
        SyncStatus.failed,
      });
      expect((await repo.getVisits()).map((v) => v.retryCount).toSet(), {1});

      client.simulateFailure = false;
      await repo.syncPending(); // Same operation used by Sync Now.
      final stored = await repo.getVisits();
      expect(stored.map((v) => v.syncStatus).toSet(), {SyncStatus.synced});
      expect(stored.map((v) => v.retryCount).toSet(), {1});
      expect(client.acceptedIds, {for (final shop in shops) shop.id});
      await repo.syncPending();
      expect(client.acceptedIds.length, 3); // Synced shops aren't sent again.
      await raw.close();
    },
  );
}
