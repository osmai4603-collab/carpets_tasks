import 'package:equatable/equatable.dart';
import '../../../../core/enums/worker_transaction_type_enum.dart';

class WorkerTransactionEntity extends Equatable {
  final int? id;
  final int workerId;
  final int missionId;
  final WorkerTransactionTypeEnum type;
  final double amount;
  final String currencyCode;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isDeleted;

  const WorkerTransactionEntity({
    this.id,
    required this.workerId,
    required this.missionId,
    required this.type,
    required this.amount,
    this.currencyCode = 'YER',
    this.description,
    this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
  });

  WorkerTransactionEntity copyWith({
    int? id,
    int? workerId,
    int? missionId,
    WorkerTransactionTypeEnum? type,
    double? amount,
    String? currencyCode,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return WorkerTransactionEntity(
      id: id ?? this.id,
      workerId: workerId ?? this.workerId,
      missionId: missionId ?? this.missionId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      currencyCode: currencyCode ?? this.currencyCode,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  List<Object?> get props => [
        id,
        workerId,
        missionId,
        type,
        amount,
        currencyCode,
        description,
        createdAt,
        updatedAt,
        isDeleted,
      ];
}
