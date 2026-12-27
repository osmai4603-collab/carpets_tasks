import 'package:carpets_tasks/core/usecase/usecase.dart';
import 'package:carpets_tasks/features/human_resources/data/models/transporter_model.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/transporter_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/transporter_usecases.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/transporters_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TransportersCubit extends Cubit<TransportersState> {
  final GetTransportersUseCase _getTransportersUseCase;
  final AddTransporterUseCase _addTransporterUseCase;
  final UpdateTransporterUseCase _updateTransporterUseCase;
  final DeleteTransporterUseCase _deleteTransporterUseCase;

  TransportersCubit({
    required GetTransportersUseCase getTransportersUseCase,
    required AddTransporterUseCase addTransporterUseCase,
    required UpdateTransporterUseCase updateTransporterUseCase,
    required DeleteTransporterUseCase deleteTransporterUseCase,
  }) : _getTransportersUseCase = getTransportersUseCase,
       _addTransporterUseCase = addTransporterUseCase,
       _updateTransporterUseCase = updateTransporterUseCase,
       _deleteTransporterUseCase = deleteTransporterUseCase,
       super(const TransportersState());

  Future<void> loadTransporters() async {
    emit(state.toLoading());
    final result = await _getTransportersUseCase(params: const NoParams());
    result.fold(
      (failure) => emit(state.toError(failure.message)),
      (transporters) => emit(
        state.toSuccess(
          transporters.where((transporter) => !transporter.isDeleted).toList(),
        ),
      ),
    );
  }

  Future<void> addTransporter(TransporterEntity transporter) async {
    emit(state.toLoading());
    final result = await _addTransporterUseCase(
      params: TransporterParams(transporter: transporter),
    );
    result.fold((failure) => emit(state.toError(failure.message)), (id) {
      final newTransporter = transporter is TransporterModel
          ? transporter.copyWith(id: id)
          : TransporterModel.fromEntity(transporter).copyWith(id: id);
      emit(state.addItem(newTransporter));
    });
  }

  Future<void> updateTransporter(TransporterEntity transporter) async {
    emit(state.toLoading());
    final result = await _updateTransporterUseCase(
      params: TransporterParams(transporter: transporter),
    );
    result.fold(
      (failure) => emit(state.toError(failure.message)),
      (_) => emit(state.updateItem(transporter)),
    );
  }

  Future<void> deleteTransporter(int id) async {
    emit(state.toLoading());
    final result = await _deleteTransporterUseCase(params: IdParams(id: id));
    result.fold(
      (failure) => emit(state.toError(failure.message)),
      (_) => emit(state.removeItem(id)),
    );
  }
}
