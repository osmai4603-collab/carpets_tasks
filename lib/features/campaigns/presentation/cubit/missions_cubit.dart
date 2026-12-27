import 'package:bloc/bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/mission_entity.dart';
import '../../domain/usecases/mission_usecases.dart';
import 'missions_state.dart';

class MissionsCubit extends Cubit<MissionsState> {
  final GetMissionsUseCase getMissionsUseCase;
  final AddMissionUseCase addMissionUseCase;
  final UpdateMissionUseCase updateMissionUseCase;
  final DeleteMissionUseCase deleteMissionUseCase;

  MissionsCubit({
    required this.getMissionsUseCase,
    required this.addMissionUseCase,
    required this.updateMissionUseCase,
    required this.deleteMissionUseCase,
  }) : super(MissionsInitial());

  Future<void> fetchMissions() async {
    emit(MissionsLoading());
    final failureOrMissions = await getMissionsUseCase(NoParams());
    failureOrMissions.fold(
      (failure) => emit(MissionsError(message: failure.message)),
      (missions) => emit(MissionsLoaded(missions: missions)),
    );
  }

  Future<void> addMission(MissionEntity mission) async {
    emit(MissionsLoading());
    final failureOrId = await addMissionUseCase(mission);
    failureOrId.fold(
      (failure) => emit(MissionsError(message: failure.message)),
      (_) {
        emit(const MissionActionSuccess(message: 'Mission added successfully'));
        fetchMissions();
      },
    );
  }

  Future<void> updateMission(MissionEntity mission) async {
    emit(MissionsLoading());
    final failureOrUnit = await updateMissionUseCase(mission);
    failureOrUnit.fold(
      (failure) => emit(MissionsError(message: failure.message)),
      (_) {
        emit(const MissionActionSuccess(message: 'Mission updated successfully'));
        fetchMissions();
      },
    );
  }

  Future<void> deleteMission(int id) async {
    emit(MissionsLoading());
    final failureOrUnit = await deleteMissionUseCase(id);
    failureOrUnit.fold(
      (failure) => emit(MissionsError(message: failure.message)),
      (_) {
        emit(const MissionActionSuccess(message: 'Mission deleted successfully'));
        fetchMissions();
      },
    );
  }
}
