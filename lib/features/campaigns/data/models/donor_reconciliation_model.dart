import '../../../../core/tables/donor_reconciliations_table.dart';
import '../../domain/entities/donor_reconciliation_entity.dart';

class DonorReconciliationModel extends DonorReconciliationEntity {
  const DonorReconciliationModel({
    required super.id,
    required super.missionId,
    required super.missionTitle,
    required super.missionDonorsAmount,
    required super.receivedAmount,
    super.currencyCode,
    required super.referenceSource,
    required super.comparisonSource,
    required super.status,
    required super.reviewNote,
    required super.createdAt,
  });

  factory DonorReconciliationModel.fromJson(Map<String, Object?> json) {
    final table = DonorReconciliationsTable();
    return DonorReconciliationModel(
      id: json[table.id] as int,
      missionId: json[table.missionId] as int,
      missionTitle: json[table.missionTitle] as String,
      missionDonorsAmount: (json[table.missionDonorsAmount] as num).toDouble(),
      receivedAmount: (json[table.receivedAmount] as num?)?.toDouble(),
      currencyCode: json[table.currencyCode] as String? ?? 'YER',
      referenceSource: json[table.referenceSource] as String,
      comparisonSource: json[table.comparisonSource] as String,
      status: json[table.status] as String,
      reviewNote: json[table.reviewNote] as String?,
      createdAt: json[table.createdAt] as String,
    );
  }
}
