import 'package:carpets_tasks/core/enums/worker_transaction_type_enum.dart';

final class WorkerTransactionsTable {
  static const WorkerTransactionsTable _instance =
      WorkerTransactionsTable._internal();
  factory WorkerTransactionsTable() => _instance;
  const WorkerTransactionsTable._internal();

  final String tableName = 'worker_transactions';
  final String id = 'id';
  final String workerId = 'worker_id';
  final String missionId = 'mission_id';

  /// نوع المعاملة المالية للعامل (type).
  /// الحالات الممكنة معرفة في [WorkerTransactionTypeEnum]:
  /// - 'advance' : سلفة مالية (تخصم من مستحقات العامل)
  /// - 'earning' : استحقاق مالي (تضاف لحساب العامل كأجر عمل)
  final String type = 'type';
  final String amount = 'amount';
  final String currencyCode = 'currency_code';
  final String description = 'description';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    workerId,
    missionId,
    type,
    amount,
    currencyCode,
    description,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
