import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../entities/media_entity.dart';
import '../repositories/execution_repository.dart';

class GetMosqueMediaUseCase {
  final ExecutionRepository repository;

  GetMosqueMediaUseCase(this.repository);

  Future<Either<Failure, List<MediaEntity>>> call(GetMosqueMediaParams params) {
    return repository.getMosqueMedia(
      params.mosqueId,
      missionTaskId: params.missionTaskId,
      limit: params.limit,
      offset: params.offset,
    );
  }
}

class GetMosqueMediaParams extends Equatable {
  final int mosqueId;
  final int? missionTaskId;
  final int limit;
  final int offset;

  const GetMosqueMediaParams({
    required this.mosqueId,
    this.missionTaskId,
    this.limit = 20,
    this.offset = 0,
  });

  @override
  List<Object?> get props => [mosqueId, missionTaskId, limit, offset];
}

class AddMediaUseCase {
  final ExecutionRepository repository;

  AddMediaUseCase(this.repository);

  Future<Either<Failure, MediaEntity>> call(MediaEntity media) {
    return repository.addMedia(media);
  }
}

class DeleteMediaUseCase {
  final ExecutionRepository repository;

  DeleteMediaUseCase(this.repository);

  Future<Either<Failure, void>> call(int mediaId) {
    return repository.deleteMedia(mediaId);
  }
}
