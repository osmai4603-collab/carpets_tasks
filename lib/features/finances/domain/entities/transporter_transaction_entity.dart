import 'package:equatable/equatable.dart';

class TransporterTransactionEntity extends Equatable {
  final int? id;
  final int transporterId;
  final int missionId;
  final String type;
  final double amount;
  final String currencyCode;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isDeleted;

  const TransporterTransactionEntity({
    this.id,
    required this.transporterId,
    required this.missionId,
    required this.type,
    required this.amount,
    this.currencyCode = 'YER',
    this.description,
    this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
  });

  TransporterTransactionEntity copyWith({
    int? id,
    int? transporterId,
    int? missionId,
    String? type,
    double? amount,
    String? currencyCode,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return TransporterTransactionEntity(
      id: id ?? this.id,
      transporterId: transporterId ?? this.transporterId,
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
        transporterId,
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
