import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../entities/financial_summary_entity.dart';
import '../repositories/finances_repository.dart';

class GetMissionFinancialSummaryUseCase {
  final FinancesRepository _repository;

  const GetMissionFinancialSummaryUseCase(this._repository);

  Future<Either<Failure, FinancialSummaryEntity>> call({required GetMissionFinancialSummaryParams params}) async {
    return await _repository.getMissionFinancialSummary(params.missionId);
  }
}

class GetMissionFinancialSummaryParams extends Equatable {
  final int missionId;

  const GetMissionFinancialSummaryParams({required this.missionId});

  @override
  List<Object?> get props => [missionId];
}
