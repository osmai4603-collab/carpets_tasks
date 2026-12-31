final class CostEstimatesTable {
  static const CostEstimatesTable _instance = CostEstimatesTable._internal();
  factory CostEstimatesTable() => _instance;
  const CostEstimatesTable._internal();

  final String tableName = 'cost_estimates';

  final String id = 'id';
  final String missionId = 'mission_id';
  final String carpetPricePerMeter = 'carpet_price_per_meter';
  final String insulationPricePerMeter = 'insulation_price_per_meter';
  final String gluePricePerUnit = 'glue_price_per_unit';
  final String installationPricePerMeter = 'installation_price_per_meter';
  final String transportCost = 'transport_cost';
  final String workerTransportCost = 'worker_transport_cost';
  final String currencyCode = 'currency_code';
  final String notes = 'notes';
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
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
