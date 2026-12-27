import 'package:carpets_tasks/core/usecase/usecase.dart';
import 'package:carpets_tasks/features/human_resources/data/models/mosque_model.dart';
import 'package:carpets_tasks/features/human_resources/domain/entities/mosque_entity.dart';
import 'package:carpets_tasks/features/human_resources/domain/usecases/mosque_usecases.dart';
import 'package:carpets_tasks/features/human_resources/presentation/cubit/mosques_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MosquesCubit extends Cubit<MosquesState> {
  final GetMosquesUseCase _getMosquesUseCase;
  final AddMosqueUseCase _addMosqueUseCase;
  final UpdateMosqueUseCase _updateMosqueUseCase;
  final DeleteMosqueUseCase _deleteMosqueUseCase;

  MosquesCubit({
    required GetMosquesUseCase getMosquesUseCase,
    required AddMosqueUseCase addMosqueUseCase,
    required UpdateMosqueUseCase updateMosqueUseCase,
    required DeleteMosqueUseCase deleteMosqueUseCase,
  }) : _getMosquesUseCase = getMosquesUseCase,
       _addMosqueUseCase = addMosqueUseCase,
       _updateMosqueUseCase = updateMosqueUseCase,
       _deleteMosqueUseCase = deleteMosqueUseCase,
       super(const MosquesState());

  Future<void> loadMosques() async {
    emit(state.toLoading());
    final result = await _getMosquesUseCase(params: const NoParams());
    result.fold(
      (failure) => emit(state.toError(failure.message)),
      (mosques) => emit(state.toSuccess(mosques)),
    );
  }

  Future<void> addMosque(MosqueEntity mosque) async {
    emit(state.toLoading());
    final result = await _addMosqueUseCase(
      params: MosqueParams(mosque: mosque),
    );
    result.fold((failure) => emit(state.toError(failure.message)), (id) {
      final newMosque = mosque.copyWith(id: id);
      emit(state.addItem(newMosque));
    });
  }

  Future<void> updateMosque(MosqueEntity mosque) async {
    emit(state.toLoading());
    final result = await _updateMosqueUseCase(
      params: MosqueParams(mosque: mosque),
    );
    result.fold(
      (failure) => emit(state.toError(failure.message)),
      (_) => emit(state.updateItem(mosque)),
    );
  }

  Future<void> deleteMosque(int id) async {
    emit(state.toLoading());
    final result = await _deleteMosqueUseCase(params: IdParams(id: id));
    result.fold(
      (failure) => emit(state.toError(failure.message)),
      (_) => emit(state.removeItem(id)),
    );
  }
}
