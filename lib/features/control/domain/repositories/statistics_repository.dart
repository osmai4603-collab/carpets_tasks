import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/statistics_entity.dart';

abstract class StatisticsRepository {
  Future<Either<Failure, StatisticsEntity>> getExecutiveStatistics();
}
