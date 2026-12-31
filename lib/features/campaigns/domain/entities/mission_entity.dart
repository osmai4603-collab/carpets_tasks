import 'package:equatable/equatable.dart';

import '../../../../core/enums/mission_status_enum.dart';

class MissionEntity extends Equatable {
  final int id;
  final String title;
  final String? description;
  final MissionStatusEnum status;
  final double installationPricePerMeter;
  final double? totalBudget;
  final double? receivedAmount;
  final String currencyCode;
  final String? startDate;
  final String? endDate;
  final String createdAt;
  final String updatedAt;
  final bool isDeleted;

  const MissionEntity({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    required this.installationPricePerMeter,
    this.totalBudget,
    this.receivedAmount,
    this.currencyCode = 'YER',
    this.startDate,
    this.endDate,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        status,
        installationPricePerMeter,
        totalBudget,
        receivedAmount,
        currencyCode,
        startDate,
        endDate,
        createdAt,
        updatedAt,
        isDeleted,
      ];
}
