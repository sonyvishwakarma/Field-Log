enum SyncStatus { pending, syncing, synced, failed }

enum VisitOutcome { sale, followUp, noAnswer, notInterested }

class ShopVisit {
  const ShopVisit({
    required this.id,
    required this.shopName,
    required this.outcome,
    this.note,
    required this.visitedAt,
    required this.syncStatus,
    this.retryCount = 0,
    this.lastError,
    this.photoPath,
  });

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String? note;
  final DateTime visitedAt;
  final SyncStatus syncStatus;
  final int retryCount;
  final String? lastError;
  final String? photoPath;

  Map<String, Object?> toMap() => {
    'id': id,
    'shop_name': shopName,
    'outcome': outcome.name,
    'note': note,
    'visited_at': visitedAt.toIso8601String(),
    'sync_status': syncStatus.name,
    'retry_count': retryCount,
    'last_error': lastError,
    'photo_path': photoPath,
  };

  factory ShopVisit.fromMap(Map<String, Object?> map) => ShopVisit(
    id: map['id']! as String,
    shopName: map['shop_name']! as String,
    outcome: VisitOutcome.values.byName(map['outcome']! as String),
    note: map['note'] as String?,
    visitedAt: DateTime.parse(map['visited_at']! as String),
    syncStatus: SyncStatus.values.byName(map['sync_status']! as String),
    retryCount: (map['retry_count'] as int?) ?? 0,
    lastError: map['last_error'] as String?,
    photoPath: map['photo_path'] as String?,
  );
}
