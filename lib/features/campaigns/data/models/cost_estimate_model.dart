import '../../../../core/tables/cost_estimates_table.dart';
import '../../domain/entities/cost_estimate_entity.dart';

class CostEstimateModel extends CostEstimateEntity {
  const CostEstimateModel({
    required super.id,
    required super.missionId,
    required super.carpetPricePerMeter,
    required super.insulationPricePerMeter,
    required super.gluePricePerUnit,
    required super.installationPricePerMeter,
    required super.transportCost,
    required super.workerTransportCost,
    super.currencyCode,
    super.notes,
    required super.createdAt,
    required super.updatedAt,
    required super.isDeleted,
  });

  factory CostEstimateModel.fromJson(Map<String, dynamic> json) {
    final table = CostEstimatesTable();
    return CostEstimateModel(
      id: json[table.id] as int,
      missionId: json[table.missionId] as int,
      carpetPricePerMeter: (json[table.carpetPricePerMeter] as num).toDouble(),
      insulationPricePerMeter: (json[table.insulationPricePerMeter] as num).toDouble(),
      gluePricePerUnit: (json[table.gluePricePerUnit] as num).toDouble(),
      installationPricePerMeter: (json[table.installationPricePerMeter] as num).toDouble(),
      transportCost: (json[table.transportCost] as num).toDouble(),
      workerTransportCost: (json[table.workerTransportCost] as num).toDouble(),
      currencyCode: json[table.currencyCode] as String? ?? 'YER',
      notes: json[table.notes] as String?,
      createdAt: json[table.createdAt] as String,
      updatedAt: json[table.updatedAt] as String,
      isDeleted: (json[table.isDeleted] as int) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    final table = CostEstimatesTable();
    return {
      if (id != 0) table.id: id,
      table.missionId: missionId,
      table.carpetPricePerMeter: carpetPricePerMeter,
      table.insulationPricePerMeter: insulationPricePerMeter,
      table.gluePricePerUnit: gluePricePerUnit,
      table.installationPricePerMeter: installationPricePerMeter,
      table.transportCost: transportCost,
      table.workerTransportCost: workerTransportCost,
      table.currencyCode: currencyCode,
      table.notes: notes,
      table.createdAt: createdAt,
      table.updatedAt: updatedAt,
      table.isDeleted: isDeleted ? 1 : 0,
    };
  }

  factory CostEstimateModel.fromEntity(CostEstimateEntity entity) {
    return CostEstimateModel(
      id: entity.id,
      missionId: entity.missionId,
      carpetPricePerMeter: entity.carpetPricePerMeter,
      insulationPricePerMeter: entity.insulationPricePerMeter,
      gluePricePerUnit: entity.gluePricePerUnit,
      installationPricePerMeter: entity.installationPricePerMeter,
      transportCost: entity.transportCost,
      workerTransportCost: entity.workerTransportCost,
      currencyCode: entity.currencyCode,
      notes: entity.notes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isDeleted: entity.isDeleted,
    );
  }

  CostEstimateModel copyWith({
    int? id,
    int? missionId,
    double? carpetPricePerMeter,
    double? insulationPricePerMeter,
    double? gluePricePerUnit,
    double? installationPricePerMeter,
    double? transportCost,
    double? workerTransportCost,
    String? currencyCode,
    String? notes,
    String? createdAt,
    String? updatedAt,
    bool? isDeleted,
  }) {
    return CostEstimateModel(
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      carpetPricePerMeter: carpetPricePerMeter ?? this.carpetPricePerMeter,
      insulationPricePerMeter: insulationPricePerMeter ?? this.insulationPricePerMeter,
      gluePricePerUnit: gluePricePerUnit ?? this.gluePricePerUnit,
      installationPricePerMeter: installationPricePerMeter ?? this.installationPricePerMeter,
      transportCost: transportCost ?? this.transportCost,
      workerTransportCost: workerTransportCost ?? this.workerTransportCost,
      currencyCode: currencyCode ?? this.currencyCode,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
