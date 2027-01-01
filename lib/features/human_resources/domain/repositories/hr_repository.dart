import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_personnel_entity.dart';
import 'package:fpdart/fpdart.dart';

abstract class HrRepository {
  // Workers
  Future<Either<Failure, List<WorkerEntity>>> getWorkers();
  Future<Either<Failure, int>> addWorker(WorkerEntity worker);
  Future<Either<Failure, void>> updateWorker(WorkerEntity worker);
  Future<Either<Failure, void>> deleteWorker(int id);

  // Transporters
  Future<Either<Failure, List<TransporterEntity>>> getTransporters();
  Future<Either<Failure, int>> addTransporter(TransporterEntity transporter);
  Future<Either<Failure, void>> updateTransporter(
    TransporterEntity transporter,
  );
  Future<Either<Failure, void>> deleteTransporter(int id);

  // Mosques
  Future<Either<Failure, List<MosqueEntity>>> getMosques();
  Future<Either<Failure, int>> addMosque(MosqueEntity mosque);
  Future<Either<Failure, void>> updateMosque(MosqueEntity mosque);
  Future<Either<Failure, void>> deleteMosque(int id);
  Future<Either<Failure, List<MosquePersonnelEntity>>> getMosquePersonnel(
    int mosqueId,
  );
  Future<Either<Failure, int>> saveMosqueWithPersonnel(
    MosqueEntity mosque,
    List<MosquePersonnelEntity> personnel,
  );
}
