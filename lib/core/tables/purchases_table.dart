final class PurchasesTable {
  static const PurchasesTable _instance = PurchasesTable._internal();
  factory PurchasesTable() => _instance;
  const PurchasesTable._internal();

  final String tableName = 'purchases';

  final String id = 'id';
  final String missionId = 'mission_id';
  final String materialType = 'material_type';
  final String quantity = 'quantity';
  final String unitPrice = 'unit_price';
  final String totalPrice = 'total_price';
  final String currencyCode = 'currency_code';
  final String supplierName = 'supplier_name';
  final String notes = 'notes';
  final String purchaseDate = 'purchase_date';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    missionId,
    materialType,
    quantity,
    unitPrice,
    totalPrice,
    currencyCode,
    supplierName,
    notes,
    purchaseDate,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
