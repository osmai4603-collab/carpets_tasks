import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/enums/mosque_task_status.dart';
import '../../domain/entities/mission_task_entity.dart';
import '../../domain/usecases/mission_task_usecases.dart';
import 'mission_tasks_state.dart';

class MissionTasksCubit extends Cubit<MissionTasksState> {
  final GetMissionTasksUseCase getMissionTasksUseCase;
  final ReorderMissionTasksUseCase reorderMissionTasksUseCase;
  final CreateMissionTaskUseCase createMissionTaskUseCase;
  final UpdateMissionTaskUseCase updateMissionTaskUseCase;
  final GetMissionTaskDetailsUseCase getMissionTaskDetailsUseCase;
  final UpdateMissionTaskStatusUseCase updateMissionTaskStatusUseCase;
  final UpdateMissionTaskDeliveredQuantitiesUseCase
  updateMissionTaskDeliveredQuantitiesUseCase;

  MissionTasksCubit({
    required this.getMissionTasksUseCase,
    required this.reorderMissionTasksUseCase,
    required this.createMissionTaskUseCase,
    required this.updateMissionTaskUseCase,
    required this.getMissionTaskDetailsUseCase,
    required this.updateMissionTaskStatusUseCase,
    required this.updateMissionTaskDeliveredQuantitiesUseCase,
  }) : super(MissionTasksInitial());

  Future<void> fetchMissionTasks(
    int missionId, {
    int? limit = 20,
    int offset = 0,
  }) async {
    emit(MissionTasksLoading());
    final result = await getMissionTasksUseCase(
      GetMissionTasksParams(missionId: missionId, limit: limit, offset: offset),
    );
    result.fold(
      (failure) => emit(MissionTasksError(message: failure.message)),
      (tasks) => emit(MissionTasksLoaded(tasks: tasks)),
    );
  }

  Future<void> reorderMissionTasks(
    int missionId,
    List<int> orderedTaskIds, {
    required String successMessage,
  }) async {
    emit(MissionTasksLoading());
    final result = await reorderMissionTasksUseCase(
      ReorderMissionTasksParams(
        missionId: missionId,
        orderedTaskIds: orderedTaskIds,
      ),
    );
    result.fold(
      (failure) => emit(MissionTasksError(message: failure.message)),
      (_) => emit(MissionTaskOperationSuccess(message: successMessage)),
    );
  }

  Future<bool> createMissionTask(
    MissionTaskEntity task, {
    required String successMessage,
  }) async {
    if (!_hasValidTaskValues(task)) {
      emit(const MissionTasksError(message: 'Mission task values are invalid'));
      return false;
    }
    final result = await createMissionTaskUseCase(task);
    return result.fold(
      (failure) {
        emit(MissionTasksError(message: failure.message));
        return false;
      },
      (_) {
        emit(MissionTaskOperationSuccess(message: successMessage));
        return true;
      },
    );
  }

  Future<bool> updateMissionTask(
    MissionTaskEntity task, {
    required String successMessage,
  }) async {
    if (task.id <= 0 || !_hasValidTaskValues(task)) {
      emit(const MissionTasksError(message: 'Mission task values are invalid'));
      return false;
    }
    final result = await updateMissionTaskUseCase(task);
    return result.fold(
      (failure) {
        emit(MissionTasksError(message: failure.message));
        return false;
      },
      (_) {
        emit(MissionTaskOperationSuccess(message: successMessage));
        return true;
      },
    );
  }

  Future<bool> updateTaskStatus(
    int taskId,
    String status, {
    required String successMessage,
  }) async {
    if (!MissionTaskStatus.values.any((value) => value.name == status)) {
      emit(const MissionTasksError(message: 'Mission task status is invalid'));
      return false;
    }
    final details = await getMissionTaskDetailsUseCase(taskId);
    final canTransition = details.fold(
      (_) => false,
      (task) =>
          task.taskStatus == MissionTaskStatus.pending &&
              status == MissionTaskStatus.inProgress.name ||
          task.taskStatus == MissionTaskStatus.inProgress &&
              status == MissionTaskStatus.completed.name,
    );
    if (!canTransition) {
      emit(
        const MissionTasksError(
          message: 'Mission task status transition is invalid',
        ),
      );
      return false;
    }
    emit(MissionTasksLoading());
    final result = await updateMissionTaskStatusUseCase(
      UpdateMissionTaskStatusParams(taskId: taskId, status: status),
    );
    return result.fold(
      (failure) {
        emit(MissionTasksError(message: failure.message));
        return false;
      },
      (_) {
        emit(MissionTaskOperationSuccess(message: successMessage));
        return true;
      },
    );
  }

  Future<bool> updateTaskDeliveredQuantities(
    int taskId,
    double carpetArea,
    double insulationArea,
    int glueCount, {
    required String successMessage,
  }) async {
    if (!_isValidQuantity(carpetArea) ||
        !_isValidQuantity(insulationArea) ||
        glueCount < 0) {
      emit(
        const MissionTasksError(
          message: 'Delivered quantities must be non-negative values',
        ),
      );
      return false;
    }
    final details = await getMissionTaskDetailsUseCase(taskId);
    final exceedsPlanned = details.fold(
      (_) => true,
      (task) =>
          carpetArea > task.carpetArea ||
          insulationArea > task.insulationArea ||
          glueCount > task.glueCount,
    );
    if (exceedsPlanned) {
      emit(
        const MissionTasksError(
          message: 'Delivered quantities cannot exceed planned quantities',
        ),
      );
      return false;
    }
    emit(MissionTasksLoading());
    final result = await updateMissionTaskDeliveredQuantitiesUseCase(
      UpdateMissionTaskDeliveredQuantitiesParams(
        taskId: taskId,
        carpetArea: carpetArea,
        insulationArea: insulationArea,
        glueCount: glueCount,
      ),
    );
    return result.fold(
      (failure) {
        emit(MissionTasksError(message: failure.message));
        return false;
      },
      (_) {
        emit(MissionTaskOperationSuccess(message: successMessage));
        return true;
      },
    );
  }

  bool _hasValidTaskValues(MissionTaskEntity task) {
    return task.missionId > 0 &&
        task.mosqueId > 0 &&
        (task.priority == 'important' || task.priority == 'normal') &&
        _isValidQuantity(task.carpetArea) &&
        _isValidQuantity(task.insulationArea) &&
        task.glueCount >= 0 &&
        _isValidQuantity(task.deliveredCarpetArea) &&
        _isValidQuantity(task.deliveredInsulationArea) &&
        task.deliveredGlueCount >= 0 &&
        task.deliveredCarpetArea <= task.carpetArea &&
        task.deliveredInsulationArea <= task.insulationArea &&
        task.deliveredGlueCount <= task.glueCount;
  }

  bool _isValidQuantity(double value) => value.isFinite && value >= 0;
}
