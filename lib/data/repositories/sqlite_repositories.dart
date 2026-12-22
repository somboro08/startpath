import 'dart:async';

import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../db/app_database.dart';
import 'repository_interfaces.dart';

/// SQLite-backed initiative repository (offline-first).
class SqliteInitiativeRepository implements InitiativeRepository {
  SqliteInitiativeRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Initiative>> watchAll(String projectId) {
    return _db.watchInitiatives(projectId).map(
      (rows) => rows.map(_rowToInitiative).toList(),
    );
  }

  @override
  Future<List<Initiative>> listAll(String projectId) async {
    final rows = await _db.listInitiatives(projectId);
    return rows.map(_rowToInitiative).toList();
  }

  @override
  Future<Initiative?> getById(String id) async {
    final row = await _db.getInitiative(id);
    return row == null ? null : _rowToInitiative(row);
  }

  @override
  Future<void> save(Initiative initiative) async {
    await _db.saveInitiative(_initiativeToCompanion(initiative));
  }

  @override
  Future<void> delete(String id) async {
    await _db.deleteInitiative(id);
  }

  Initiative _rowToInitiative(dynamic row) {
    return Initiative(
      id: row.id as String,
      projectId: row.projectId as String,
      title: row.title as String,
      description: row.description as String? ?? '',
      status: InitiativeStatus.values.firstWhere(
        (e) => e.name == (row.status as String? ?? 'prepare'),
        orElse: () => InitiativeStatus.prepare,
      ),
      needIds: _decodeList(row.needIds as String?),
      contactIds: _decodeList(row.contactIds as String?),
      proofNote: row.proofNote as String?,
      bilan: row.bilan as String?,
      createdAt: DateTime.tryParse(row.createdAt as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(row.updatedAt as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> _initiativeToCompanion(Initiative i) {
    return {
      'id': i.id,
      'projectId': i.projectId,
      'title': i.title,
      'description': i.description,
      'status': i.status.name,
      'needIds': _encodeList(i.needIds),
      'contactIds': _encodeList(i.contactIds),
      'proofNote': i.proofNote,
      'bilan': i.bilan,
      'createdAt': i.createdAt.toIso8601String(),
      'updatedAt': i.updatedAt.toIso8601String(),
    };
  }

  List<String> _decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      return raw.split(',').where((s) => s.isNotEmpty).toList();
    } catch (_) {
      return [];
    }
  }

  String _encodeList(List<String> list) => list.join(',');
}
