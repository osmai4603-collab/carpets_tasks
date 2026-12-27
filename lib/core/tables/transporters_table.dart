import 'package:carpets_tasks/core/enums/transporter_type_enum.dart';

final class TransportersTable {
  static const TransportersTable _instance = TransportersTable._internal();
  factory TransportersTable() => _instance;
  const TransportersTable._internal();

  final String tableName = 'transporters';

  final String id = 'id';
  final String name = 'name';
  final String phone = 'phone';

  /// نوع وسيلة النقل/الناقل (type).
  /// الحالات الممكنة معرفة في [TransporterTypeEnum]:
  /// - 'pickup' : ونيت (شاحنة صغيرة)
  /// - 'dina'   : دينا (شاحنة متوسطة)
  /// - 'trailer': تريلا (شاحنة ثقيلة)
  final String type = 'type';
  final String routes = 'routes';
  final String address = 'address';
  final String notes = 'notes';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    name,
    phone,
    type,
    routes,
    address,
    notes,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
