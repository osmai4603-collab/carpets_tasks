import 'package:equatable/equatable.dart';

class DonorReconciliationEntity extends Equatable {
  final int id;
  final int missionId;
  final String missionTitle;
  final double missionDonorsAmount;
  final double? receivedAmount;
  final String currencyCode;
  final String referenceSource;
  final String comparisonSource;
  final String status;
  final String? reviewNote;
  final String createdAt;

  const DonorReconciliationEntity({
    required this.id,
    required this.missionId,
    required this.missionTitle,
    required this.missionDonorsAmount,
    required this.receivedAmount,
    this.currencyCode = 'YER',
    required this.referenceSource,
    required this.comparisonSource,
    required this.status,
    required this.reviewNote,
    required this.createdAt,
  });

  bool get isMismatch =>
      receivedAmount == null ||
      (missionDonorsAmount - receivedAmount!).abs() > 0.000001;

  @override
  List<Object?> get props => [
    id,
    missionId,
    missionTitle,
    missionDonorsAmount,
    receivedAmount,
    currencyCode,
    referenceSource,
    comparisonSource,
    status,
    reviewNote,
    createdAt,
  ];
}
