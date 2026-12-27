import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/media_entity.dart';
import '../../domain/usecases/media_usecases.dart';
import 'media_state.dart';

class MediaCubit extends Cubit<MediaState> {
  final GetMosqueMediaUseCase getMosqueMediaUseCase;
  final AddMediaUseCase addMediaUseCase;
  final DeleteMediaUseCase deleteMediaUseCase;

  MediaCubit({
    required this.getMosqueMediaUseCase,
    required this.addMediaUseCase,
    required this.deleteMediaUseCase,
  }) : super(MediaInitial());

  Future<void> fetchMosqueMedia(int mosqueId, {int limit = 20, int offset = 0}) async {
    emit(MediaLoading());
    final result = await getMosqueMediaUseCase(
      GetMosqueMediaParams(mosqueId: mosqueId, limit: limit, offset: offset),
    );
    result.fold(
      (failure) => emit(MediaError(message: failure.message)),
      (mediaList) => emit(MediaLoaded(mediaList: mediaList)),
    );
  }

  Future<void> addMedia(MediaEntity media) async {
    emit(MediaLoading());
    final result = await addMediaUseCase(media);
    result.fold(
      (failure) => emit(MediaError(message: failure.message)),
      (_) => emit(const MediaOperationSuccess(message: 'Media added successfully')),
    );
  }

  Future<void> deleteMedia(int mediaId) async {
    emit(MediaLoading());
    final result = await deleteMediaUseCase(mediaId);
    result.fold(
      (failure) => emit(MediaError(message: failure.message)),
      (_) => emit(const MediaOperationSuccess(message: 'Media deleted successfully')),
    );
  }
}
