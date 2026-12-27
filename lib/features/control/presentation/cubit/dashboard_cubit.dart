import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/statistics_entity.dart';
import '../../domain/use_cases/get_executive_statistics_use_case.dart';

part 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final GetExecutiveStatisticsUseCase _getExecutiveStatisticsUseCase;

  DashboardCubit({
    required GetExecutiveStatisticsUseCase getExecutiveStatisticsUseCase,
  })  : _getExecutiveStatisticsUseCase = getExecutiveStatisticsUseCase,
        super(DashboardInitial());

  Future<void> loadStatistics() async {
    emit(DashboardLoading());
    final result = await _getExecutiveStatisticsUseCase();
    result.fold(
      (failure) => emit(DashboardError(failure.message)),
      (statistics) => emit(DashboardLoaded(statistics)),
    );
  }
}
