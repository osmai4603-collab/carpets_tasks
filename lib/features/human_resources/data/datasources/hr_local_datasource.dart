import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/errors/exception.dart';
import 'package:carpets_tasks/core/tables/workers_table.dart';
import 'package:carpets_tasks/core/tables/transporters_table.dart';
import 'package:carpets_tasks/core/tables/mosques_table.dart';
import 'package:carpets_tasks/core/tables/mosque_personnel_table.dart';
import 'package:carpets_tasks/core/tables/mission_tasks_table.dart';
import 'package:carpets_tasks/features/human_resources/data/models/worker_model.dart';
import 'package:carpets_tasks/features/human_resources/data/models/transporter_model.dart';
import 'package:carpets_tasks/features/human_resources/data/models/mosque_model.dart';
import 'package:carpets_tasks/features/human_resources/data/models/mosque_personnel_model.dart';

abstract class HrLocalDataSource {
  // Workers
  Future<List<WorkerModel>> getWorkers();
  Future<int> addWorker(WorkerModel worker);
  Future<void> updateWorker(WorkerModel worker);
  Future<void> deleteWorker(int id);

  // Transporters
  Future<List<TransporterModel>> getTransporters();
  Future<int> addTransporter(TransporterModel transporter);
  Future<void> updateTransporter(TransporterModel transporter);
  Future<void> deleteTransporter(int id);

  // Mosques
  Future<List<MosqueModel>> getMosques();
  Future<int> addMosque(MosqueModel mosque);
  Future<void> updateMosque(MosqueModel mosque);
  Future<void> deleteMosque(int id);
  Future<List<MosquePersonnelModel>> getMosquePersonnel(int mosqueId);
  Future<int> saveMosqueWithPersonnel(
    MosqueModel mosque,
    List<MosquePersonnelModel> personnel,
  );
}

class HrLocalDataSourceImpl implements HrLocalDataSource {
  final SqliteService _sqliteService;

  HrLocalDataSourceImpl(this._sqliteService);

