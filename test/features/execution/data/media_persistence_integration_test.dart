import 'dart:io';

import 'package:carpets_tasks/core/database/sqlite_service.dart';
import 'package:carpets_tasks/core/enums/media_type_enum.dart';
import 'package:carpets_tasks/features/execution/data/datasources/execution_local_datasource_impl.dart';
import 'package:carpets_tasks/features/execution/data/models/media_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late SqliteService sqliteService;
  late ExecutionLocalDataSourceImpl dataSource;

  setUp(() async {
    scratch = await Directory.systemTemp.createTemp('media_persistence_test_');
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
    final database = await sqliteService.database;
    database.execute("INSERT INTO missions (id, title) VALUES (1, 'Mission')");
    database.execute(
      "INSERT INTO mosques (id, name, city, district, imam_name, imam_phone) "
      "VALUES (4, 'Mosque', 'Sanaa', 'Center', 'Imam', '123')",
    );
    database.execute(
      'INSERT INTO mission_tasks (id, mission_id, mosque_id) VALUES (9, 1, 4)',
    );
    dataSource = ExecutionLocalDataSourceImpl(sqliteService: sqliteService);
  });

  tearDown(() async {
    await sqliteService.close();
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await scratch.delete(recursive: true);
  });

  test(
    'media record and both permanent file paths survive database reopen',
    () async {
      final mediaDirectory = Directory('${scratch.path}/media');
      await mediaDirectory.create();
      final original = File('${mediaDirectory.path}/original_capture.jpg');
      final derivative = File('${mediaDirectory.path}/watermarked_capture.png');
      await original.writeAsBytes([1, 2, 3]);
      await derivative.writeAsBytes([4, 5, 6]);
      final now = DateTime.utc(2026, 12, 31);
      final media = MediaModel(
        id: 0,
        mosqueId: 4,
        type: MediaTypeEnum.image,
        filePath: derivative.path,
        originalFilePath: original.path,
        missionTaskId: 9,
        captureToken: 'capture_01',
        caption: 'Completed carpet installation',
        createdAt: now,
        updatedAt: now,
        isDeleted: false,
      );

      final inserted = await dataSource.addMedia(media);
      expect(inserted.id, isPositive);
      await sqliteService.close();

      final persisted = await dataSource.getMosqueMedia(4, missionTaskId: 9);
      expect(persisted, hasLength(1));
      expect(persisted.single.missionTaskId, 9);
      expect(persisted.single.filePath, derivative.path);
      expect(persisted.single.originalFilePath, original.path);
      expect(persisted.single.captureToken, 'capture_01');
      expect(await File(persisted.single.filePath).readAsBytes(), [4, 5, 6]);
      expect(await File(persisted.single.originalFilePath!).readAsBytes(), [
        1,
        2,
        3,
      ]);
    },
  );
}
