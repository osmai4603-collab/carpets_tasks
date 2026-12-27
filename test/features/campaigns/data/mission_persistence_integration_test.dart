import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/enums/mission_status_enum.dart';
import 'package:carpets_tasks/features/campaigns/data/datasources/campaigns_local_datasource_impl.dart';
import 'package:carpets_tasks/features/campaigns/data/repositories/campaigns_repository_impl.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/mission_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/usecases/mission_usecases.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/missions_cubit.dart';
import 'package:carpets_tasks/features/campaigns/presentation/cubit/missions_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late CampaignsRepositoryImpl repository;
  late MissionsCubit cubit;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.mission_persistence_test_${DateTime.now().microsecondsSinceEpoch}',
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
    await sqliteService.database;

    repository = CampaignsRepositoryImpl(
      localDataSource: CampaignsLocalDataSourceImpl(
        sqliteService: sqliteService,
      ),
    );
    cubit = MissionsCubit(
      getMissionsUseCase: GetMissionsUseCase(repository),
      addMissionUseCase: AddMissionUseCase(repository),
      updateMissionUseCase: UpdateMissionUseCase(repository),
      deleteMissionUseCase: DeleteMissionUseCase(repository),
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

  test('persists campaign creation, status edits and soft deletion', () async {
    await cubit.fetchMissions();
    expect(cubit.state, const MissionsLoaded(missions: []));

    final now = DateTime.now().toIso8601String();
    await cubit.addMission(
      MissionEntity(
        id: 0,
        title: 'Persistent campaign',
        description: 'Campaign description',
        status: MissionStatusEnum.surveying,
        installationPricePerMeter: 0,
        totalBudget: 5000,
        createdAt: now,
        updatedAt: now,
        isDeleted: false,
      ),
    );
    await cubit.fetchMissions();

    final createdState = cubit.state as MissionsLoaded;
    expect(createdState.missions, hasLength(1));
    final created = createdState.missions.single;
    expect(created.id, greaterThan(0));
    expect(created.status, MissionStatusEnum.surveying);
    expect(created.totalBudget, 5000);

    await cubit.updateMission(
      MissionEntity(
        id: created.id,
        title: 'Updated campaign',
        description: created.description,
        status: MissionStatusEnum.estimating,
        installationPricePerMeter: created.installationPricePerMeter,
        totalBudget: created.totalBudget,
        receivedAmount: created.receivedAmount,
        startDate: created.startDate,
        endDate: created.endDate,
        createdAt: created.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
        isDeleted: false,
      ),
    );
    await cubit.fetchMissions();

    final updated = (cubit.state as MissionsLoaded).missions.single;
    expect(updated.title, 'Updated campaign');
    expect(updated.status, MissionStatusEnum.estimating);

    await cubit.deleteMission(created.id);
    await cubit.fetchMissions();
    expect((cubit.state as MissionsLoaded).missions, isEmpty);

    final retained = await sqliteService.query(
      table: 'missions',
      includeDeleted: true,
    );
    expect(retained, hasLength(1));
    expect(retained.single['is_deleted'], 1);
    expect(retained.single['status'], 'estimating');
  });
}
