final class DonorsTable {
  static const DonorsTable _instance = DonorsTable._internal();
  factory DonorsTable() => _instance;
  const DonorsTable._internal();

  final String tableName = 'donors';

  final String id = 'id';
  final String name = 'name';
  final String phone = 'phone';
  final String notes = 'notes';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    name,
    phone,
    notes,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
