import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'local_database.g.dart';

/// Generic typed envelope for every domain aggregate stored locally.
/// The JSON payload keeps domain entities independent from the SQL schema;
/// indexed columns are reserved for filtering and sync metadata.
class LocalRecords extends Table {
  TextColumn get entityType => text()();
  TextColumn get id => text()();
  TextColumn get parentId => text().nullable()();
  TextColumn get payload => text()();
  IntColumn get updatedAt => integer()();
  TextColumn get syncState =>
      text().withDefault(const Constant('pending'))();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {entityType, id};
}

@DriftDatabase(tables: [LocalRecords])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(QueryExecutor executor) : super(executor);

  factory LocalDatabase.open() {
    return LocalDatabase(LazyDatabase(() async {
      final directory = await getApplicationSupportDirectory();
      await directory.create(recursive: true);
      final file = File(p.join(directory.path, 'startpath.sqlite'));
      return NativeDatabase.createInBackground(file);
    }));
  }

  /// In-memory executor used by repository tests.
  factory LocalDatabase.forTesting() =>
      LocalDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          // Future schema changes must be added here; existing records are
          // preserved by Drift's versioned migration mechanism.
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          await customStatement('PRAGMA journal_mode = WAL');
          await customStatement('PRAGMA synchronous = NORMAL');
        },
      );

  Future<void> putRecord({
    required String type,
    required String id,
    required String payload,
    String? parentId,
  }) async {
    await into(localRecords).insertOnConflictUpdate(
      LocalRecordsCompanion.insert(
        entityType: type,
        id: id,
        parentId: Value(parentId),
        payload: payload,
        updatedAt: DateTime.now().toUtc().millisecondsSinceEpoch,
        syncState: const Value('pending'),
        deletedAt: const Value(null),
      ),
    );
  }

  Future<void> removeRecord(String type, String id) async {
    // Keep a tombstone so a future cloud sync can propagate deletions.
    await (update(localRecords)
          ..where((r) => r.entityType.equals(type) & r.id.equals(id)))
        .write(LocalRecordsCompanion(
      deletedAt: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
      updatedAt: Value(DateTime.now().toUtc().millisecondsSinceEpoch),
      syncState: const Value('pending'),
    ));
  }

  Future<List<LocalRecord>> records(String type, {String? parentId}) {
    final query = select(localRecords)
      ..where((r) => r.entityType.equals(type) &
          r.deletedAt.isNull() &
          (parentId == null ? const Constant(true) : r.parentId.equals(parentId)));
    return query.get();
  }

  Stream<List<LocalRecord>> watchRecords(String type, {String? parentId}) {
    final query = select(localRecords)
      ..where((r) => r.entityType.equals(type) &
          r.deletedAt.isNull() &
          (parentId == null ? const Constant(true) : r.parentId.equals(parentId)));
    return query.watch();
  }

  Future<LocalRecord?> record(String type, String id) async {
    return (select(localRecords)
          ..where((r) =>
              r.entityType.equals(type) &
              r.id.equals(id) &
              r.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<void> validateIntegrity() async {
    // Check both the SQLite file and the exact schema used by repositories.
    // PRAGMA integrity_check alone can pass when the expected table is absent.
    final rows = await customSelect('PRAGMA integrity_check').get();
    final result = rows.isEmpty ? null : rows.first.data.values.first;
    if (result != 'ok') {
      throw StateError('SQLite integrity check failed: $result');
    }
    await customSelect(
      'SELECT entity_type, id, parent_id, payload, updated_at, sync_state, deleted_at '
      'FROM local_records LIMIT 0',
    ).get();
  }

  Future<void> checkpoint() async {
    await customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
  }

  Future<int> pendingSyncCount() async {
    final count = localRecords.id.count();
    final query = selectOnly(localRecords)
      ..addColumns([count])
      ..where(localRecords.syncState.equals('pending'));
    return (await query.getSingle()).read(count) ?? 0;
  }

  String _syncMetaId(String type, String id) => '$type:$id';

  Future<Map<String, dynamic>> syncAttemptMetadata(String type, String id) async {
    final row = await record('sync_meta', _syncMetaId(type, id));
    if (row == null) return const {};
    return jsonDecode(row.payload) as Map<String, dynamic>;
  }

  /// Persist retry metadata separately from the domain payload so a restart
  /// never loses the retry schedule or mutates the user's entity data.
  Future<DateTime> recordSyncFailure(
    String type,
    String id,
    Object error, {
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).toUtc();
    final previous = await syncAttemptMetadata(type, id);
    final attempts = (previous['attempts'] as int? ?? 0) + 1;
    final seconds = 1 << attempts.clamp(1, 12).toInt();
    final delay = Duration(seconds: seconds.clamp(2, 3600).toInt());
    final nextRetryAt = timestamp.add(delay);
    final metaId = _syncMetaId(type, id);
    await into(localRecords).insertOnConflictUpdate(
      LocalRecordsCompanion.insert(
        entityType: 'sync_meta',
        id: metaId,
        parentId: Value('$type:$id'),
        payload: jsonEncode({
          'entityType': type,
          'recordId': id,
          'attempts': attempts,
          'lastError': error.toString(),
          'lastAttemptAt': timestamp.toIso8601String(),
          'nextRetryAt': nextRetryAt.toIso8601String(),
        }),
        updatedAt: timestamp.millisecondsSinceEpoch,
        syncState: const Value('synced'),
        deletedAt: const Value(null),
      ),
    );
    return nextRetryAt;
  }

  Future<void> markRecordSynced(String type, String id) async {
    await transaction(() async {
      final row = await (select(localRecords)
            ..where((r) => r.entityType.equals(type) & r.id.equals(id)))
          .getSingleOrNull();
      if (row?.deletedAt != null) {
        await (delete(localRecords)
              ..where((r) => r.entityType.equals(type) & r.id.equals(id)))
            .go();
      } else {
        await (update(localRecords)
              ..where((r) => r.entityType.equals(type) & r.id.equals(id)))
            .write(const LocalRecordsCompanion(syncState: Value('synced')));
      }
      await (delete(localRecords)
            ..where((r) => r.entityType.equals('sync_meta') &
                r.id.equals(_syncMetaId(type, id))))
          .go();
    });
  }

  Future<List<LocalRecord>> pendingRecords({int limit = 100}) {
    return (select(localRecords)
          ..where((r) => r.syncState.equals('pending'))
          ..orderBy([(r) => OrderingTerm.asc(r.updatedAt)])
          ..limit(limit))
        .get();
  }

  Future<List<LocalRecord>> eligiblePendingRecords({
    DateTime? now,
    int limit = 100,
  }) async {
    final timestamp = (now ?? DateTime.now()).toUtc();
    final candidates = await pendingRecords(limit: limit);
    final eligible = <LocalRecord>[];
    for (final row in candidates) {
      final metadata = await syncAttemptMetadata(row.entityType, row.id);
      final retryAt = metadata['nextRetryAt'] as String?;
      if (retryAt == null || !DateTime.parse(retryAt).isAfter(timestamp)) {
        eligible.add(row);
      }
    }
    return eligible;
  }
}
