import 'package:carpets_tasks/features/campaigns/domain/entities/cost_estimate_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/cost_estimate_quantities.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/cost_estimate_cubit.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/cost_estimate_state.dart';
import 'package:carpets_tasks/features/campaigns/presentation/pages/cost_estimate_page.dart';
import 'package:carpets_tasks/core/currency/currency_info.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCostEstimateCubit extends Mock implements CostEstimateCubit {}

void main() {
  late MockCostEstimateCubit cubit;
  late CostEstimateEntity estimate;

  setUpAll(() {
    registerFallbackValue(
      CostEstimateEntity(
        id: 0,
        missionId: 0,
        carpetPricePerMeter: 0,
        insulationPricePerMeter: 0,
        gluePricePerUnit: 0,
        installationPricePerMeter: 0,
        transportCost: 0,
        workerTransportCost: 0,
        createdAt: '',
        updatedAt: '',
        isDeleted: false,
      ),
    );
  });

  setUp(() {
    cubit = MockCostEstimateCubit();
    estimate = CostEstimateEntity(
      id: 4,
      missionId: 3,
      carpetPricePerMeter: 2,
      insulationPricePerMeter: 1.5,
      gluePricePerUnit: 4,
      installationPricePerMeter: 5,
      transportCost: 6,
      workerTransportCost: 7,
      createdAt: '2026-12-31T00:00:00.000',
      updatedAt: '2026-12-31T00:00:00.000',
      isDeleted: false,
    );
    when(() => cubit.state).thenReturn(
      CostEstimateLoaded(
        costEstimate: estimate,
        quantities: const CostEstimateQuantities(
          carpetArea: 10.5,
          insulationArea: 8,
          glueCount: 3,
        ),
      ),
    );
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.updateCostEstimate(any())).thenAnswer((_) async {});
  });

  testWidgets('shows component amounts and recalculates before save', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        home: BlocProvider<CostEstimateCubit>.value(
          value: cubit,
          child: const CostEstimatePage(
            missionId: 3,
            missionTitle: 'حملة الاختبار',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(currencyInfoFor('YER').format(110.5, 'ar')),
      findsOneWidget,
    );
    expect(find.text(currencyInfoFor('YER').format(21, 'ar')), findsOneWidget);

    final carpetPrice = find.byKey(
      const ValueKey('cost-estimate-price-carpet'),
    );
    await tester.ensureVisible(carpetPrice);
    await tester.enterText(carpetPrice, '3');
    await tester.pump();
    expect(find.text(currencyInfoFor('YER').format(121, 'ar')), findsOneWidget);

    final saveButton = find.byKey(const ValueKey('save-cost-estimate-button'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pump();

    final savedEstimate =
        verify(() => cubit.updateCostEstimate(captureAny())).captured.single
            as CostEstimateEntity;
    expect(savedEstimate.carpetPricePerMeter, 3);
    expect(savedEstimate.missionId, 3);
  });
}
