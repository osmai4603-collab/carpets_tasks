import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/mission_task_worker_entity.dart';
import '../../domain/usecases/mission_task_worker_usecases.dart';
import 'task_workers_state.dart';

class TaskWorkersCubit extends Cubit<TaskWorkersState> {
  final GetTaskWorkersUseCase getTaskWorkersUseCase;
  final AssignWorkerToTaskUseCase assignWorkerToTaskUseCase;
  final UpdateWorkerAssignmentUseCase updateWorkerAssignmentUseCase;
  final RemoveWorkerFromTaskUseCase removeWorkerFromTaskUseCase;

  TaskWorkersCubit({
    required this.getTaskWorkersUseCase,
    required this.assignWorkerToTaskUseCase,
    required this.updateWorkerAssignmentUseCase,
    required this.removeWorkerFromTaskUseCase,
  }) : super(TaskWorkersInitial());

  Future<void> fetchTaskWorkers(
    int taskId, {
    int limit = 20,
    int offset = 0,
  }) async {
    emit(TaskWorkersLoading());
    final result = await getTaskWorkersUseCase(
      GetTaskWorkersParams(taskId: taskId, limit: limit, offset: offset),
    );
    result.fold(
      (failure) => emit(TaskWorkersError(message: failure.message)),
      (workers) => emit(TaskWorkersLoaded(workers: workers)),
    );
  }

  Future<void> assignWorker(MissionTaskWorkerEntity worker) async {
    emit(TaskWorkersLoading());
    final result = await assignWorkerToTaskUseCase(worker);
    result.fold(
      (failure) => emit(TaskWorkersError(message: failure.message)),
      (_) => emit(
        const TaskWorkerOperationSuccess(
          message: 'Worker assigned successfully',
        ),
      ),
    );
  }

  Future<void> updateAssignment(MissionTaskWorkerEntity worker) async {
    emit(TaskWorkersLoading());
    final result = await updateWorkerAssignmentUseCase(worker);
    result.fold(
      (failure) => emit(TaskWorkersError(message: failure.message)),
      (_) => emit(
        const TaskWorkerOperationSuccess(
          message: 'Worker assignment updated successfully',
        ),
      ),
    );
  }

  Future<void> removeWorker(int assignmentId) async {
    emit(TaskWorkersLoading());
    final result = await removeWorkerFromTaskUseCase(assignmentId);
    result.fold(
      (failure) => emit(TaskWorkersError(message: failure.message)),
      (_) => emit(
        const TaskWorkerOperationSuccess(
          message: 'Worker removed successfully',
        ),
      ),
    );
  }
}
