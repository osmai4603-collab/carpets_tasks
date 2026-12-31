import 'dart:io';

import 'package:carpets_tasks/core/enums/media_type_enum.dart';
import 'package:carpets_tasks/core/errors/failure.dart';
import 'package:carpets_tasks/features/execution/data/services/media_storage_service.dart';
import 'package:carpets_tasks/features/execution/domain/entities/media_entity.dart';
import 'package:carpets_tasks/features/execution/domain/usecases/media_usecases.dart';
import 'package:carpets_tasks/features/execution/presentation/cubit/media_cubit.dart';
import 'package:carpets_tasks/features/execution/presentation/cubit/media_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetMosqueMediaUseCase extends Mock implements GetMosqueMediaUseCase {}

class MockAddMediaUseCase extends Mock implements AddMediaUseCase {}

class MockDeleteMediaUseCase extends Mock implements DeleteMediaUseCase {}

void main() {
  late Directory scratch;
  late Directory mediaDirectory;
  late MockDeleteMediaUseCase deleteMediaUseCase;
  late MediaStorageService mediaStorageService;
  late MediaEntity media;

  setUp(() async {
    scratch = await Directory.systemTemp.createTemp('media_cubit_test_');
    mediaDirectory = Directory('${scratch.path}/media');
    await mediaDirectory.create();
    final original = File('${mediaDirectory.path}/original.jpg');
    final derivative = File('${mediaDirectory.path}/watermarked.png');
    await original.writeAsBytes([1, 2, 3]);
    await derivative.writeAsBytes([4, 5, 6]);
    media = MediaEntity(
      id: 1,
      mosqueId: 4,
      type: MediaTypeEnum.image,
      filePath: derivative.path,
      originalFilePath: original.path,
      missionTaskId: 9,
      captureToken: 'capture_01',
      caption: 'Field work',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      isDeleted: false,
    );
    deleteMediaUseCase = MockDeleteMediaUseCase();
    mediaStorageService = MediaStorageService(
      mediaDirectoryProvider: () async => mediaDirectory,
      availableBytesProvider: () async => null,
    );
  });

  tearDown(() async {
    await scratch.delete(recursive: true);
  });

  MediaCubit createCubit() {
    return MediaCubit(
      getMosqueMediaUseCase: MockGetMosqueMediaUseCase(),
      addMediaUseCase: MockAddMediaUseCase(),
      deleteMediaUseCase: deleteMediaUseCase,
      mediaStorageService: mediaStorageService,
    );
  }

  test(
    'database delete failure leaves original and derivative untouched',
    () async {
      when(
        () => deleteMediaUseCase(media.id),
      ).thenAnswer((_) async => Left(DatabaseFailure('Database unavailable')));
      final cubit = createCubit();

      await cubit.deleteMedia(media);

      expect(cubit.state, isA<MediaError>());
      expect(await File(media.filePath).exists(), isTrue);
      expect(await File(media.originalFilePath!).exists(), isTrue);
      await cubit.close();
    },
  );

  test('confirmed deletion removes original and derivative files', () async {
    when(
      () => deleteMediaUseCase(media.id),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
    final cubit = createCubit();

    await cubit.deleteMedia(media);

    expect(cubit.state, isA<MediaOperationSuccess>());
    expect(await File(media.filePath).exists(), isFalse);
    expect(await File(media.originalFilePath!).exists(), isFalse);
    await cubit.close();
  });
}
