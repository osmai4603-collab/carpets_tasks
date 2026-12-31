import 'package:carpets_tasks/features/campaigns/domain/entities/cost_estimate_breakdown.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/cost_estimate_entity.dart';
import 'package:carpets_tasks/features/campaigns/domain/entities/cost_estimate_quantities.dart';
import 'package:flutter_test/flutter_test.dart';

CostEstimateEntity estimate({
  double carpetPrice = 2,
  double insulationPrice = 1.5,
  double gluePrice = 4,
  double installationPrice = 5,
  double transport = 6,
  double workerTransport = 7,
}) {
  return CostEstimateEntity(
    id: 1,
    missionId: 1,
    carpetPricePerMeter: carpetPrice,
    insulationPricePerMeter: insulationPrice,
    gluePricePerUnit: gluePrice,
    installationPricePerMeter: installationPrice,
    transportCost: transport,
    workerTransportCost: workerTransport,
    createdAt: '',
    updatedAt: '',
    isDeleted: false,
  );
}

void main() {
  test('calculates all six YER components from their documented units', () {
    final breakdown = CostEstimateBreakdown.calculate(
      estimate: estimate(),
      quantities: const CostEstimateQuantities(
        carpetArea: 10.5,
        insulationArea: 8,
        glueCount: 3,
      ),
    );

    expect(breakdown.carpetCost, 21);
    expect(breakdown.insulationCost, 12);
    expect(breakdown.glueCost, 12);
    expect(breakdown.installationCost, 52.5);
    expect(breakdown.transportCost, 6);
    expect(breakdown.workerTransportCost, 7);
    expect(breakdown.total, 110.5);
  });

  test('supports zero quantities and zero prices', () {
    final breakdown = CostEstimateBreakdown.calculate(
      estimate: estimate(
        carpetPrice: 0,
        insulationPrice: 0,
        gluePrice: 0,
        installationPrice: 0,
        transport: 0,
        workerTransport: 0,
      ),
      quantities: const CostEstimateQuantities(
        carpetArea: 0,
        insulationArea: 0,
        glueCount: 0,
      ),
    );

    expect(breakdown.total, 0);
  });

  test('recalculates variable quantities without changing fixed amounts', () {
    final unchangedRates = estimate();
    final first = CostEstimateBreakdown.calculate(
      estimate: unchangedRates,
      quantities: const CostEstimateQuantities(
        carpetArea: 1,
        insulationArea: 1,
        glueCount: 1,
      ),
    );
    final changed = CostEstimateBreakdown.calculate(
      estimate: unchangedRates,
      quantities: const CostEstimateQuantities(
        carpetArea: 2,
        insulationArea: 3,
        glueCount: 4,
      ),
    );

    expect(changed.carpetCost, 4);
    expect(changed.insulationCost, 4.5);
    expect(changed.glueCost, 16);
    expect(changed.installationCost, 10);
    expect(changed.transportCost, first.transportCost);
    expect(changed.workerTransportCost, first.workerTransportCost);
  });

  test('rejects invalid non-finite or negative values', () {
    expect(
      () => CostEstimateBreakdown.calculate(
        estimate: estimate(carpetPrice: double.infinity),
        quantities: const CostEstimateQuantities(
          carpetArea: 1,
          insulationArea: 0,
          glueCount: 0,
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => CostEstimateBreakdown.calculate(
        estimate: estimate(carpetPrice: -0.01),
        quantities: const CostEstimateQuantities(
          carpetArea: 1,
          insulationArea: 0,
          glueCount: 0,
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => CostEstimateBreakdown.calculate(
        estimate: estimate(),
        quantities: const CostEstimateQuantities(
          carpetArea: -0.01,
          insulationArea: 0,
          glueCount: 0,
        ),
      ),
      throwsArgumentError,
    );
  });
}
