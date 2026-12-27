import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/purchase_entity.dart';
import '../../domain/usecases/purchases_usecases.dart';

part 'purchases_state.dart';

class PurchasesCubit extends Cubit<PurchasesState> {
  final GetPurchasesUseCase _getPurchasesUseCase;
  final AddPurchaseUseCase _addPurchaseUseCase;
  final UpdatePurchaseUseCase _updatePurchaseUseCase;
  final DeletePurchaseUseCase _deletePurchaseUseCase;

  PurchasesCubit({
    required GetPurchasesUseCase getPurchasesUseCase,
    required AddPurchaseUseCase addPurchaseUseCase,
    required UpdatePurchaseUseCase updatePurchaseUseCase,
    required DeletePurchaseUseCase deletePurchaseUseCase,
  }) : _getPurchasesUseCase = getPurchasesUseCase,
       _addPurchaseUseCase = addPurchaseUseCase,
       _updatePurchaseUseCase = updatePurchaseUseCase,
       _deletePurchaseUseCase = deletePurchaseUseCase,
       super(PurchasesInitial());

  Future<void> getPurchases(
    int missionId, {
    int limit = 20,
    int offset = 0,
  }) async {
    emit(PurchasesLoading());
    final result = await _getPurchasesUseCase(
      params: GetPurchasesParams(
        missionId: missionId,
        limit: limit,
        offset: offset,
      ),
    );
    result.fold(
      (failure) => emit(PurchasesError(failure.message)),
      (purchases) => emit(PurchasesLoaded(purchases)),
    );
  }

  Future<void> addPurchase(PurchaseEntity purchase) async {
    emit(PurchasesLoading());
    final result = await _addPurchaseUseCase(
      params: AddPurchaseParams(purchase: purchase),
    );
    await result.fold(
      (failure) async => emit(PurchasesError(failure.message)),
      (_) async => await getPurchases(purchase.missionId),
    );
  }

  Future<void> updatePurchase(PurchaseEntity purchase) async {
    emit(PurchasesLoading());
    final result = await _updatePurchaseUseCase(
      params: UpdatePurchaseParams(purchase: purchase),
    );
    await result.fold(
      (failure) async => emit(PurchasesError(failure.message)),
      (_) async => await getPurchases(purchase.missionId),
    );
  }

  Future<void> deletePurchase(int id, int missionId) async {
    emit(PurchasesLoading());
    final result = await _deletePurchaseUseCase(
      params: DeletePurchaseParams(id: id),
    );
    await result.fold(
      (failure) async => emit(PurchasesError(failure.message)),
      (_) async => await getPurchases(missionId),
    );
  }
}
