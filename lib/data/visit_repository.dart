import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../models/shop_visit.dart';
import 'sync_client.dart';
import 'visit_db.dart';

class VisitRepository {
  VisitRepository(this.db, this.client);
  final VisitDb db;
  final FakeSyncClient client;
  final _uuid = const Uuid();
  Future<void> recoverStuckSyncing() => db.recoverStuckSyncing();
  Future<List<ShopVisit>> getVisits() async =>
      (await db.all()).map(ShopVisit.fromMap).toList();
  Future<ShopVisit> saveLocalFirst({
    required String shopName,
    required VisitOutcome outcome,
    String? note,
    String? id,
    String? photoPath,
  }) async {
    final visitId = id ?? _uuid.v4();
    final savedPhotoPath = photoPath == null
        ? null
        : await _persistPhoto(visitId, photoPath);
    final v = ShopVisit(
      id: visitId,
      shopName: shopName.trim(),
      outcome: outcome,
      note: note?.trim().isEmpty == true ? null : note?.trim(),
      visitedAt: DateTime.now(),
      syncStatus: SyncStatus.pending,
      photoPath: savedPhotoPath,
    );
    await db.insert(v.toMap());
    return ShopVisit.fromMap((await db.byId(v.id))!);
  }

  Future<String> _persistPhoto(String visitId, String sourcePath) async {
    final documents = await getApplicationDocumentsDirectory();
    final photoDirectory = Directory(p.join(documents.path, 'visit_photos'));
    await photoDirectory.create(recursive: true);
    final extension = p.extension(sourcePath).isEmpty
        ? '.jpg'
        : p.extension(sourcePath);
    final destination = p.join(photoDirectory.path, '$visitId$extension');
    await File(sourcePath).copy(destination);
    return destination;
  }

  Future<void> syncPending() async {
    for (final visit in await getVisits()) {
      if (visit.syncStatus == SyncStatus.pending ||
          visit.syncStatus == SyncStatus.failed) {
        await _sync(visit);
      }
    }
  }

  Future<void> retryVisit(String id) async {
    final m = await db.byId(id);
    if (m != null) await _sync(ShopVisit.fromMap(m));
  }

  Future<void> _sync(ShopVisit v) async {
    await db.status(v.id, 'syncing', retryCount: v.retryCount, lastError: null);
    try {
      await client.send(v.id, v);
      await db.status(
        v.id,
        'synced',
        retryCount: v.retryCount,
        lastError: null,
      );
    } catch (e) {
      await db.status(
        v.id,
        'failed',
        retryCount: v.retryCount + 1,
        lastError: e.toString(),
      );
    }
  }
}
