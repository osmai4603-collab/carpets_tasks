import 'package:carpets_tasks/core/usecase/usecase.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/worker_usecases.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/workers_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WorkersCubit extends Cubit<WorkersState> {
  final GetWorkersUseCase _getWorkersUseCase;
  final AddWorkerUseCase _addWorkerUseCase;
  final UpdateWorkerUseCase _updateWorkerUseCase;
  final DeleteWorkerUseCase _deleteWorkerUseCase;

  WorkersCubit({
    required GetWorkersUseCase getWorkersUseCase,
    required AddWorkerUseCase addWorkerUseCase,
    required UpdateWorkerUseCase updateWorkerUseCase,
    required DeleteWorkerUseCase deleteWorkerUseCase,
  })  : _getWorkersUseCase = getWorkersUseCase,
        _addWorkerUseCase = addWorkerUseCase,
        _updateWorkerUseCase = updateWorkerUseCase,
        _deleteWorkerUseCase = deleteWorkerUseCase,
        super(const WorkersState());

  Future<void> loadWorkers() async {
    emit(state.toLoading());
    final result = await _getWorkersUseCase(params: const NoParams());
    result.fold(
      (failure) => emit(state.toError(failure.message)),
      (workers) => emit(
        state.toSuccess(workers.where((worker) => !worker.isDeleted).toList()),
      ),
    );
  }

  Future<void> addWorker(WorkerEntity worker) async {
    emit(state.toLoading());
    final result = await _addWorkerUseCase(params: WorkerParams(worker: worker));
    result.fold(
      (failure) => emit(state.toError(failure.message)),
      (id) {
        final newWorker = worker.copyWith(id: id);
        emit(state.addItem(newWorker));
      },
    );
  }

  Future<void> updateWorker(WorkerEntity worker) async {
    emit(state.toLoading());
    final result = await _updateWorkerUseCase(params: WorkerParams(worker: worker));
    result.fold(
      (failure) => emit(state.toError(failure.message)),
      (_) => emit(state.updateItem(worker)),
    );
  }

  Future<void> deleteWorker(int id) async {
    emit(state.toLoading());
    final result = await _deleteWorkerUseCase(params: IdParams(id: id));
    result.fold(
      (failure) => emit(state.toError(failure.message)),
      (_) => emit(state.removeItem(id)),
    );
  }
}
