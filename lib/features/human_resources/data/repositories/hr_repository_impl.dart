import 'package:carpets_tasks/core/errors/exception.dart';
import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/features/human_resources/data/datasources/hr_local_datasource.dart';
import 'package:carpets_tasks/features/human_resources/data/models/worker_model.dart';
import 'package:carpets_tasks/features/human_resources/data/models/transporter_model.dart';
import 'package:carpets_tasks/features/human_resources/data/models/mosque_model.dart';
import 'package:carpets_tasks/features/human_resources/data/models/mosque_personnel_model.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_personnel_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/repositories/hr_repository.dart';
import 'package:fpdart/fpdart.dart';

class HrRepositoryImpl implements HrRepository {
  final HrLocalDataSource _localDataSource;

  HrRepositoryImpl(this._localDataSource);

  @override
  Future<Either<Failure, List<WorkerEntity>>> getWorkers() async {
    try {
      final workers = await _localDataSource.getWorkers();
      return Right(workers);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, int>> addWorker(WorkerEntity worker) async {
    try {
      final model = WorkerModel.fromEntity(worker);
      final id = await _localDataSource.addWorker(model);
      return Right(id);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> updateWorker(WorkerEntity worker) async {
    try {
      final model = WorkerModel.fromEntity(worker);
      await _localDataSource.updateWorker(model);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteWorker(int id) async {
    try {
      await _localDataSource.deleteWorker(id);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<TransporterEntity>>> getTransporters() async {
    try {
      final transporters = await _localDataSource.getTransporters();
      return Right(transporters);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, int>> addTransporter(
    TransporterEntity transporter,
  ) async {
    try {
      final model = TransporterModel.fromEntity(transporter);
      final id = await _localDataSource.addTransporter(model);
      return Right(id);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> updateTransporter(
    TransporterEntity transporter,
  ) async {
    try {
      final model = TransporterModel.fromEntity(transporter);
      await _localDataSource.updateTransporter(model);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransporter(int id) async {
    try {
      await _localDataSource.deleteTransporter(id);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<MosqueEntity>>> getMosques() async {
    try {
      final mosques = await _localDataSource.getMosques();
      return Right(mosques);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, int>> addMosque(MosqueEntity mosque) async {
    try {
      final model = MosqueModel.fromEntity(mosque);
      final id = await _localDataSource.addMosque(model);
      return Right(id);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> updateMosque(MosqueEntity mosque) async {
    try {
      final model = MosqueModel.fromEntity(mosque);
      await _localDataSource.updateMosque(model);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMosque(int id) async {
    try {
      await _localDataSource.deleteMosque(id);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<MosquePersonnelEntity>>> getMosquePersonnel(
    int mosqueId,
  ) async {
    try {
      return Right(await _localDataSource.getMosquePersonnel(mosqueId));
    } on DatabaseException catch (error) {
      return Left(DatabaseFailure(error.message));
    }
  }

  @override
  Future<Either<Failure, int>> saveMosqueWithPersonnel(
    MosqueEntity mosque,
    List<MosquePersonnelEntity> personnel,
  ) async {
    try {
      final mosqueId = await _localDataSource.saveMosqueWithPersonnel(
        MosqueModel.fromEntity(mosque),
        personnel.map(MosquePersonnelModel.fromEntity).toList(),
      );
      return Right(mosqueId);
    } on DatabaseException catch (error) {
      return Left(DatabaseFailure(error.message));
    }
  }
}
