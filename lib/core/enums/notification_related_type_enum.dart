import 'package:carpets_tasks/core/enums/app_enum.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';

sealed class NotificationRelatedTypeEnum extends AppEnum {
  const NotificationRelatedTypeEnum();

  static const mission = MissionRelatedType._();
  static const missionTask = MissionTaskRelatedType._();
  static const purchase = PurchaseRelatedType._();
  static const workerTransaction = WorkerTransactionRelatedType._();
  static const transporterTransaction = TransporterTransactionRelatedType._();

  static List<NotificationRelatedTypeEnum> get values => [
    mission,
    missionTask,
    purchase,
    workerTransaction,
    transporterTransaction,
  ];

  static NotificationRelatedTypeEnum of(String name) {
    return values.firstWhere(
      (e) => e.name == name,
      orElse: () =>
          throw ArgumentError('Unknown NotificationRelatedTypeEnum: $name'),
    );
  }
}

final class MissionRelatedType extends NotificationRelatedTypeEnum {
  const MissionRelatedType._();

  @override
  String get name => 'mission';

  @override
  int get index => 0;

  @override
  String displayName(AppLocalizations localization) =>
      localization.relatedTypeMissionLabel;
}

final class MissionTaskRelatedType extends NotificationRelatedTypeEnum {
  const MissionTaskRelatedType._();

  @override
  String get name => 'missionTask';

  @override
  int get index => 1;

  @override
  String displayName(AppLocalizations localization) =>
      localization.relatedTypeMissionTaskLabel;
}

final class PurchaseRelatedType extends NotificationRelatedTypeEnum {
  const PurchaseRelatedType._();

  @override
  String get name => 'purchase';

  @override
  int get index => 2;

  @override
  String displayName(AppLocalizations localization) =>
      localization.relatedTypePurchaseLabel;
}

final class WorkerTransactionRelatedType extends NotificationRelatedTypeEnum {
  const WorkerTransactionRelatedType._();

  @override
  String get name => 'worker';

  @override
  int get index => 3;

  @override
  String displayName(AppLocalizations localization) =>
      localization.relatedTypeWorkerTransactionLabel;
}

final class TransporterTransactionRelatedType
    extends NotificationRelatedTypeEnum {
  const TransporterTransactionRelatedType._();

  @override
  String get name => 'transporter';

  @override
  int get index => 4;

  @override
  String displayName(AppLocalizations localization) =>
      localization.relatedTypeTransporterTransactionLabel;
}
