import 'package:equatable/equatable.dart';

class CostEstimateEntity extends Equatable {
  final int id;
  final int missionId;
  final double carpetPricePerMeter;
  final double insulationPricePerMeter;
  final double gluePricePerUnit;
  final double installationPricePerMeter;
  final double transportCost;
  final double workerTransportCost;
  final String currencyCode;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  final bool isDeleted;

  const CostEstimateEntity({
    required this.id,
    required this.missionId,
    required this.carpetPricePerMeter,
    required this.insulationPricePerMeter,
    required this.gluePricePerUnit,
    required this.installationPricePerMeter,
    required this.transportCost,
    required this.workerTransportCost,
    this.currencyCode = 'YER',
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        missionId,
        carpetPricePerMeter,
        insulationPricePerMeter,
        gluePricePerUnit,
        installationPricePerMeter,
        transportCost,
        workerTransportCost,
        currencyCode,
        notes,
        createdAt,
        updatedAt,
        isDeleted,
      ];
}
