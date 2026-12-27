import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/mission_task_usecases.dart';
import 'mission_tasks_state.dart';

class MissionTasksCubit extends Cubit<MissionTasksState> {
  final GetMissionTasksUseCase getMissionTasksUseCase;
  final GetMissionTaskDetailsUseCase getMissionTaskDetailsUseCase;
  final UpdateMissionTaskStatusUseCase updateMissionTaskStatusUseCase;
  final UpdateMissionTaskDeliveredQuantitiesUseCase updateMissionTaskDeliveredQuantitiesUseCase;

  MissionTasksCubit({
    required this.getMissionTasksUseCase,
    required this.getMissionTaskDetailsUseCase,
    required this.updateMissionTaskStatusUseCase,
    required this.updateMissionTaskDeliveredQuantitiesUseCase,
  }) : super(MissionTasksInitial());

  Future<void> fetchMissionTasks(int missionId, {int limit = 20, int offset = 0}) async {
    emit(MissionTasksLoading());
    final result = await getMissionTasksUseCase(
      GetMissionTasksParams(missionId: missionId, limit: limit, offset: offset),
    );
    result.fold(
      (failure) => emit(MissionTasksError(message: failure.message)),
      (tasks) => emit(MissionTasksLoaded(tasks: tasks)),
    );
  }

  Future<void> updateTaskStatus(int taskId, String status) async {
    emit(MissionTasksLoading());
    final result = await updateMissionTaskStatusUseCase(
      UpdateMissionTaskStatusParams(taskId: taskId, status: status),
    );
    result.fold(
      (failure) => emit(MissionTasksError(message: failure.message)),
      (_) => emit(const MissionTaskOperationSuccess(message: 'Task status updated successfully')),
    );
  }

  Future<void> updateTaskDeliveredQuantities(
      int taskId, double carpetArea, double insulationArea, int glueCount) async {
    emit(MissionTasksLoading());
    final result = await updateMissionTaskDeliveredQuantitiesUseCase(
      UpdateMissionTaskDeliveredQuantitiesParams(
        taskId: taskId,
        carpetArea: carpetArea,
        insulationArea: insulationArea,
        glueCount: glueCount,
      ),
    );
    result.fold(
      (failure) => emit(MissionTasksError(message: failure.message)),
      (_) => emit(const MissionTaskOperationSuccess(message: 'Quantities updated successfully')),
    );
  }
}
