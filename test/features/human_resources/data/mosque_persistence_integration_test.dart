import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/features/human_resources/data/datasources/hr_local_datasource.dart';
import 'package:carpets_tasks/features/human_resources/data/repositories/hr_repository_impl.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_personnel_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/mosque_usecases.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_cubit.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late HrRepositoryImpl repository;
  late MosquesCubit cubit;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.mosque_persistence_test_${DateTime.now().microsecondsSinceEpoch}',
    );
    await scratch.create();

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
    final db = await sqliteService.database;
    db.execute("INSERT INTO missions (id, title) VALUES (7, 'Test mission')");

    repository = HrRepositoryImpl(HrLocalDataSourceImpl(sqliteService));
    cubit = MosquesCubit(
      getMosquesUseCase: GetMosquesUseCase(repository),
      addMosqueUseCase: AddMosqueUseCase(repository),
      updateMosqueUseCase: UpdateMosqueUseCase(repository),
      deleteMosqueUseCase: DeleteMosqueUseCase(repository),
      saveMosqueWithPersonnelUseCase: SaveMosqueWithPersonnelUseCase(
        repository,
      ),
    );
  });

  tearDown(() async {
    await cubit.close();
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  test('AC-015 creates and updates persisted mosque records', () async {
    await cubit.loadMosques();
    await cubit.addMosque(_mosque());

    expect(cubit.state.status, MosquesStatus.addSuccess);
    expect(cubit.state.mosques, hasLength(1));
    final added = cubit.state.mosques.single;
    expect(added.id, isNotNull);

    final updated = added.copyWith(
      name: 'Updated Mosque',
      updatedAt: DateTime.utc(2026, 1, 2),
    );
    await cubit.updateMosque(updated);

    expect(cubit.state.status, MosquesStatus.updateSuccess);
    expect(cubit.state.mosques.single.name, 'Updated Mosque');

    final reload = await repository.getMosques();
    reload.fold(
      (failure) => fail(failure.message),
      (mosques) => expect(mosques.single.name, 'Updated Mosque'),
    );
  });

  test('AC-015 deletes unlinked mosques from active records', () async {
    await cubit.addMosque(_mosque());
    final mosqueId = cubit.state.mosques.single.id!;

    await cubit.deleteMosque(mosqueId);

    expect(cubit.state.status, MosquesStatus.deleteSuccess);
    expect(cubit.state.mosques, isEmpty);
    final activeMosques = await sqliteService.query(table: 'mosques');
    expect(activeMosques, isEmpty);
    final retainedMosques = await sqliteService.query(
      table: 'mosques',
      includeDeleted: true,
    );
    expect(retainedMosques.single['is_deleted'], 1);
  });

  test('AC-015 rejects deleting mosques linked to mission tasks', () async {
    await cubit.addMosque(_mosque());
    final mosque = cubit.state.mosques.single;
    final db = await sqliteService.database;
    db.execute(
      'INSERT INTO mission_tasks (mission_id, mosque_id) VALUES (7, ?)',
      [mosque.id],
    );

    await cubit.deleteMosque(mosque.id!);

    expect(cubit.state.status, MosquesStatus.failure);
    expect(cubit.state.errorMessage, contains('linked to mission tasks'));
    expect(cubit.state.mosques, [mosque]);

    final activeMosques = await sqliteService.query(table: 'mosques');
    expect(activeMosques, hasLength(1));
    expect(activeMosques.single['id'], mosque.id);
    final missionTasks = await sqliteService.query(table: 'mission_tasks');
    expect(missionTasks, hasLength(1));
    expect(missionTasks.single['mosque_id'], mosque.id);
  });

  test(
    'saves multiple personnel atomically and soft-deletes removals',
    () async {
      await cubit.saveMosqueWithPersonnel(_mosque(), [
        _personnel(MosquePersonnelRole.imam, 'First imam'),
        _personnel(MosquePersonnelRole.agent, 'First agent'),
      ]);
      final mosque = cubit.state.mosques.single;
      expect(mosque.id, isNotNull);

      final savedPersonnel = await repository.getMosquePersonnel(mosque.id!);
      final people = savedPersonnel.fold(
        (failure) => fail(failure.message),
        (items) => items,
      );
      expect(people.map((person) => person.name), [
        'First imam',
        'First agent',
      ]);

      await cubit.saveMosqueWithPersonnel(
        mosque.copyWith(name: 'Updated Mosque'),
        [people.first.copyWith(name: 'Updated imam')],
      );

      final activePersonnel = await sqliteService.query(
        table: 'mosque_personnel',
        where: {'mosque_id': mosque.id},
      );
      expect(activePersonnel, hasLength(1));
      expect(activePersonnel.single['name'], 'Updated imam');
      final retainedPersonnel = await sqliteService.query(
        table: 'mosque_personnel',
        where: {'mosque_id': mosque.id},
        includeDeleted: true,
      );
      expect(retainedPersonnel, hasLength(2));
      expect(
        retainedPersonnel.where((row) => row['is_deleted'] == 1),
        hasLength(1),
      );
    },
  );
}

MosqueEntity _mosque() {
  final now = DateTime.utc(2026, 1, 1);
  return MosqueEntity(
    name: 'Test Mosque',
    city: 'Sanaa',
    district: 'Old City',
    imamName: 'Ali',
    imamPhone: '12345',
    createdAt: now,
    updatedAt: now,
  );
}

MosquePersonnelEntity _personnel(MosquePersonnelRole role, String name) {
  final now = DateTime.utc(2026, 1, 1);
  return MosquePersonnelEntity(
    mosqueId: 0,
    role: role,
    name: name,
    createdAt: now,
    updatedAt: now,
  );
}
