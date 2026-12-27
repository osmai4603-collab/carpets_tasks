import 'package:carpets_tasks/features/human_resources/domain/entities/worker_entity.dart';
import 'package:equatable/equatable.dart';

enum WorkersStatus {
  initial,
  loading,
  success,
  failure,
  addSuccess,
  updateSuccess,
  deleteSuccess,
}

class WorkersState extends Equatable {
  final List<WorkerEntity> workers;
  final WorkersStatus status;
  final String? errorMessage;

  const WorkersState({
    this.workers = const [],
    this.status = WorkersStatus.initial,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [workers, status, errorMessage];

  bool get isLoading => status == WorkersStatus.loading;
  bool get isError => status == WorkersStatus.failure;
  bool get isSuccess => status == WorkersStatus.success;

  WorkersState copyWith({
    List<WorkerEntity>? workers,
    WorkersStatus? status,
    String? errorMessage,
  }) {
    return WorkersState(
      workers: workers ?? this.workers,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  WorkersState toLoading() {
    return copyWith(status: WorkersStatus.loading);
  }

  WorkersState toSuccess(List<WorkerEntity> workers) {
    return copyWith(
      workers: workers,
      status: WorkersStatus.success,
      errorMessage: null,
    );
  }

  WorkersState toError(String errorMessage) {
    return copyWith(
      status: WorkersStatus.failure,
      errorMessage: errorMessage,
    );
  }

  WorkersState addItem(WorkerEntity item) {
    return copyWith(
      workers: [item, ...workers],
      status: WorkersStatus.addSuccess,
      errorMessage: null,
    );
  }

  WorkersState updateItem(WorkerEntity updatedItem) {
    final updatedList = workers.map((w) => w.id == updatedItem.id ? updatedItem : w).toList();
    return copyWith(
      workers: updatedList,
      status: WorkersStatus.updateSuccess,
      errorMessage: null,
    );
  }

  WorkersState removeItem(int id) {
    final updatedList = workers.where((w) => w.id != id).toList();
    return copyWith(
      workers: updatedList,
      status: WorkersStatus.deleteSuccess,
      errorMessage: null,
    );
  }
}
