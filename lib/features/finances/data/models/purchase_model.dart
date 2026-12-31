import '../../domain/entities/purchase_entity.dart';
import '../../../../core/enums/purchase_material_type.dart';

class PurchaseModel extends PurchaseEntity {
  const PurchaseModel({
    super.id,
    required super.missionId,
    required super.materialType,
    required super.quantity,
    required super.unitPrice,
    required super.totalPrice,
    super.currencyCode,
    super.supplierName,
    super.notes,
    required super.purchaseDate,
    super.createdAt,
    super.updatedAt,
    super.isDeleted = false,
  });

  factory PurchaseModel.fromJson(Map<String, dynamic> json) {
    return PurchaseModel(
      id: json['id'] as int?,
      missionId: json['mission_id'] as int,
      materialType: PurchaseMaterialType.of(json['material_type'] as String),
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (json['unit_price'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
      currencyCode: json['currency_code'] as String? ?? 'YER',
      supplierName: json['supplier_name'] as String?,
      notes: json['notes'] as String?,
      purchaseDate: DateTime.parse(json['purchase_date'] as String),
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
      isDeleted: (json['is_deleted'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'mission_id': missionId,
      'material_type': materialType.name,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'currency_code': currencyCode,
      'supplier_name': supplierName,
      'notes': notes,
      'purchase_date': purchaseDate.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
    if (id != null) map['id'] = id;
    if (createdAt != null) map['created_at'] = createdAt!.toIso8601String();
    if (updatedAt != null) map['updated_at'] = updatedAt!.toIso8601String();
    return map;
  }

  factory PurchaseModel.fromEntity(PurchaseEntity entity) {
    return PurchaseModel(
      id: entity.id,
      missionId: entity.missionId,
      materialType: entity.materialType,
      quantity: entity.quantity,
      unitPrice: entity.unitPrice,
      totalPrice: entity.totalPrice,
      currencyCode: entity.currencyCode,
      supplierName: entity.supplierName,
      notes: entity.notes,
      purchaseDate: entity.purchaseDate,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isDeleted: entity.isDeleted,
    );
  }
}
