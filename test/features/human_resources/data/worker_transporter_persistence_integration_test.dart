import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/enums/transporter_type_enum.dart';
import 'package:carpets_tasks/features/human_resources/data/datasources/hr_local_datasource.dart';
import 'package:carpets_tasks/features/human_resources/data/repositories/hr_repository_impl.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/transporter_usecases.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/worker_usecases.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_state.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late HrRepositoryImpl repository;
  late WorkersCubit workersCubit;
  late TransportersCubit transportersCubit;

  setUp(() async {
    scratch = await Directory.systemTemp.createTemp(
      'worker_transporter_persistence_test_',
    );

    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return scratch.path;
          }
          return null;
        });

    sqliteService = SqliteService();
    await sqliteService.close();
    await sqliteService.database;
    repository = HrRepositoryImpl(HrLocalDataSourceImpl(sqliteService));
    workersCubit = WorkersCubit(
      getWorkersUseCase: GetWorkersUseCase(repository),
      addWorkerUseCase: AddWorkerUseCase(repository),
      updateWorkerUseCase: UpdateWorkerUseCase(repository),
      deleteWorkerUseCase: DeleteWorkerUseCase(repository),
    );
    transportersCubit = TransportersCubit(
      getTransportersUseCase: GetTransportersUseCase(repository),
      addTransporterUseCase: AddTransporterUseCase(repository),
      updateTransporterUseCase: UpdateTransporterUseCase(repository),
      deleteTransporterUseCase: DeleteTransporterUseCase(repository),
    );
  });

  tearDown(() async {
    await workersCubit.close();
    await transportersCubit.close();
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  test('worker CRUD persists and hides soft-deleted records', () async {
    await workersCubit.addWorker(_worker());

    expect(workersCubit.state.status, WorkersStatus.addSuccess);
    final added = workersCubit.state.workers.single;
    expect(added.id, isNotNull);

    await workersCubit.updateWorker(added.copyWith(name: 'Updated Worker'));
    expect(workersCubit.state.status, WorkersStatus.updateSuccess);

    await workersCubit.loadWorkers();
    expect(workersCubit.state.workers.single.name, 'Updated Worker');

    await workersCubit.deleteWorker(added.id!);
    expect(workersCubit.state.status, WorkersStatus.deleteSuccess);
    expect(workersCubit.state.workers, isEmpty);

    final stored = await sqliteService.query(
      table: 'workers',
      includeDeleted: true,
    );
    expect(stored, hasLength(1));
    expect(stored.single['is_deleted'], 1);
    await workersCubit.loadWorkers();
    expect(workersCubit.state.workers, isEmpty);
  });

  test(
    'transporter CRUD persists all fields and hides soft-deleted records',
    () async {
      await transportersCubit.addTransporter(_transporter());

      expect(transportersCubit.state.status, TransportersStatus.addSuccess);
      final added = transportersCubit.state.transporters.single;
      expect(added.id, isNotNull);

      final updated = TransporterEntity(
        id: added.id,
        name: 'Updated Transporter',
        phone: added.phone,
        type: TransporterTypeEnum.trailer,
        routes: 'North route',
        address: 'New address',
        notes: 'Updated notes',
        createdAt: added.createdAt,
        updatedAt: DateTime.utc(2026, 1, 2),
      );
      await transportersCubit.updateTransporter(updated);
      expect(transportersCubit.state.status, TransportersStatus.updateSuccess);

      await transportersCubit.loadTransporters();
      final persisted = transportersCubit.state.transporters.single;
      expect(persisted.name, 'Updated Transporter');
      expect(persisted.type, TransporterTypeEnum.trailer);
      expect(persisted.routes, 'North route');
      expect(persisted.address, 'New address');
      expect(persisted.notes, 'Updated notes');

      await transportersCubit.deleteTransporter(added.id!);
      expect(transportersCubit.state.status, TransportersStatus.deleteSuccess);
      expect(transportersCubit.state.transporters, isEmpty);

      final stored = await sqliteService.query(
        table: 'transporters',
        includeDeleted: true,
      );
      expect(stored, hasLength(1));
      expect(stored.single['is_deleted'], 1);
      await transportersCubit.loadTransporters();
      expect(transportersCubit.state.transporters, isEmpty);
    },
  );
}

WorkerEntity _worker() {
  final now = DateTime.utc(2026, 1, 1);
  return WorkerEntity(
    name: 'Test Worker',
    phone: '0500000001',
    createdAt: now,
    updatedAt: now,
  );
}

TransporterEntity _transporter() {
  final now = DateTime.utc(2026, 1, 1);
  return TransporterEntity(
    name: 'Test Transporter',
    phone: '0500000002',
    type: TransporterTypeEnum.pickup,
    routes: 'South route',
    address: 'Old address',
    notes: 'Initial notes',
    createdAt: now,
    updatedAt: now,
  );
}
