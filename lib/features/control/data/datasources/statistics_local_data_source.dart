import '../models/statistics_model.dart';

abstract class StatisticsLocalDataSource {
  Future<StatisticsModel> getExecutiveStatistics();
}
