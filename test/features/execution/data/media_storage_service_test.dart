import 'dart:io';
import 'dart:typed_data';

import 'package:carpets_tasks/core/enums/media_type_enum.dart';
import 'package:carpets_tasks/features/execution/data/services/media_storage_service.dart';
import 'package:carpets_tasks/features/execution/domain/entities/media_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:image_picker/image_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late Directory mediaDirectory;
  late File pickedFile;
  const sourceBytes = <int>[1, 2, 3, 4];

  setUp(() async {
    scratch = await Directory.systemTemp.createTemp('media_storage_test_');
    mediaDirectory = Directory('${scratch.path}/media');
    pickedFile = File('${scratch.path}/picked.png');
    await pickedFile.writeAsBytes(sourceBytes);
  });

  tearDown(() async {
    await scratch.delete(recursive: true);
  });

  MediaStorageService createService({
    Future<int?> Function()? availableBytesProvider,
    Future<Uint8List> Function(Uint8List, String)? watermarkRenderer,
  }) {
    return MediaStorageService(
      mediaDirectoryProvider: () async => mediaDirectory,
      availableBytesProvider: availableBytesProvider ?? () async => null,
      watermarkRenderer:
          watermarkRenderer ?? (bytes, _) async => Uint8List.fromList(bytes),
    );
  }

  test('saves an unchanged image original and a separate derivative', () async {
    final service = createService(
      watermarkRenderer: (bytes, watermark) async {
        expect(watermark, 'Mosque - date - Task 7');
        return Uint8List.fromList([...bytes, 5, 6]);
      },
    );

    final stored = await service.savePickedFile(
      pickedFile: XFile(pickedFile.path),
      type: MediaTypeEnum.image,
      captureToken: 'capture_01',
      watermark: 'Mosque - date - Task 7',
    );

    expect(await File(stored.originalFilePath).readAsBytes(), sourceBytes);
    expect(await File(stored.filePath).readAsBytes(), [...sourceBytes, 5, 6]);
    expect(stored.filePath, isNot(stored.originalFilePath));
    expect(await mediaDirectory.list().length, 2);
  });

  test(
    'renders an Arabic watermark without changing the source image',
    () async {
      final sourceImage = image.Image(width: 640, height: 400);
      image.fill(sourceImage, color: image.ColorRgb8(240, 240, 240));
      final arabicSourceBytes = Uint8List.fromList(
        image.encodePng(sourceImage),
      );
      await pickedFile.writeAsBytes(arabicSourceBytes);
      final service = MediaStorageService(
        mediaDirectoryProvider: () async => mediaDirectory,
        availableBytesProvider: () async => null,
      );

      final stored = await service.savePickedFile(
        pickedFile: XFile(pickedFile.path),
        type: MediaTypeEnum.image,
        captureToken: 'capture_arabic',
        watermark: 'مسجد الاختبار - 31/12/2026 - رقم المهمة 7',
      );

      final derivative = image.decodePng(
        await File(stored.filePath).readAsBytes(),
      );
      expect(derivative, isNotNull);
      expect(derivative!.width, sourceImage.width);
      expect(derivative.height, sourceImage.height);
      expect(derivative.getPixel(0, 399).r, lessThan(240));
      expect(
        await File(stored.originalFilePath).readAsBytes(),
        arabicSourceBytes,
      );
    },
  );

  test('stores video once without invoking the watermark renderer', () async {
    var watermarkCalls = 0;
    final service = createService(
      watermarkRenderer: (_, _) async {
        watermarkCalls++;
        throw StateError('Videos must not be watermarked');
      },
    );

    final stored = await service.savePickedFile(
      pickedFile: XFile(pickedFile.path),
      type: MediaTypeEnum.video,
      captureToken: 'capture_video',
      watermark: 'ignored',
    );

    expect(stored.filePath, stored.originalFilePath);
    expect(await File(stored.filePath).readAsBytes(), sourceBytes);
    expect(watermarkCalls, 0);
  });

  test(
    'rejects insufficient storage before creating permanent files',
    () async {
      final service = createService(
        availableBytesProvider: () async => 5,
        watermarkRenderer: (bytes, _) async =>
            Uint8List.fromList([...bytes, 5]),
      );

      await expectLater(
        service.savePickedFile(
          pickedFile: XFile(pickedFile.path),
          type: MediaTypeEnum.image,
          captureToken: 'capture_full',
          watermark: 'watermark',
        ),
        throwsA(isA<InsufficientMediaStorageException>()),
      );

      expect(await pickedFile.readAsBytes(), sourceBytes);
      expect(await mediaDirectory.list().isEmpty, isTrue);
    },
  );

  test('does not overwrite files when a capture token is reused', () async {
    final service = createService();
    final saved = await service.savePickedFile(
      pickedFile: XFile(pickedFile.path),
      type: MediaTypeEnum.video,
      captureToken: 'capture_duplicate',
      watermark: 'ignored',
    );

    await expectLater(
      service.savePickedFile(
        pickedFile: XFile(pickedFile.path),
        type: MediaTypeEnum.video,
        captureToken: 'capture_duplicate',
        watermark: 'ignored',
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(await File(saved.filePath).readAsBytes(), sourceBytes);
  });

  test(
    'stages deletion and can restore or finalize both image files',
    () async {
      final service = createService();
      final stored = await service.savePickedFile(
        pickedFile: XFile(pickedFile.path),
        type: MediaTypeEnum.image,
        captureToken: 'capture_delete',
        watermark: 'watermark',
      );
      final media = MediaEntity(
        id: 1,
        mosqueId: 1,
        type: MediaTypeEnum.image,
        filePath: stored.filePath,
        originalFilePath: stored.originalFilePath,
        missionTaskId: 9,
        captureToken: 'capture_delete',
        caption: '',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        isDeleted: false,
      );

      final staged = await service.stageFilesForDeletion(media);
      expect(await File(stored.filePath).exists(), isFalse);
      expect(await File(stored.originalFilePath).exists(), isFalse);
      await service.restoreStagedDeletion(staged);
      expect(await File(stored.filePath).exists(), isTrue);
      expect(await File(stored.originalFilePath).exists(), isTrue);

      final finalDeletion = await service.stageFilesForDeletion(media);
      await service.finalizeStagedDeletion(finalDeletion);
      expect(await File(stored.filePath).exists(), isFalse);
      expect(await File(stored.originalFilePath).exists(), isFalse);
    },
  );
}
