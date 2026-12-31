import 'package:equatable/equatable.dart';

class MissionDonorEntity extends Equatable {
  final int id;
  final int missionId;
  final int donorId;
  final double? contributionAmount;
  final String currencyCode;
  final String createdAt;
  final String updatedAt;
  final bool isDeleted;

  const MissionDonorEntity({
    required this.id,
    required this.missionId,
    required this.donorId,
    this.contributionAmount,
    this.currencyCode = 'YER',
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        missionId,
        donorId,
        contributionAmount,
        currencyCode,
        createdAt,
        updatedAt,
        isDeleted,
      ];
}
