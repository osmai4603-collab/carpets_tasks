import 'package:carpets_tasks/core/enums/app_enum.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';

sealed class NotificationTypeEnum extends AppEnum {
  const NotificationTypeEnum();

  static const overdueTask = OverdueTaskNotificationType._();
  static const overdueCampaign = OverdueCampaignNotificationType._();
  static const unpaidWorker = UnpaidWorkerNotificationType._();
  static const unpaidTransporter = UnpaidTransporterNotificationType._();
  static const stalledMission = StalledMissionNotificationType._();

  static List<NotificationTypeEnum> get values => [
    overdueTask,
    overdueCampaign,
    unpaidWorker,
    unpaidTransporter,
    stalledMission,
  ];

  static NotificationTypeEnum of(String name) {
    return values.firstWhere(
      (e) => e.name == name,
      orElse: () => throw ArgumentError('Unknown NotificationTypeEnum: $name'),
    );
  }
}

final class OverdueCampaignNotificationType extends NotificationTypeEnum {
  const OverdueCampaignNotificationType._();

  @override
  String get name => 'overdue_campaign';

  @override
  int get index => 1;

  @override
  String displayName(AppLocalizations localization) =>
      localization.notificationTypeOverdueCampaign;
}

final class OverdueTaskNotificationType extends NotificationTypeEnum {
  const OverdueTaskNotificationType._();

  @override
  String get name => 'overdue_task';

  @override
  int get index => 0;

  @override
  String displayName(AppLocalizations localization) =>
      localization.notificationTypeOverdueTask;
}

final class UnpaidWorkerNotificationType extends NotificationTypeEnum {
  const UnpaidWorkerNotificationType._();

  @override
  String get name => 'unpaid_worker';

  @override
  int get index => 2;

  @override
  String displayName(AppLocalizations localization) =>
      localization.notificationTypeUnpaidWorker;
}

final class UnpaidTransporterNotificationType extends NotificationTypeEnum {
  const UnpaidTransporterNotificationType._();

  @override
  String get name => 'unpaid_transporter';

  @override
  int get index => 3;

  @override
  String displayName(AppLocalizations localization) =>
      localization.notificationTypeUnpaidTransporter;
}

final class StalledMissionNotificationType extends NotificationTypeEnum {
  const StalledMissionNotificationType._();

  @override
  String get name => 'stalled_mission';

  @override
  int get index => 4;

  @override
  String displayName(AppLocalizations localization) =>
      localization.notificationTypeStalledMission;
}
