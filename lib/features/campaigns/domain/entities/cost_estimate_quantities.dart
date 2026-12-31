import 'package:equatable/equatable.dart';

class CostEstimateQuantities extends Equatable {
  final double carpetArea;
  final double insulationArea;
  final int glueCount;

  const CostEstimateQuantities({
    required this.carpetArea,
    required this.insulationArea,
    required this.glueCount,
  });

  @override
  List<Object?> get props => [carpetArea, insulationArea, glueCount];
}
