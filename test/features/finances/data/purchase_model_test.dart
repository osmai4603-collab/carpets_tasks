import 'package:carpets_tasks/core/enums/purchase_material_type.dart';
import 'package:carpets_tasks/features/finances/data/models/purchase_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PurchaseModel material contract', () {
    for (final material in PurchaseMaterialType.values) {
      test('${material.name} persists and reloads as canonical value', () {
        final model = PurchaseModel(
          id: 12,
          missionId: 7,
          materialType: material,
          quantity: 2,
          unitPrice: 10,
          totalPrice: 20,
          purchaseDate: DateTime.utc(2026, 1, 2),
        );

        final json = model.toJson();
        expect(json['material_type'], material.name);

        final reloaded = PurchaseModel.fromJson({
          ...json,
          'purchase_date': model.purchaseDate.toIso8601String(),
        });
        expect(reloaded.materialType, material);
      });
    }

    test('unknown persisted value is rejected instead of coerced', () {
      expect(
        () => PurchaseModel.fromJson({
          'id': 1,
          'mission_id': 7,
          'material_type': 'legacy-unknown',
          'quantity': 1,
          'unit_price': 1,
          'total_price': 1,
          'purchase_date': '2026-01-01T00:00:00.000Z',
        }),
        throwsArgumentError,
      );
    });
  });
}
