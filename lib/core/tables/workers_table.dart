final class WorkersTable {
  static const WorkersTable _instance = WorkersTable._internal();
  factory WorkersTable() => _instance;
  const WorkersTable._internal();

  final String tableName = 'workers';

  final String id = 'id';
  final String name = 'name';
  final String phone = 'phone';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    name,
    phone,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
