import 'package:carpets_tasks/core/enums/app_enum.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';

sealed class TransporterTypeEnum extends AppEnum {
  const TransporterTypeEnum();

  static const pickup = PickupTransporterType._();
  static const dina = DinaTransporterType._();
  static const trailer = TrailerTransporterType._();

  static List<TransporterTypeEnum> get values => [
        pickup,
        dina,
        trailer,
      ];

  static TransporterTypeEnum of(String name) {
    return values.firstWhere(
      (e) => e.name == name,
      orElse: () => throw ArgumentError('Unknown TransporterTypeEnum: $name'),
    );
  }
}

final class PickupTransporterType extends TransporterTypeEnum {
  const PickupTransporterType._();

  @override
  String get name => 'pickup';

  @override
  int get index => 0;

  @override
  String displayName(AppLocalizations localization) =>
      localization.transporterTypePickup;
}

final class DinaTransporterType extends TransporterTypeEnum {
  const DinaTransporterType._();

  @override
  String get name => 'dina';

  @override
  int get index => 1;

  @override
  String displayName(AppLocalizations localization) =>
      localization.transporterTypeDina;
}

final class TrailerTransporterType extends TransporterTypeEnum {
  const TrailerTransporterType._();

  @override
  String get name => 'trailer';

  @override
  int get index => 2;

  @override
  String displayName(AppLocalizations localization) =>
      localization.transporterTypeTrailer;
}
