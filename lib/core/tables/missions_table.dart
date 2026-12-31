final class MissionsTable {
  static const MissionsTable _instance = MissionsTable._internal();
  factory MissionsTable() => _instance;
  const MissionsTable._internal();

  final String tableName = 'missions';

  final String id = 'id';
  final String title = 'title';
  final String description = 'description';

  /// قيم سير العمل الثماني، إضافة إلى `canceled` للتوافق مع البيانات القديمة.
  final String status = 'status';
  final String installationPricePerMeter = 'installation_price_per_meter';
  final String totalBudget = 'total_budget';
  final String receivedAmount = 'received_amount';
  final String currencyCode = 'currency_code';
  final String startDate = 'start_date';
  final String endDate = 'end_date';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    title,
    description,
    status,
    installationPricePerMeter,
    totalBudget,
    receivedAmount,
    currencyCode,
    startDate,
    endDate,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
