import 'package:carpets_tasks/core/localization/app_locale.dart';
import 'package:carpets_tasks/core/currency/currency_info.dart';
import 'package:carpets_tasks/features/control/domain/entities/statistics_entity.dart';
import 'package:carpets_tasks/features/control/domain/use_cases/get_executive_statistics_use_case.dart';
import 'package:carpets_tasks/features/control/presentation/cubit/dashboard_cubit.dart';
import 'package:carpets_tasks/features/execution/presentation/widgets/dashboard_statistics_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetExecutiveStatisticsUseCase extends Mock
    implements GetExecutiveStatisticsUseCase {}

void main() {
  late MockGetExecutiveStatisticsUseCase getStatistics;

  setUp(() {
    getStatistics = MockGetExecutiveStatisticsUseCase();
  });

  testWidgets('KPI cards render repository statistics and approved labels', (
    tester,
  ) async {
    const statistics = StatisticsEntity(
      campaignsCount: 31,
      completedTasksCount: 32,
      pendingTasksCount: 33,
      inProgressTasksCount: 34,
      budgetByCurrency: {'YER': 1000},
      expensesByCurrency: {'YER': 250},
    );
    when(
      () => getStatistics(),
    ).thenAnswer((_) async => const Right(statistics));

    await tester.pumpWidget(
      MaterialApp(
        locale: AppLocale.ar,
        localizationsDelegates: AppLocale.localizationsDelegates,
        supportedLocales: AppLocale.supportedLocales,
        home: BlocProvider(
          create: (_) =>
              DashboardCubit(getExecutiveStatisticsUseCase: getStatistics)
                ..loadStatistics(),
          child: const Scaffold(body: DashboardStatisticsSection()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('31'), findsOneWidget);
    expect(find.text('32'), findsOneWidget);
    expect(find.text('33'), findsOneWidget);
    expect(find.text('34'), findsOneWidget);
    expect(
      find.text(currencyInfoFor('YER').format(1000, 'ar')),
      findsOneWidget,
    );
    expect(find.text(currencyInfoFor('YER').format(250, 'ar')), findsOneWidget);
    expect(find.text(currencyInfoFor('YER').format(750, 'ar')), findsOneWidget);
    expect(find.text('YER'), findsOneWidget);
    expect(find.text('إجمالي الحملات'), findsOneWidget);
    expect(find.text('المهام قيد التنفيذ'), findsOneWidget);
    expect(find.text('المهام المتأخرة'), findsNothing);
  });
}
