import 'package:carpets_tasks/core/enums/app_enum.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';

sealed class WorkerTransactionTypeEnum extends AppEnum {
  const WorkerTransactionTypeEnum();

  static const advance = AdvanceWorkerTransactionType._();
  static const earning = EarningWorkerTransactionType._();

  static List<WorkerTransactionTypeEnum> get values => [
        advance,
        earning,
      ];

  static WorkerTransactionTypeEnum of(String name) {
    return values.firstWhere(
      (e) => e.name == name,
      orElse: () => throw ArgumentError('Unknown WorkerTransactionTypeEnum: $name'),
    );
  }
}

final class AdvanceWorkerTransactionType extends WorkerTransactionTypeEnum {
  const AdvanceWorkerTransactionType._();

  @override
  String get name => 'advance';

  @override
  int get index => 0;

  @override
  String displayName(AppLocalizations localization) =>
      localization.transactionAdvance;
}

final class EarningWorkerTransactionType extends WorkerTransactionTypeEnum {
  const EarningWorkerTransactionType._();

  @override
  String get name => 'earning';

  @override
  int get index => 1;

  @override
  String displayName(AppLocalizations localization) =>
      localization.transactionEarning;
}
