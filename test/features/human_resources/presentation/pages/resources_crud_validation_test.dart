import 'package:carpets_tasks/core/enums/transporter_type_enum.dart';
import 'package:carpets_tasks/core/theme/app_theme.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_state.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_state.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/add_transporter_page.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/add_worker_page.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/resources_page.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWorkersCubit extends MockCubit<WorkersState>
    implements WorkersCubit {}

class MockTransportersCubit extends MockCubit<TransportersState>
    implements TransportersCubit {}

class FakeWorkerEntity extends Fake implements WorkerEntity {}

class FakeTransporterEntity extends Fake implements TransporterEntity {}

void main() {
  late MockWorkersCubit workersCubit;
  late MockTransportersCubit transportersCubit;

  setUpAll(() {
    registerFallbackValue(FakeWorkerEntity());
    registerFallbackValue(FakeTransporterEntity());
  });

  setUp(() {
    workersCubit = MockWorkersCubit();
    transportersCubit = MockTransportersCubit();
    when(() => workersCubit.state).thenReturn(const WorkersState());
    when(() => transportersCubit.state).thenReturn(const TransportersState());
    when(() => workersCubit.addWorker(any())).thenAnswer((_) async {});
    when(() => workersCubit.updateWorker(any())).thenAnswer((_) async {});
    when(() => workersCubit.loadWorkers()).thenAnswer((_) async {});
    when(() => workersCubit.deleteWorker(any())).thenAnswer((_) async {});
    when(
      () => transportersCubit.addTransporter(any()),
    ).thenAnswer((_) async {});
    when(
      () => transportersCubit.updateTransporter(any()),
    ).thenAnswer((_) async {});
    when(() => transportersCubit.loadTransporters()).thenAnswer((_) async {});
    when(
      () => transportersCubit.deleteTransporter(any()),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    await workersCubit.close();
    await transportersCubit.close();
  });

  testWidgets('worker form validates required name and phone', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        home: BlocProvider<WorkersCubit>.value(
          value: workersCubit,
          child: const AddWorkerPage(),
        ),
      ),
    );

    final localization = AppLocalizations.of(
      tester.element(find.byType(AddWorkerPage)),
    );
    await tester.tap(find.text(localization.saveButton));
    await tester.pumpAndSettle();

    expect(find.text(localization.fullNameLabel), findsNWidgets(2));
    expect(find.text(localization.phoneLabel), findsNWidgets(2));
    verifyNever(() => workersCubit.addWorker(any()));
    verifyNever(() => workersCubit.updateWorker(any()));
  });

  testWidgets('transporter form validates required name and phone', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        home: BlocProvider<TransportersCubit>.value(
          value: transportersCubit,
          child: const AddTransporterPage(),
        ),
      ),
    );

    final localization = AppLocalizations.of(
      tester.element(find.byType(AddTransporterPage)),
    );
    await tester.ensureVisible(find.text(localization.saveButton));
    await tester.tap(find.text(localization.saveButton));
    await tester.pumpAndSettle();

    expect(find.text(localization.fullNameLabel), findsNWidgets(2));
    expect(find.text(localization.phoneLabel), findsNWidgets(2));
    verifyNever(() => transportersCubit.addTransporter(any()));
    verifyNever(() => transportersCubit.updateTransporter(any()));
  });

  testWidgets('resources page lists workers and transporters with actions', (
    tester,
  ) async {
    when(() => workersCubit.state).thenReturn(
      WorkersState(
        status: WorkersStatus.success,
        workers: [
          WorkerEntity(
            id: 1,
            name: 'Listed worker',
            phone: '0500000001',
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
          ),
        ],
      ),
    );
    when(() => transportersCubit.state).thenReturn(
      TransportersState(
        status: TransportersStatus.success,
        transporters: [
          TransporterEntity(
            id: 2,
            name: 'Listed transporter',
            phone: '0500000002',
            type: TransporterTypeEnum.pickup,
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
          ),
        ],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<WorkersCubit>.value(value: workersCubit),
            BlocProvider<TransportersCubit>.value(value: transportersCubit),
          ],
          child: const ResourcesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final localization = AppLocalizations.of(
      tester.element(find.byType(ResourcesPage)),
    );
    expect(find.text('Listed worker'), findsOneWidget);
    expect(find.byTooltip(localization.editButton), findsOneWidget);
    expect(find.byTooltip(localization.deleteButton), findsOneWidget);

    await tester.tap(find.byTooltip(localization.editButton));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('worker-name')))
          .controller!
          .text,
      'Listed worker',
    );
    Navigator.of(tester.element(find.byType(AddWorkerPage))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(localization.deleteButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('Listed worker'), findsWidgets);
    await tester.tap(find.text(localization.deleteButton));
    await tester.pumpAndSettle();
    verify(() => workersCubit.deleteWorker(1)).called(1);

    await tester.tap(find.text(localization.transportersTab));
    await tester.pumpAndSettle();

    expect(find.text('Listed transporter'), findsOneWidget);
    expect(find.byTooltip(localization.editButton), findsOneWidget);
    expect(find.byTooltip(localization.deleteButton), findsOneWidget);

    await tester.tap(find.byTooltip(localization.editButton));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('transporter-name')))
          .controller!
          .text,
      'Listed transporter',
    );
    Navigator.of(tester.element(find.byType(AddTransporterPage))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(localization.deleteButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(localization.deleteButton));
    await tester.pumpAndSettle();
    verify(() => transportersCubit.deleteTransporter(2)).called(1);
  });
}
