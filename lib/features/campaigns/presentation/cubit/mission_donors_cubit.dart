import 'package:bloc/bloc.dart';

import '../../domain/entities/mission_donor_entity.dart';
import '../../domain/usecases/mission_donor_usecases.dart';
import 'mission_donors_state.dart';

class MissionDonorsCubit extends Cubit<MissionDonorsState> {
  final GetMissionDonorsUseCase getMissionDonorsUseCase;
  final AddMissionDonorUseCase addMissionDonorUseCase;
  final DeleteMissionDonorUseCase deleteMissionDonorUseCase;

  MissionDonorsCubit({
    required this.getMissionDonorsUseCase,
    required this.addMissionDonorUseCase,
    required this.deleteMissionDonorUseCase,
  }) : super(MissionDonorsInitial());

  Future<void> fetchMissionDonors(int missionId) async {
    emit(MissionDonorsLoading());
    final failureOrMissionDonors = await getMissionDonorsUseCase(missionId);
    failureOrMissionDonors.fold(
      (failure) => emit(MissionDonorsError(message: failure.message)),
      (missionDonors) =>
          emit(MissionDonorsLoaded(missionDonors: missionDonors)),
    );
  }

  Future<void> addMissionDonor(MissionDonorEntity missionDonor) async {
    emit(MissionDonorsLoading());
    final failureOrId = await addMissionDonorUseCase(missionDonor);
    failureOrId.fold(
      (failure) => emit(MissionDonorsError(message: failure.message)),
      (_) {
        emit(
          const MissionDonorActionSuccess(
            message: 'missionDonorAddedSuccessBody',
          ),
        );
        fetchMissionDonors(missionDonor.missionId);
      },
    );
  }

  Future<void> deleteMissionDonor(int id, int missionId) async {
    emit(MissionDonorsLoading());
    final failureOrUnit = await deleteMissionDonorUseCase(id);
    failureOrUnit.fold(
      (failure) => emit(MissionDonorsError(message: failure.message)),
      (_) {
        emit(
          const MissionDonorActionSuccess(
            message: 'missionDonorDeletedSuccessBody',
          ),
        );
        fetchMissionDonors(missionId);
      },
    );
  }
}
