import 'package:carpets_tasks/core/enums/transporter_type_enum.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_state.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_state.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/add_transporter_page.dart';
import 'package:carpets_tasks/features/human_resources/presentation/pages/add_worker_page.dart';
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
    when(
      () => transportersCubit.addTransporter(any()),
    ).thenAnswer((_) async {});
    when(
      () => transportersCubit.updateTransporter(any()),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    await workersCubit.close();
    await transportersCubit.close();
  });

  testWidgets('worker form submits a new worker', (tester) async {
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

    await tester.enterText(find.byKey(const Key('worker-name')), 'New Worker');
    await tester.enterText(find.byKey(const Key('worker-phone')), '0500000001');
    final localization = AppLocalizations.of(
      tester.element(find.byType(AddWorkerPage)),
    );
    await tester.tap(find.text(localization.saveButton));
    await tester.pumpAndSettle();

    final worker =
        verify(() => workersCubit.addWorker(captureAny())).captured.single
            as WorkerEntity;
    expect(worker.id, isNull);
    expect(worker.name, 'New Worker');
    expect(worker.phone, '0500000001');
  });

  testWidgets('worker form submits edits with the existing identity', (
    tester,
  ) async {
    final createdAt = DateTime(2025, 1, 2);
    final existingWorker = WorkerEntity(
      id: 12,
      name: 'Existing Worker',
      phone: '0500000002',
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        home: BlocProvider<WorkersCubit>.value(
          value: workersCubit,
          child: AddWorkerPage(worker: existingWorker),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('worker-name')),
      'Edited Worker',
    );
    await tester.enterText(find.byKey(const Key('worker-phone')), '0500000003');
    final localization = AppLocalizations.of(
      tester.element(find.byType(AddWorkerPage)),
    );
    await tester.tap(find.text(localization.saveButton));
    await tester.pumpAndSettle();

    final worker =
        verify(() => workersCubit.updateWorker(captureAny())).captured.single
            as WorkerEntity;
    expect(worker.id, 12);
    expect(worker.name, 'Edited Worker');
    expect(worker.phone, '0500000003');
    expect(worker.createdAt, createdAt);
  });

  testWidgets('worker form rejects empty required fields', (tester) async {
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

  testWidgets('transporter form submits a new transporter', (tester) async {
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

    await tester.enterText(
      find.byKey(const Key('transporter-name')),
      'New Transporter',
    );
    await tester.enterText(
      find.byKey(const Key('transporter-phone')),
      '0500000004',
    );
    await tester.enterText(
      find.byKey(const Key('transporter-routes')),
      'North route',
    );
    final localization = AppLocalizations.of(
      tester.element(find.byType(AddTransporterPage)),
    );
    await tester.ensureVisible(find.text(localization.saveButton));
    await tester.tap(find.text(localization.saveButton));
    await tester.pumpAndSettle();

    final transporter =
        verify(
              () => transportersCubit.addTransporter(captureAny()),
            ).captured.single
            as TransporterEntity;
    expect(transporter.id, isNull);
    expect(transporter.name, 'New Transporter');
    expect(transporter.phone, '0500000004');
    expect(transporter.type, TransporterTypeEnum.pickup);
    expect(transporter.routes, 'North route');
  });

  testWidgets('transporter form rejects empty required fields', (tester) async {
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

  testWidgets('transporter form submits edits with existing metadata', (
    tester,
  ) async {
    final createdAt = DateTime(2025, 2, 3);
    final existingTransporter = TransporterEntity(
      id: 23,
      name: 'Existing Transporter',
      phone: '0500000005',
      type: TransporterTypeEnum.dina,
      routes: 'South route',
      address: 'Warehouse',
      notes: 'Call first',
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ar'),
        home: BlocProvider<TransportersCubit>.value(
          value: transportersCubit,
          child: AddTransporterPage(transporter: existingTransporter),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('transporter-name')),
      'Edited Transporter',
    );
    final localization = AppLocalizations.of(
      tester.element(find.byType(AddTransporterPage)),
    );
    await tester.ensureVisible(find.text(localization.saveButton));
    await tester.tap(find.text(localization.saveButton));
    await tester.pumpAndSettle();

    final transporter =
        verify(
              () => transportersCubit.updateTransporter(captureAny()),
            ).captured.single
            as TransporterEntity;
    expect(transporter.id, 23);
    expect(transporter.name, 'Edited Transporter');
    expect(transporter.type, TransporterTypeEnum.dina);
    expect(transporter.routes, 'South route');
    expect(transporter.address, 'Warehouse');
    expect(transporter.notes, 'Call first');
    expect(transporter.createdAt, createdAt);
  });
}