  @override
  Future<List<WorkerModel>> getWorkers() async {
    try {
      final results = await _sqliteService.query(
        table: WorkersTable().tableName,
        orderBy: 'created_at DESC',
      );
      return results.map((row) => WorkerModel.fromMap(row)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get workers: $e');
    }
  }

  @override
  Future<int> addWorker(WorkerModel worker) async {
    try {
      final data = worker.toMap();
      data.remove('id');
      data['created_at'] = DateTime.now().toLocal().toString();
      data['updated_at'] = DateTime.now().toLocal().toString();
      data['is_deleted'] = 0;
      return await _sqliteService.insert(
        table: WorkersTable().tableName,
        data: data,
      );
    } catch (e) {
      throw DatabaseException('Failed to add worker: $e');
    }
  }

  @override
  Future<void> updateWorker(WorkerModel worker) async {
    try {
      if (worker.id == null) {
        throw const DatabaseException('Worker ID cannot be null for update');
      }
      final data = worker.toMap();
      data.remove('id');
      data['updated_at'] = DateTime.now().toLocal().toString();
      await _sqliteService.update(
        table: WorkersTable().tableName,
        data: data,
        where: {'id': worker.id},
      );
    } catch (e) {
      throw DatabaseException('Failed to update worker: $e');
    }
  }

  @override
  Future<void> deleteWorker(int id) async {
    try {
      await _sqliteService.update(
        table: WorkersTable().tableName,
        data: {
          'is_deleted': 1,
          'updated_at': DateTime.now().toLocal().toString(),
        },
        where: {'id': id},
      );
    } catch (e) {
      throw DatabaseException('Failed to delete worker: $e');
    }
  }

  @override
  Future<List<TransporterModel>> getTransporters() async {
    try {
      final results = await _sqliteService.query(
        table: TransportersTable().tableName,
        orderBy: 'created_at DESC',
      );
      return results.map((row) => TransporterModel.fromMap(row)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get transporters: $e');
    }
  }

  @override
  Future<int> addTransporter(TransporterModel transporter) async {
    try {
      final data = transporter.toMap();
      data.remove('id');
      data['created_at'] = DateTime.now().toLocal().toString();
      data['updated_at'] = DateTime.now().toLocal().toString();
      data['is_deleted'] = 0;
      return await _sqliteService.insert(
        table: TransportersTable().tableName,
        data: data,
      );
    } catch (e) {
      throw DatabaseException('Failed to add transporter: $e');
    }
  }

  @override
  Future<void> updateTransporter(TransporterModel transporter) async {
    try {
      if (transporter.id == null) {
        throw const DatabaseException(
          'Transporter ID cannot be null for update',
        );
      }
      final data = transporter.toMap();
      data.remove('id');
      data['updated_at'] = DateTime.now().toLocal().toString();
      await _sqliteService.update(
        table: TransportersTable().tableName,
        data: data,
        where: {'id': transporter.id},
      );
    } catch (e) {
      throw DatabaseException('Failed to update transporter: $e');
    }
  }

  @override
  Future<void> deleteTransporter(int id) async {
    try {
      await _sqliteService.update(
        table: TransportersTable().tableName,
        data: {
          'is_deleted': 1,
          'updated_at': DateTime.now().toLocal().toString(),
        },
        where: {'id': id},
      );
    } catch (e) {
      throw DatabaseException('Failed to delete transporter: $e');
    }
  }

  @override
  Future<List<MosqueModel>> getMosques() async {
    try {
      final results = await _sqliteService.query(
        table: MosquesTable().tableName,
        orderBy: 'created_at DESC',
      );
      return results.map((row) => MosqueModel.fromMap(row)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get mosques: $e');
    }
  }

  @override
  Future<int> addMosque(MosqueModel mosque) async {
    try {
      final data = mosque.toMap();
      data.remove('id');
      data['created_at'] = DateTime.now().toLocal().toString();
      data['updated_at'] = DateTime.now().toLocal().toString();
      data['is_deleted'] = 0;
      return await _sqliteService.insert(
        table: MosquesTable().tableName,
        data: data,
      );
    } catch (e) {
      throw DatabaseException('Failed to add mosque: $e');
    }
  }

  @override
  Future<void> updateMosque(MosqueModel mosque) async {
    try {
      if (mosque.id == null) {
        throw const DatabaseException('Mosque ID cannot be null for update');
      }
      final data = mosque.toMap();
      data.remove('id');
      data['updated_at'] = DateTime.now().toLocal().toString();
      await _sqliteService.update(
        table: MosquesTable().tableName,
        data: data,
        where: {'id': mosque.id},
      );
    } catch (e) {
      throw DatabaseException('Failed to update mosque: $e');
    }
  }

  @override
  Future<void> deleteMosque(int id) async {
    try {
      final linkedTasks = await _sqliteService.query(
        table: MissionTasksTable().tableName,
        where: {MissionTasksTable().mosqueId: id},
        includeDeleted: true,
      );
      if (linkedTasks.isNotEmpty) {
        throw const DatabaseException(
          'Cannot delete a mosque linked to mission tasks',
        );
      }
      await _sqliteService.update(
        table: MosquesTable().tableName,
        data: {
          'is_deleted': 1,
          'updated_at': DateTime.now().toLocal().toString(),
        },
        where: {'id': id},
      );
    } catch (e) {
      throw DatabaseException('Failed to delete mosque: $e');
    }
  }

  @override
  Future<List<MosquePersonnelModel>> getMosquePersonnel(int mosqueId) async {
    try {
      final table = MosquePersonnelTable();
      final results = await _sqliteService.query(
        table: table.tableName,
        where: {table.mosqueId: mosqueId},
        orderBy: '${table.createdAt}, ${table.id}',
      );
      return results.map((row) => MosquePersonnelModel.fromMap(row)).toList();
    } catch (error) {
      throw DatabaseException('Failed to get mosque personnel: $error');
    }
  }

  @override
  Future<int> saveMosqueWithPersonnel(
    MosqueModel mosque,
    List<MosquePersonnelModel> personnel,
  ) async {
    final db = await _sqliteService.database;
    final mosqueTable = MosquesTable();
    final personnelTable = MosquePersonnelTable();
    db.execute('BEGIN IMMEDIATE');
    try {
      final mosqueData = mosque.toMap()..remove(mosqueTable.id);
      final mosqueId = mosque.id == null
          ? await _sqliteService.insert(
              table: mosqueTable.tableName,
              data: mosqueData,
            )
          : mosque.id!;
      if (mosque.id != null) {
        await _sqliteService.update(
          table: mosqueTable.tableName,
          data: mosqueData,
          where: {mosqueTable.id: mosqueId},
        );
      }

      final existing = await _sqliteService.query(
        table: personnelTable.tableName,
        where: {personnelTable.mosqueId: mosqueId},
        includeDeleted: true,
      );
      final submittedIds = personnel
          .map((person) => person.id)
          .whereType<int>()
          .toSet();
      final existingIds = existing
          .map((row) => row[personnelTable.id] as int)
          .toSet();
      if (!existingIds.containsAll(submittedIds)) {
        throw const DatabaseException(
          'Mosque personnel contains an ID belonging to another mosque',
        );
      }
      for (final row in existing) {
        final personId = row[personnelTable.id] as int;
        if (!submittedIds.contains(personId)) {
          await _sqliteService.update(
            table: personnelTable.tableName,
            data: {
              personnelTable.isDeleted: 1,
              personnelTable.updatedAt: DateTime.now().toIso8601String(),
            },
            where: {personnelTable.id: personId},
          );
        }
      }

      for (final person in personnel) {
        final model = MosquePersonnelModel(
          id: person.id,
          mosqueId: mosqueId,
          role: person.role,
          name: person.name,
          phone: person.phone,
          notes: person.notes,
          createdAt: person.createdAt,
          updatedAt: DateTime.now(),
          isDeleted: false,
        );
        final data = model.toMap()..remove(personnelTable.id);
        if (person.id == null) {
          await _sqliteService.insert(
            table: personnelTable.tableName,
            data: data,
          );
        } else {
          await _sqliteService.update(
            table: personnelTable.tableName,
            data: data,
            where: {personnelTable.id: person.id},
          );
        }
      }

      db.execute('COMMIT');
      return mosqueId;
    } catch (error, stackTrace) {
      try {
        db.execute('ROLLBACK');
      } catch (rollbackError) {
        Error.throwWithStackTrace(
          DatabaseException(
            'Saving mosque and personnel failed ($error); '
            'rollback failed ($rollbackError).',
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(
        DatabaseException('Failed to save mosque and personnel: $error'),
        stackTrace,
      );
    }
  }
}
