import 'package:bloc_test/bloc_test.dart';
import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/features/control/domain/entities/statistics_entity.dart';
import 'package:carpets_tasks/features/control/domain/use_cases/get_executive_statistics_use_case.dart';
import 'package:carpets_tasks/features/control/presentation/cubit/dashboard_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetExecutiveStatisticsUseCase extends Mock
    implements GetExecutiveStatisticsUseCase {}

void main() {
  late MockGetExecutiveStatisticsUseCase mockGetExecutiveStatisticsUseCase;
  late DashboardCubit dashboardCubit;

  setUp(() {
    mockGetExecutiveStatisticsUseCase = MockGetExecutiveStatisticsUseCase();
    dashboardCubit = DashboardCubit(
      getExecutiveStatisticsUseCase: mockGetExecutiveStatisticsUseCase,
    );
  });

  tearDown(() {
    dashboardCubit.close();
  });

  const tStatistics = StatisticsEntity(
    campaignsCount: 5,
    completedTasksCount: 15,
    pendingTasksCount: 10,
    inProgressTasksCount: 2,
    totalBudget: 150000.0,
    totalExpenses: 80000.0,
    remainingBudget: 70000.0,
  );

  test('initial state should be DashboardInitial', () {
    expect(dashboardCubit.state, equals(DashboardInitial()));
  });

  blocTest<DashboardCubit, DashboardState>(
    'emits [DashboardLoading, DashboardLoaded] when loadStatistics is successful',
    build: () {
      when(() => mockGetExecutiveStatisticsUseCase())
          .thenAnswer((_) async => const Right(tStatistics));
      return dashboardCubit;
    },
    act: (cubit) => cubit.loadStatistics(),
    expect: () => [
      DashboardLoading(),
      const DashboardLoaded(tStatistics),
    ],
    verify: (_) {
      verify(() => mockGetExecutiveStatisticsUseCase()).called(1);
    },
  );

  blocTest<DashboardCubit, DashboardState>(
    'emits [DashboardLoading, DashboardError] when loadStatistics fails',
    build: () {
      when(() => mockGetExecutiveStatisticsUseCase())
          .thenAnswer((_) async => const Left(DatabaseFailure('Error message')));
      return dashboardCubit;
    },
    act: (cubit) => cubit.loadStatistics(),
    expect: () => [
      DashboardLoading(),
      const DashboardError('Error message'),
    ],
    verify: (_) {
      verify(() => mockGetExecutiveStatisticsUseCase()).called(1);
    },
  );
}
