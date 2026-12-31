import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/media_entity.dart';
import '../../domain/usecases/media_usecases.dart';
import '../../data/services/media_capture_service.dart';
import '../../data/services/media_storage_service.dart';
import 'media_state.dart';

class MediaCubit extends Cubit<MediaState> {
  final GetMosqueMediaUseCase getMosqueMediaUseCase;
  final AddMediaUseCase addMediaUseCase;
  final DeleteMediaUseCase deleteMediaUseCase;
  final MediaStorageService mediaStorageService;

  MediaCubit({
    required this.getMosqueMediaUseCase,
    required this.addMediaUseCase,
    required this.deleteMediaUseCase,
    required this.mediaStorageService,
  }) : super(MediaInitial());

  Future<void> fetchMosqueMedia(
    int mosqueId, {
    int? missionTaskId,
    int limit = 20,
    int offset = 0,
  }) async {
    emit(MediaLoading());
    final result = await getMosqueMediaUseCase(
      GetMosqueMediaParams(
        mosqueId: mosqueId,
        missionTaskId: missionTaskId,
        limit: limit,
        offset: offset,
      ),
    );
    result.fold(
      (failure) => emit(MediaError(message: failure.message)),
      (mediaList) => emit(MediaLoaded(mediaList: mediaList)),
    );
  }

  Future<void> addPickedMedia(CapturedMedia capturedMedia) async {
    emit(MediaLoading());
    try {
      final request = capturedMedia.request;
      final now = DateTime.now();
      final storedFiles = await mediaStorageService.savePickedFile(
        pickedFile: capturedMedia.file,
        type: request.type,
        captureToken: request.captureToken,
        watermark: request.watermark,
      );
      final media = MediaEntity(
        id: 0,
        mosqueId: request.mosqueId,
        type: request.type,
        filePath: storedFiles.filePath,
        originalFilePath: storedFiles.originalFilePath,
        missionTaskId: request.missionTaskId,
        captureToken: request.captureToken,
        caption: request.caption,
        createdAt: now,
        updatedAt: now,
        isDeleted: false,
      );
      final result = await addMediaUseCase(media);
      await result.fold(
        (failure) async {
          try {
            await mediaStorageService.deleteFiles(media);
            emit(MediaError(message: failure.message));
          } catch (cleanupError) {
            emit(
              MediaError(
                message:
                    '${failure.message}; media cleanup failed: '
                    '$cleanupError',
              ),
            );
          }
        },
        (_) async =>
            emit(const MediaOperationSuccess(message: 'mediaAddedSuccess')),
      );
    } catch (error) {
      emit(
        MediaError(
          message: error.toString(),
          localizedMessageKey: error is InsufficientMediaStorageException
              ? 'mediaInsufficientStorage'
              : 'mediaSaveFailed',
        ),
      );
    }
  }

  Future<void> deleteMedia(MediaEntity media) async {
    emit(MediaLoading());
    try {
      final result = await deleteMediaUseCase(media.id);
      await result.fold(
        (failure) async => emit(MediaError(message: failure.message)),
        (_) async {
          try {
            final stagedDeletion = await mediaStorageService
                .stageFilesForDeletion(media);
            await mediaStorageService.finalizeStagedDeletion(stagedDeletion);
            emit(const MediaOperationSuccess(message: 'mediaDeletedSuccess'));
          } catch (error) {
            emit(
              MediaError(
                message: error.toString(),
                localizedMessageKey: 'mediaDeleteFailed',
              ),
            );
          }
        },
      );
    } catch (error) {
      emit(
        MediaError(
          message: error.toString(),
          localizedMessageKey: 'mediaDeleteFailed',
        ),
      );
    }
  }
}
