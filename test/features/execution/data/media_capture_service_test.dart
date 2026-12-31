import 'dart:convert';
import 'dart:io';

import 'package:carpets_tasks/core/enums/media_type_enum.dart';
import 'package:carpets_tasks/features/execution/data/services/media_capture_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

class MockImagePicker extends Mock implements ImagePicker {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory scratch;
  late MockImagePicker imagePicker;
  late MediaCaptureService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    scratch = await Directory.systemTemp.createTemp('media_capture_test_');
    imagePicker = MockImagePicker();
    service = MediaCaptureService(imagePicker: imagePicker);
  });

  tearDown(() async {
    await scratch.delete(recursive: true);
  });

  MediaCaptureRequest request({MediaTypeEnum type = MediaTypeEnum.image}) {
    return MediaCaptureRequest(
      mosqueId: 4,
      mosqueName: 'Mosque',
      missionTaskId: 9,
      taskNumber: 7,
      type: type,
      caption: 'Field work',
      watermark: 'Mosque - date - Task 7',
      captureToken: 'capture_01',
    );
  }

  test('persists task context before opening the image picker', () async {
    final picked = XFile('${scratch.path}/picked.jpg');
    when(() => imagePicker.pickImage(source: ImageSource.camera)).thenAnswer((
      _,
    ) async {
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString('pending_media_capture'), isNotNull);
      return picked;
    });

    final result = await service.pickMedia(
      request: request(),
      source: MediaCaptureSource.camera,
    );

    expect(result?.file.path, picked.path);
    expect(result?.request.missionTaskId, 9);
    verify(() => imagePicker.pickImage(source: ImageSource.camera)).called(1);
  });

  test(
    'restores task context for a picker result after activity recreation',
    () async {
      final captureRequest = request(type: MediaTypeEnum.video);
      SharedPreferences.setMockInitialValues({
        'pending_media_capture': jsonEncode(captureRequest.toJson()),
      });
      final lostFile = XFile('${scratch.path}/lost.mp4');
      when(
        () => imagePicker.retrieveLostData(),
      ).thenAnswer((_) async => LostDataResponse(file: lostFile));

      final recovered = await service.retrieveLostMedia();

      expect(recovered?.file.path, lostFile.path);
      expect(recovered?.request.missionTaskId, 9);
      expect(recovered?.request.type, MediaTypeEnum.video);
      expect(recovered?.request.watermark, captureRequest.watermark);
    },
  );

  test('clears a pending picker request when the user cancels', () async {
    when(
      () => imagePicker.pickVideo(source: ImageSource.gallery),
    ).thenAnswer((_) async => null);

    final result = await service.pickMedia(
      request: request(type: MediaTypeEnum.video),
      source: MediaCaptureSource.gallery,
    );

    expect(result, isNull);
    expect(
      (await SharedPreferences.getInstance()).getString(
        'pending_media_capture',
      ),
      isNull,
    );
  });

  test(
    'clears stale request details when Android reports a picker failure',
    () async {
      SharedPreferences.setMockInitialValues({
        'pending_media_capture': jsonEncode(request().toJson()),
      });
      when(() => imagePicker.retrieveLostData()).thenAnswer(
        (_) async => LostDataResponse(
          exception: PlatformException(code: 'picker_failed'),
        ),
      );

      await expectLater(
        service.retrieveLostMedia(),
        throwsA(isA<PlatformException>()),
      );
      expect(
        (await SharedPreferences.getInstance()).getString(
          'pending_media_capture',
        ),
        isNull,
      );
    },
  );
}
