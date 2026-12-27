import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/core/usecase/usecase.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/repositories/hr_repository.dart';
import 'package:fpdart/fpdart.dart';

class TransporterParams extends Params {
  final TransporterEntity transporter;
  const TransporterParams({required this.transporter});

  @override
  List<Object?> get props => [transporter];
}

class GetTransportersUseCase extends UseCase<List<TransporterEntity>, NoParams> {
  final HrRepository _repository;
  const GetTransportersUseCase(this._repository);

  @override
  Future<Either<Failure, List<TransporterEntity>>> call({required NoParams params}) {
    return _repository.getTransporters();
  }
}

class AddTransporterUseCase extends UseCase<int, TransporterParams> {
  final HrRepository _repository;
  const AddTransporterUseCase(this._repository);

  @override
  Future<Either<Failure, int>> call({required TransporterParams params}) {
    return _repository.addTransporter(params.transporter);
  }
}

class UpdateTransporterUseCase extends UseCase<void, TransporterParams> {
  final HrRepository _repository;
  const UpdateTransporterUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call({required TransporterParams params}) {
    return _repository.updateTransporter(params.transporter);
  }
}

class DeleteTransporterUseCase extends UseCase<void, IdParams> {
  final HrRepository _repository;
  const DeleteTransporterUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call({required IdParams params}) {
    return _repository.deleteTransporter(params.id);
  }
}
