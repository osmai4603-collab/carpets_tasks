import 'package:carpets_tasks/core/enums/app_enum.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';

sealed class PurchaseMaterialType extends AppEnum {
  const PurchaseMaterialType();

  static const carpet = CarpetPurchaseMaterialType._();
  static const insulation = InsulationPurchaseMaterialType._();
  static const glue = GluePurchaseMaterialType._();

  static const values = [carpet, insulation, glue];

  static PurchaseMaterialType of(String name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    throw ArgumentError('Unknown purchase material type: $name');
  }
}

final class CarpetPurchaseMaterialType extends PurchaseMaterialType {
  const CarpetPurchaseMaterialType._();

  @override
  String get name => 'carpet';

  @override
  int get index => 0;

  @override
  String displayName(AppLocalizations localization) =>
      localization.materialCarpet;
}

final class InsulationPurchaseMaterialType extends PurchaseMaterialType {
  const InsulationPurchaseMaterialType._();

  @override
  String get name => 'insulation';

  @override
  int get index => 1;

  @override
  String displayName(AppLocalizations localization) =>
      localization.materialInsulation;
}

final class GluePurchaseMaterialType extends PurchaseMaterialType {
  const GluePurchaseMaterialType._();

  @override
  String get name => 'glue';

  @override
  int get index => 2;

  @override
  String displayName(AppLocalizations localization) =>
      localization.materialGlue;
}
