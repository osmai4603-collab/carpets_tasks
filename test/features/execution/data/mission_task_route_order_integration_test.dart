import 'dart:io';

import 'package:carpets_tasks/core/enums/mosque_task_status.dart';
import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/features/execution/data/datasources/execution_local_datasource_impl.dart';
import 'package:carpets_tasks/features/execution/data/models/mission_task_model.dart';
import 'package:carpets_tasks/features/execution/data/models/mission_task_worker_model.dart';
import 'package:carpets_tasks/features/execution/data/repositories/execution_repository_impl.dart';
import 'package:carpets_tasks/features/execution/domain/entities/mission_task_entity.dart';
import 'package:carpets_tasks/features/execution/domain/usecases/mission_task_usecases.dart';
import 'package:carpets_tasks/features/execution/presentation/cubit/mission_tasks_cubit.dart';
import 'package:carpets_tasks/features/execution/presentation/cubit/mission_tasks_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late ExecutionLocalDataSourceImpl dataSource;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.route_order_test_${DateTime.now().microsecondsSinceEpoch}',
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
    db.execute(
      "INSERT INTO missions (id, title) VALUES (7, 'Campaign A'), (8, 'Campaign B')",
    );
    db.execute('''
      INSERT INTO mosques (id, name, city, district, imam_name, imam_phone)
      VALUES
        (1, 'Mosque 1', 'Sanaa', 'North', 'Imam 1', '111'),
        (2, 'Mosque 2', 'Sanaa', 'North', 'Imam 2', '222'),
        (3, 'Mosque 3', 'Sanaa', 'North', 'Imam 3', '333'),
        (4, 'Mosque 4', 'Sanaa', 'South', 'Imam 4', '444'),
        (5, 'Mosque 5', 'Sanaa', 'South', 'Imam 5', '555'),
        (6, 'Mosque 6', 'Sanaa', 'South', 'Imam 6', '666')
    ''');
    db.execute('''
      INSERT INTO mission_tasks (id, mission_id, mosque_id)
      VALUES (101, 7, 1), (102, 7, 2), (103, 7, 3),
             (201, 8, 4), (202, 8, 5)
    ''');
    db.execute(
      "INSERT INTO workers (id, name, phone) VALUES (1, 'Worker 1', '555'), (2, 'Worker 2', '666')",
    );
    dataSource = ExecutionLocalDataSourceImpl(sqliteService: sqliteService);
  });

  test(
    'P3-07 assigns, updates, removes, and rejects duplicate workers',
    () async {
      final now = DateTime.utc(2026, 1, 1);
      final assignment = MissionTaskWorkerModel(
        id: 0,
        missionTaskId: 101,
        workerId: 1,
        assignedArea: 25,
        earnedAmount: 250,
        createdAt: now,
        updatedAt: now,
        isDeleted: false,
      );

      final assigned = await dataSource.assignWorkerToTask(assignment);
      expect(assigned.id, isPositive);
      expect(
        (await dataSource.getTaskWorkers(101, limit: 100)).single.id,
        assigned.id,
      );

      await expectLater(
        dataSource.assignWorkerToTask(assignment),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            'هذا العامل معيّن بالفعل لهذه المهمة',
          ),
        ),
      );

      await dataSource.updateWorkerAssignment(
        MissionTaskWorkerModel(
          id: assigned.id,
          missionTaskId: assigned.missionTaskId,
          workerId: assigned.workerId,
          assignedArea: 30,
          earnedAmount: 300,
          createdAt: assigned.createdAt,
          updatedAt: now,
          isDeleted: false,
        ),
      );
      var workers = await dataSource.getTaskWorkers(101, limit: 100);
      expect(workers.single.assignedArea, 30);
      expect(workers.single.earnedAmount, 300);

      await dataSource.removeWorkerFromTask(assigned.id);
      workers = await dataSource.getTaskWorkers(101, limit: 100);
      expect(workers, isEmpty);

      await expectLater(
        dataSource.assignWorkerToTask(
          MissionTaskWorkerModel(
            id: 0,
            missionTaskId: 101,
            workerId: 1,
            assignedArea: 0,
            earnedAmount: 100,
            createdAt: now,
            updatedAt: now,
            isDeleted: false,
          ),
        ),
        throwsArgumentError,
      );
    },
  );

  test(
    'task due dates are optional and inclusive campaign bounds apply',
    () async {
      final db = await sqliteService.database;
      db.execute(
        "UPDATE missions SET start_date = '2026-12-01', "
        "end_date = '2026-12-31' WHERE id = 7",
      );
      final now = DateTime(2026, 12, 1);
      final draft = MissionTaskModel(
        id: 0,
        missionId: 7,
        mosqueId: 6,
        priority: 'normal',
        carpetArea: 0,
        insulationArea: 0,
        glueCount: 0,
        deliveredCarpetArea: 0,
        deliveredInsulationArea: 0,
        deliveredGlueCount: 0,
        taskNumber: 0,
        taskStatus: MissionTaskStatus.pending,
        createdAt: now,
        updatedAt: now,
        isDeleted: false,
      );

      final created = await dataSource.createMissionTask(
        draft.copyWith(dueDate: DateTime(2026, 12, 1)),
      );
      expect(created.dueDate, DateTime(2026, 12, 1));
      await expectLater(
        dataSource.createMissionTask(
          draft.copyWith(dueDate: DateTime(2026, 11, 30)),
        ),
        throwsArgumentError,
      );
      await expectLater(
        dataSource.updateMissionTask(
          created.copyWith(dueDate: DateTime(2027, 1, 1)),
        ),
        throwsArgumentError,
      );

      await dataSource.updateMissionTask(
        created.copyWith(dueDate: DateTime(2026, 12, 31)),
      );
      expect(
        (await dataSource.getMissionTaskDetails(created.id)).dueDate,
        DateTime(2026, 12, 31),
      );
      await dataSource.updateMissionTask(created.copyWith(clearDueDate: true));
      expect(
        (await dataSource.getMissionTaskDetails(created.id)).dueDate,
        isNull,
      );

      await dataSource.updateMissionTaskStatus(created.id, 'inProgress');
      await dataSource.updateMissionTaskStatus(created.id, 'cancelled');
      await expectLater(
        dataSource.updateMissionTaskStatus(created.id, 'pending'),
        throwsArgumentError,
      );
    },
  );

  tearDown(() async {
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  test('AC-113 reorders visits persistently and isolates campaigns', () async {
    expect(
      (await dataSource.getMissionTasks(
        7,
        limit: null,
      )).map((task) => task.id).toList(),
      [101, 102, 103],
    );

    await dataSource.reorderMissionTasks(7, [103, 101, 102]);

    await sqliteService.close();
    final reloadedTasks = await dataSource.getMissionTasks(7, limit: null);
    final otherCampaign = await dataSource.getMissionTasks(8, limit: null);
    expect(reloadedTasks.map((task) => task.id).toList(), [103, 101, 102]);
    expect(reloadedTasks.map((task) => task.taskNumber).toList(), [1, 2, 3]);
    expect(otherCampaign.map((task) => task.id).toList(), [201, 202]);
    expect(otherCampaign.map((task) => task.taskNumber).toList(), [1, 2]);
  });

  test('upgrades v15 route sequence to v22 without losing visits', () async {
    await sqliteService.close();
    final databasePath = await sqliteService.getDatabasePath();
    final legacyDb = sqlite3.open(databasePath);
    legacyDb.execute(
      'DROP INDEX IF EXISTS idx_mission_tasks_mission_task_number',
    );
    legacyDb.execute(
      'DROP TRIGGER IF EXISTS trg_mission_tasks_append_route_number',
    );
    legacyDb.execute(
      'DROP TRIGGER IF EXISTS trg_mission_tasks_compact_route_on_delete',
    );
    legacyDb.execute(
      'DROP TRIGGER IF EXISTS trg_mission_tasks_compact_route_on_soft_delete',
    );
    legacyDb.execute('UPDATE mission_tasks SET task_number = 3 WHERE id = 102');
    legacyDb.userVersion = 15;
    legacyDb.close();

    final migratedDb = await sqliteService.database;
    final tasks = await dataSource.getMissionTasks(7, limit: null);
    expect(migratedDb.userVersion, 22);
    expect(tasks.map((task) => task.id).toList(), [101, 102, 103]);
    expect(tasks.map((task) => task.taskNumber).toList(), [1, 2, 3]);
  });

  test(
    'AC-114 insertion, deletion, and invalid reorder retain contiguous numbers',
    () async {
      await dataSource.reorderMissionTasks(7, [103, 101, 102]);
      final db = await sqliteService.database;

      db.execute('DELETE FROM mission_tasks WHERE id = 101');
      db.execute('''
      INSERT INTO mission_tasks (mission_id, mosque_id) VALUES (7, 6)
    ''');

      var tasks = await dataSource.getMissionTasks(7, limit: null);
      expect(tasks.map((task) => task.id).toList(), [103, 102, 203]);
      expect(tasks.map((task) => task.taskNumber).toList(), [1, 2, 3]);

      db.execute('UPDATE mission_tasks SET is_deleted = 1 WHERE id = 102');
      tasks = await dataSource.getMissionTasks(7, limit: null);
      expect(tasks.map((task) => task.id).toList(), [103, 203]);
      expect(tasks.map((task) => task.taskNumber).toList(), [1, 2]);

      await expectLater(
        dataSource.reorderMissionTasks(7, [103]),
        throwsA(isA<ArgumentError>()),
      );
      tasks = await dataSource.getMissionTasks(7, limit: null);
      expect(tasks.map((task) => task.id).toList(), [103, 203]);
      expect(tasks.map((task) => task.taskNumber).toList(), [1, 2]);
    },
  );

  test(
    'AC-019 creates and edits mosque tasks with status and delivery updates',
    () async {
      final repository = ExecutionRepositoryImpl(localDataSource: dataSource);
      final cubit = MissionTasksCubit(
        getMissionTasksUseCase: GetMissionTasksUseCase(repository),
        reorderMissionTasksUseCase: ReorderMissionTasksUseCase(repository),
        createMissionTaskUseCase: CreateMissionTaskUseCase(repository),
        updateMissionTaskUseCase: UpdateMissionTaskUseCase(repository),
        getMissionTaskDetailsUseCase: GetMissionTaskDetailsUseCase(repository),
        updateMissionTaskStatusUseCase: UpdateMissionTaskStatusUseCase(
          repository,
        ),
        updateMissionTaskDeliveredQuantitiesUseCase:
            UpdateMissionTaskDeliveredQuantitiesUseCase(repository),
      );

      try {
        final now = DateTime.utc(2026, 1, 1);
        final task = MissionTaskEntity(
          id: 0,
          missionId: 7,
          mosqueId: 6,
          priority: 'normal',
          carpetArea: 25,
          insulationArea: 10,
          glueCount: 3,
          deliveredCarpetArea: 0,
          deliveredInsulationArea: 0,
          deliveredGlueCount: 0,
          taskNumber: 0,
          taskStatus: MissionTaskStatus.pending,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        );

        expect(
          await cubit.createMissionTask(task, successMessage: 'saved'),
          isTrue,
        );
        final created = (await dataSource.getMissionTasks(7, limit: null)).last;
        expect(created.taskNumber, 4);
        expect(created.carpetArea, 25);

        final updated = created.copyWith(
          mosqueId: 5,
          priority: 'important',
          carpetArea: 30,
        );
        expect(
          await cubit.updateMissionTask(updated, successMessage: 'saved'),
          isTrue,
        );
        expect(
          await cubit.createMissionTask(
            task.copyWith(carpetArea: -1),
            successMessage: 'saved',
          ),
          isFalse,
        );
        expect(cubit.state, isA<MissionTasksError>());
        expect((await dataSource.getMissionTasks(7, limit: null)).length, 4);
        expect(
          await cubit.createMissionTask(
            task.copyWith(insulationArea: -1),
            successMessage: 'saved',
          ),
          isFalse,
        );
        expect(
          await cubit.createMissionTask(
            task.copyWith(glueCount: -1),
            successMessage: 'saved',
          ),
          isFalse,
        );
        expect(
          await cubit.updateTaskDeliveredQuantities(
            created.id,
            -1,
            4,
            2,
            successMessage: 'saved',
          ),
          isFalse,
        );
        var afterInvalidDelivery = await dataSource.getMissionTaskDetails(
          created.id,
        );
        expect(afterInvalidDelivery.deliveredCarpetArea, 0);
        expect(afterInvalidDelivery.deliveredInsulationArea, 0);
        expect(afterInvalidDelivery.deliveredGlueCount, 0);
        expect(
          await cubit.updateTaskDeliveredQuantities(
            created.id,
            0,
            double.infinity,
            2,
            successMessage: 'saved',
          ),
          isFalse,
        );
        expect(
          await cubit.updateTaskDeliveredQuantities(
            created.id,
            0,
            0,
            -1,
            successMessage: 'saved',
          ),
          isFalse,
        );
        expect(
          await cubit.updateTaskDeliveredQuantities(
            created.id,
            31,
            10,
            3,
            successMessage: 'saved',
          ),
          isFalse,
        );
        expect(
          await cubit.updateTaskDeliveredQuantities(
            created.id,
            30,
            11,
            3,
            successMessage: 'saved',
          ),
          isFalse,
        );
        expect(
          await cubit.updateTaskDeliveredQuantities(
            created.id,
            30,
            10,
            4,
            successMessage: 'saved',
          ),
          isFalse,
        );
        expect(
          await cubit.updateTaskStatus(
            created.id,
            MissionTaskStatus.completed.name,
            successMessage: 'saved',
          ),
          isFalse,
        );
        expect(
          await cubit.updateTaskStatus(
            created.id,
            'unknown',
            successMessage: 'saved',
          ),
          isFalse,
        );
        afterInvalidDelivery = await dataSource.getMissionTaskDetails(
          created.id,
        );
        expect(afterInvalidDelivery.taskStatus, MissionTaskStatus.pending);
        await cubit.updateTaskStatus(
          created.id,
          MissionTaskStatus.inProgress.name,
          successMessage: 'saved',
        );
        await cubit.updateTaskDeliveredQuantities(
          created.id,
          12,
          4,
          2,
          successMessage: 'saved',
        );

        final persisted = (await dataSource.getMissionTasks(
          7,
          limit: null,
        )).last;
        expect(persisted.mosqueId, 5);
        expect(persisted.priority, 'important');
        expect(persisted.carpetArea, 30);
        expect(persisted.taskStatus, MissionTaskStatus.inProgress);
        expect(persisted.deliveredCarpetArea, 12);
        expect(persisted.deliveredInsulationArea, 4);
        expect(persisted.deliveredGlueCount, 2);
      } finally {
        await cubit.close();
      }
    },
  );
}
