import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../entities/purchase_entity.dart';
import '../repositories/finances_repository.dart';

class GetPurchasesUseCase {
  final FinancesRepository _repository;

  const GetPurchasesUseCase(this._repository);

  Future<Either<Failure, List<PurchaseEntity>>> call({required GetPurchasesParams params}) async {
    return await _repository.getPurchases(
      params.missionId,
      limit: params.limit,
      offset: params.offset,
    );
  }
}

class GetPurchasesParams extends Equatable {
  final int missionId;
  final int limit;
  final int offset;

  const GetPurchasesParams({
    required this.missionId,
    this.limit = 20,
    this.offset = 0,
  });

  @override
  List<Object?> get props => [missionId, limit, offset];
}

class AddPurchaseUseCase {
  final FinancesRepository _repository;

  const AddPurchaseUseCase(this._repository);

  Future<Either<Failure, int>> call({required AddPurchaseParams params}) async {
    return await _repository.addPurchase(params.purchase);
  }
}

class AddPurchaseParams extends Equatable {
  final PurchaseEntity purchase;

  const AddPurchaseParams({required this.purchase});

  @override
  List<Object?> get props => [purchase];
}

class UpdatePurchaseUseCase {
  final FinancesRepository _repository;

  const UpdatePurchaseUseCase(this._repository);

  Future<Either<Failure, void>> call({required UpdatePurchaseParams params}) async {
    return await _repository.updatePurchase(params.purchase);
  }
}

class UpdatePurchaseParams extends Equatable {
  final PurchaseEntity purchase;

  const UpdatePurchaseParams({required this.purchase});

  @override
  List<Object?> get props => [purchase];
}

class DeletePurchaseUseCase {
  final FinancesRepository _repository;

  const DeletePurchaseUseCase(this._repository);

  Future<Either<Failure, void>> call({required DeletePurchaseParams params}) async {
    return await _repository.deletePurchase(params.id);
  }
}

class DeletePurchaseParams extends Equatable {
  final int id;

  const DeletePurchaseParams({required this.id});

  @override
  List<Object?> get props => [id];
}
