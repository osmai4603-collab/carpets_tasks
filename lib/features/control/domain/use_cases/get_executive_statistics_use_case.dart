import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/statistics_entity.dart';
import '../repositories/statistics_repository.dart';

class GetExecutiveStatisticsUseCase {
  final StatisticsRepository _repository;

  const GetExecutiveStatisticsUseCase(this._repository);

  Future<Either<Failure, StatisticsEntity>> call() async {
    return await _repository.getExecutiveStatistics();
  }
}
