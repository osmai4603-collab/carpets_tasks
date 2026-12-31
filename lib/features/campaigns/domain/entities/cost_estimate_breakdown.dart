import 'package:equatable/equatable.dart';

import 'cost_estimate_entity.dart';
import 'cost_estimate_quantities.dart';

class CostEstimateBreakdown extends Equatable {
  final double carpetCost;
  final double insulationCost;
  final double glueCost;
  final double installationCost;
  final double transportCost;
  final double workerTransportCost;

  const CostEstimateBreakdown({
    required this.carpetCost,
    required this.insulationCost,
    required this.glueCost,
    required this.installationCost,
    required this.transportCost,
    required this.workerTransportCost,
  });

  factory CostEstimateBreakdown.calculate({
    required CostEstimateEntity estimate,
    required CostEstimateQuantities quantities,
  }) {
    final values = [
      quantities.carpetArea,
      quantities.insulationArea,
      quantities.glueCount.toDouble(),
      estimate.carpetPricePerMeter,
      estimate.insulationPricePerMeter,
      estimate.gluePricePerUnit,
      estimate.installationPricePerMeter,
      estimate.transportCost,
      estimate.workerTransportCost,
    ];
    if (values.any((value) => !value.isFinite || value < 0)) {
      throw ArgumentError(
        'Cost estimate values must be finite and non-negative',
      );
    }

    return CostEstimateBreakdown(
      carpetCost: quantities.carpetArea * estimate.carpetPricePerMeter,
      insulationCost:
          quantities.insulationArea * estimate.insulationPricePerMeter,
      glueCost: quantities.glueCount * estimate.gluePricePerUnit,
      installationCost:
          quantities.carpetArea * estimate.installationPricePerMeter,
      transportCost: estimate.transportCost,
      workerTransportCost: estimate.workerTransportCost,
    );
  }

  double get total =>
      carpetCost +
      insulationCost +
      glueCost +
      installationCost +
      transportCost +
      workerTransportCost;

  @override
  List<Object?> get props => [
    carpetCost,
    insulationCost,
    glueCost,
    installationCost,
    transportCost,
    workerTransportCost,
  ];
}
