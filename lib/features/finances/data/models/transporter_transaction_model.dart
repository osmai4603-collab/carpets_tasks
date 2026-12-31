import '../../domain/entities/transporter_transaction_entity.dart';

class TransporterTransactionModel extends TransporterTransactionEntity {
  const TransporterTransactionModel({
    super.id,
    required super.transporterId,
    required super.missionId,
    required super.type,
    required super.amount,
    super.currencyCode,
    super.description,
    super.createdAt,
    super.updatedAt,
    super.isDeleted = false,
  });

  factory TransporterTransactionModel.fromJson(Map<String, dynamic> json) {
    return TransporterTransactionModel(
      id: json['id'] as int?,
      transporterId: json['transporter_id'] as int,
      missionId: json['mission_id'] as int,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      currencyCode: json['currency_code'] as String? ?? 'YER',
      description: json['description'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
      isDeleted: (json['is_deleted'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'transporter_id': transporterId,
      'mission_id': missionId,
      'type': type,
      'amount': amount,
      'currency_code': currencyCode,
      'description': description,
      'is_deleted': isDeleted ? 1 : 0,
    };
    if (id != null) map['id'] = id;
    if (createdAt != null) map['created_at'] = createdAt!.toIso8601String();
    if (updatedAt != null) map['updated_at'] = updatedAt!.toIso8601String();
    return map;
  }

  factory TransporterTransactionModel.fromEntity(TransporterTransactionEntity entity) {
    return TransporterTransactionModel(
      id: entity.id,
      transporterId: entity.transporterId,
      missionId: entity.missionId,
      type: entity.type,
      amount: entity.amount,
      currencyCode: entity.currencyCode,
      description: entity.description,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isDeleted: entity.isDeleted,
    );
  }
}
