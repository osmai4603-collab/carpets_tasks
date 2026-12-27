import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:equatable/equatable.dart';

enum TransportersStatus {
  initial,
  loading,
  success,
  failure,
  addSuccess,
  updateSuccess,
  deleteSuccess,
}

class TransportersState extends Equatable {
  final List<TransporterEntity> transporters;
  final TransportersStatus status;
  final String? errorMessage;

  const TransportersState({
    this.transporters = const [],
    this.status = TransportersStatus.initial,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [transporters, status, errorMessage];

  bool get isLoading => status == TransportersStatus.loading;
  bool get isError => status == TransportersStatus.failure;
  bool get isSuccess => status == TransportersStatus.success;

  TransportersState copyWith({
    List<TransporterEntity>? transporters,
    TransportersStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TransportersState(
      transporters: transporters ?? this.transporters,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  TransportersState toLoading() {
    return copyWith(status: TransportersStatus.loading);
  }

  TransportersState toSuccess(List<TransporterEntity> transporters) {
    return copyWith(
      transporters: transporters,
      status: TransportersStatus.success,
      clearError: true,
    );
  }

  TransportersState toError(String errorMessage) {
    return copyWith(
      status: TransportersStatus.failure,
      errorMessage: errorMessage,
    );
  }

  TransportersState addItem(TransporterEntity item) {
    return copyWith(
      transporters: [item, ...transporters],
      status: TransportersStatus.addSuccess,
      clearError: true,
    );
  }

  TransportersState updateItem(TransporterEntity updatedItem) {
    final updatedList = transporters.map((t) => t.id == updatedItem.id ? updatedItem : t).toList();
    return copyWith(
      transporters: updatedList,
      status: TransportersStatus.updateSuccess,
      clearError: true,
    );
  }

  TransportersState removeItem(int id) {
    final updatedList = transporters.where((t) => t.id != id).toList();
    return copyWith(
      transporters: updatedList,
      status: TransportersStatus.deleteSuccess,
      clearError: true,
    );
  }
}
