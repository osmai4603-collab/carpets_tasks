part of 'purchases_cubit.dart';

abstract class PurchasesState extends Equatable {
  const PurchasesState();

  @override
  List<Object> get props => [];
}

class PurchasesInitial extends PurchasesState {}

class PurchasesLoading extends PurchasesState {}

class PurchasesLoaded extends PurchasesState {
  final List<PurchaseEntity> purchases;

  const PurchasesLoaded(this.purchases);

  @override
  List<Object> get props => [purchases];
}

class PurchasesError extends PurchasesState {
  final String message;

  const PurchasesError(this.message);

  @override
  List<Object> get props => [message];
}
