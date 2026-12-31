final class TransporterTransactionsTable {
  static const TransporterTransactionsTable _instance =
      TransporterTransactionsTable._internal();
  factory TransporterTransactionsTable() => _instance;
  const TransporterTransactionsTable._internal();

  final String tableName = 'transporter_transactions';

  final String id = 'id';
  final String transporterId = 'transporter_id';
  final String missionId = 'mission_id';
  final String type = 'type';
  final String amount = 'amount';
  final String currencyCode = 'currency_code';
  final String description = 'description';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    transporterId,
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
