import 'package:carpets_tasks/core/enums/app_enum.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';

sealed class MissionStatusEnum extends AppEnum {
  const MissionStatusEnum();
  static const pendingApproval = PendingApprovalMissionStatus._();
  static const approved = ApprovedMissionStatus._();
  static const purchasing = PurchasingMissionStatus._();
  static const executing = ExecutingMissionStatus._();
  static const settling = SettlingMissionStatus._();
  static const completed = CompletedMissionStatus._();
  static const canceled = CanceledMissionStatus._();

  static List<MissionStatusEnum> get values => [
    pendingApproval,
    approved,
    purchasing,
    executing,
    settling,
    completed,
    canceled,
  ];

  static MissionStatusEnum of(String name) {
    return values.firstWhere(
      (e) => e.name == name,
      orElse: () => throw ArgumentError('Unknown MissionStatusEnum: $name'),
    );
  }
}

final class PendingApprovalMissionStatus extends MissionStatusEnum {
  const PendingApprovalMissionStatus._();

  @override
  String get name => 'pendingApproval';

  @override
  int get index => 0;

  @override
  String displayName(AppLocalizations localization) =>
      localization.statusPendingApproval;
}

final class ApprovedMissionStatus extends MissionStatusEnum {
  const ApprovedMissionStatus._();

  @override
  String get name => 'approved';

  @override
  int get index => 1;

  @override
  String displayName(AppLocalizations localization) =>
      localization.statusApproved;
}

final class PurchasingMissionStatus extends MissionStatusEnum {
  const PurchasingMissionStatus._();

  @override
  String get name => 'purchasing';

  @override
  int get index => 2;

  @override
  String displayName(AppLocalizations localization) =>
      localization.statusPurchasing;
}

final class ExecutingMissionStatus extends MissionStatusEnum {
  const ExecutingMissionStatus._();

  @override
  String get name => 'executing';

  @override
  int get index => 3;

  @override
  String displayName(AppLocalizations localization) =>
      localization.statusExecuting;
}

final class SettlingMissionStatus extends MissionStatusEnum {
  const SettlingMissionStatus._();

  @override
  String get name => 'settling';

  @override
  int get index => 4;

  @override
  String displayName(AppLocalizations localization) =>
      localization.statusSettling;
}

final class CompletedMissionStatus extends MissionStatusEnum {
  const CompletedMissionStatus._();

  @override
  String get name => 'completed';

  @override
  int get index => 5;

  @override
  String displayName(AppLocalizations localization) =>
      localization.statusCompleted;
}

final class CanceledMissionStatus extends MissionStatusEnum {
  const CanceledMissionStatus._();

  @override
  String get name => 'canceled';

  @override
  int get index => 6;

  @override
  String displayName(AppLocalizations localization) =>
      localization.statusCanceled;
}
