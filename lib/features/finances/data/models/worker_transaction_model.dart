import '../../../../core/enums/worker_transaction_type_enum.dart';
import '../../domain/entities/worker_transaction_entity.dart';

class WorkerTransactionModel extends WorkerTransactionEntity {
  const WorkerTransactionModel({
    super.id,
    required super.workerId,
    required super.missionId,
    required super.type,
    required super.amount,
    super.currencyCode,
    super.description,
    super.createdAt,
    super.updatedAt,
    super.isDeleted = false,
  });

  factory WorkerTransactionModel.fromJson(Map<String, dynamic> json) {
    return WorkerTransactionModel(
      id: json['id'] as int?,
      workerId: json['worker_id'] as int,
      missionId: json['mission_id'] as int,
      type: WorkerTransactionTypeEnum.of(json['type'] as String),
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
      'worker_id': workerId,
      'mission_id': missionId,
      'type': type.name,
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

  factory WorkerTransactionModel.fromEntity(WorkerTransactionEntity entity) {
    return WorkerTransactionModel(
      id: entity.id,
      workerId: entity.workerId,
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
