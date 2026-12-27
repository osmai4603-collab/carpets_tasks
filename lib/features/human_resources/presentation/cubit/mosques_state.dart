import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:equatable/equatable.dart';

enum MosquesStatus {
  initial,
  loading,
  success,
  failure,
  addSuccess,
  updateSuccess,
  deleteSuccess,
}

class MosquesState extends Equatable {
  final List<MosqueEntity> mosques;
  final MosquesStatus status;
  final String? errorMessage;

  const MosquesState({
    this.mosques = const [],
    this.status = MosquesStatus.initial,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [mosques, status, errorMessage];

  bool get isLoading => status == MosquesStatus.loading;
  bool get isError => status == MosquesStatus.failure;
  bool get isSuccess => status == MosquesStatus.success;

  MosquesState copyWith({
    List<MosqueEntity>? mosques,
    MosquesStatus? status,
    String? errorMessage,
  }) {
    return MosquesState(
      mosques: mosques ?? this.mosques,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  MosquesState toLoading() {
    return copyWith(status: MosquesStatus.loading);
  }

  MosquesState toSuccess(List<MosqueEntity> mosques) {
    return copyWith(
      mosques: mosques,
      status: MosquesStatus.success,
      errorMessage: null,
    );
  }

  MosquesState toError(String errorMessage) {
    return copyWith(
      status: MosquesStatus.failure,
      errorMessage: errorMessage,
    );
  }

  MosquesState addItem(MosqueEntity item) {
    return copyWith(
      mosques: [item, ...mosques],
      status: MosquesStatus.addSuccess,
      errorMessage: null,
    );
  }

  MosquesState updateItem(MosqueEntity updatedItem) {
    final updatedList = mosques.map((m) => m.id == updatedItem.id ? updatedItem : m).toList();
    return copyWith(
      mosques: updatedList,
      status: MosquesStatus.updateSuccess,
      errorMessage: null,
    );
  }

  MosquesState removeItem(int id) {
    final updatedList = mosques.where((m) => m.id != id).toList();
    return copyWith(
      mosques: updatedList,
      status: MosquesStatus.deleteSuccess,
      errorMessage: null,
    );
  }
}
