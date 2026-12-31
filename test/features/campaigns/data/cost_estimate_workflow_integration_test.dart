import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/enums/mission_status_enum.dart';
import 'package:carpets_tasks/features/campaigns/data/datasources/campaigns_local_datasource_impl.dart';
import 'package:carpets_tasks/features/campaigns/data/models/cost_estimate_model.dart';
import 'package:carpets_tasks/features/campaigns/data/models/mission_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late CampaignsLocalDataSourceImpl dataSource;

  setUp(() async {
    scratch = Directory(
      '${Directory.current.path}/.cost_estimate_test_${DateTime.now().microsecondsSinceEpoch}',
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
    dataSource = CampaignsLocalDataSourceImpl(sqliteService: sqliteService);
  });

  tearDown(() async {
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  test(
    'loads planned quantities and persists estimates without changing budget',
    () async {
      final now = DateTime.now().toIso8601String();
      final missionId = await dataSource.addMission(
        MissionModel(
          id: 0,
          title: 'Cost estimate campaign',
          status: MissionStatusEnum.surveying,
          installationPricePerMeter: 0,
          totalBudget: 98765,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        ),
      );

      final db = await sqliteService.database;
      db.execute(
        "INSERT INTO mosques (name, city, district, imam_name, imam_phone) "
        "VALUES ('Estimate mosque', 'Test city', 'Test district', 'Test imam', '000')",
      );
      final mosqueId = db.lastInsertRowId;
      db.execute(
        '''
      INSERT INTO mission_tasks
        (mission_id, mosque_id, carpet_area, insulation_area, glue_count)
      VALUES (?, ?, ?, ?, ?)
      ''',
        [missionId, mosqueId, 10.5, 8, 3],
      );
      db.execute(
        '''
      INSERT INTO mission_tasks
        (mission_id, mosque_id, carpet_area, insulation_area, glue_count, is_deleted)
      VALUES (?, ?, ?, ?, ?, 1)
      ''',
        [missionId, mosqueId, 100, 100, 100],
      );

      final quantities = await dataSource.getCostEstimateQuantities(missionId);
      expect(quantities.carpetArea, 10.5);
      expect(quantities.insulationArea, 8);
      expect(quantities.glueCount, 3);

      final estimateId = await dataSource.addCostEstimate(
        CostEstimateModel(
          id: 0,
          missionId: missionId,
          carpetPricePerMeter: 2,
          insulationPricePerMeter: 1.5,
          gluePricePerUnit: 4,
          installationPricePerMeter: 5,
          transportCost: 6,
          workerTransportCost: 7,
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
        ),
      );
      final savedEstimate = await dataSource.getCostEstimateByMissionId(
        missionId,
      );
      expect(savedEstimate?.id, estimateId);
      expect(savedEstimate?.transportCost, 6);

      await dataSource.updateCostEstimate(
        savedEstimate!.copyWith(carpetPricePerMeter: 3),
      );
      expect(
        (await dataSource.getCostEstimateByMissionId(
          missionId,
        ))?.carpetPricePerMeter,
        3,
      );
      expect((await dataSource.getMissionById(missionId)).totalBudget, 98765);
    },
  );
}
