import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/statistics_entity.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../datasources/statistics_local_data_source.dart';

class StatisticsRepositoryImpl implements StatisticsRepository {
  final StatisticsLocalDataSource _localDataSource;

  StatisticsRepositoryImpl(this._localDataSource);

  @override
  Future<Either<Failure, StatisticsEntity>> getExecutiveStatistics() async {
    try {
      final statistics = await _localDataSource.getExecutiveStatistics();
      return Right(statistics);
    } catch (e) {
      return Left(DatabaseFailure('حدث خطأ أثناء جلب الإحصاءات: \$e'));
    }
  }
}
