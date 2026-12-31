import 'package:equatable/equatable.dart';
import '../../../../core/enums/purchase_material_type.dart';

class PurchaseEntity extends Equatable {
  final int? id;
  final int missionId;
  final PurchaseMaterialType materialType;
  final double quantity;
  final double unitPrice;
  final double totalPrice;
  final String currencyCode;
  final String? supplierName;
  final String? notes;
  final DateTime purchaseDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isDeleted;

  const PurchaseEntity({
    this.id,
    required this.missionId,
    required this.materialType,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.currencyCode = 'YER',
    this.supplierName,
    this.notes,
    required this.purchaseDate,
    this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
  });

  PurchaseEntity copyWith({
    int? id,
    int? missionId,
    PurchaseMaterialType? materialType,
    double? quantity,
    double? unitPrice,
    double? totalPrice,
    String? supplierName,
    String? notes,
    DateTime? purchaseDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return PurchaseEntity(
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      materialType: materialType ?? this.materialType,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      supplierName: supplierName ?? this.supplierName,
      notes: notes ?? this.notes,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  List<Object?> get props => [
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
