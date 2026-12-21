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

  Future<int> pendingSyncCount() async {
    final count = localRecords.id.count();
    final query = selectOnly(localRecords)
      ..addColumns([count])
      ..where(localRecords.syncState.equals('pending'));
    return (await query.getSingle()).read(count) ?? 0;
  }

  Future<void> markRecordSynced(String type, String id) async {
    await (update(localRecords)
          ..where((r) => r.entityType.equals(type) & r.id.equals(id)))
        .write(const LocalRecordsCompanion(syncState: Value('synced')));
  }

  Future<List<LocalRecord>> pendingRecords({int limit = 100}) {
    return (select(localRecords)
          ..where((r) => r.syncState.equals('pending'))
          ..orderBy([(r) => OrderingTerm.asc(r.updatedAt)])
          ..limit(limit))
        .get();
  }
}
