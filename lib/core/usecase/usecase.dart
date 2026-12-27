import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:carpets_tasks/core/errors/failure.dart';

abstract class Params extends Equatable {
  const Params();
  
  @override
  List<Object?> get props => [];
}

abstract class UseCase<T, ParamsType extends Params> {
  const UseCase();
  Future<Either<Failure, T>> call({required ParamsType params});
}

class NoParams extends Params {
  const NoParams();
}

class IdParams extends Params {
  final int id;
  const IdParams({required this.id});

  @override
  List<Object?> get props => [id];
}
