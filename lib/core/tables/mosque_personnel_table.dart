final class MosquePersonnelTable {
  static const MosquePersonnelTable _instance =
      MosquePersonnelTable._internal();
  factory MosquePersonnelTable() => _instance;
  const MosquePersonnelTable._internal();

  /// Table containing the imams and agents associated with each mosque.
  final String tableName = 'mosque_personnel';

  /// Auto-incrementing primary key for a personnel record.
  final String id = 'id';

  /// Foreign key to the mosque that owns this personnel record.
  final String mosqueId = 'mosque_id';

  /// Personnel role; the database restricts this to `imam` or `agent`.
  final String role = 'role';

  /// Required display name for the imam or agent.
  final String name = 'name';

  /// Optional contact phone number.
  final String phone = 'phone';

  /// Optional notes associated with this personnel record.
  final String notes = 'notes';

  /// Local timestamp when the record was created.
  final String createdAt = 'created_at';

  /// Local timestamp when the record was last updated.
  final String updatedAt = 'updated_at';

  /// Soft-delete flag; `0` is active and `1` is deleted.
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    mosqueId,
    role,
    name,
    phone,
    notes,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
