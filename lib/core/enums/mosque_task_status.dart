import 'package:carpets_tasks/core/enums/app_enum.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';

sealed class MissionTaskStatus extends AppEnum {
  const MissionTaskStatus();

  static const pending = PendingStatus();
  static const inProgress = InProgressStatus();
  static const completed = CompletedStatus();

  static List<MissionTaskStatus> get values => const [
    pending,
    inProgress,
    completed,
  ];

  static MissionTaskStatus fromName(String name) {
    return values.firstWhere(
      (e) => e.name == name,
      orElse: () => const PendingStatus(),
    );
  }

  /// يتحقق مما إذا كان يمكن الانتقال إلى الحالة التالية
  bool canTransitionTo(MissionTaskStatus next) {
    if (this is PendingStatus) return next is InProgressStatus;
    if (this is InProgressStatus) return next is CompletedStatus;
    return false;
  }
}

class PendingStatus extends MissionTaskStatus {
  const PendingStatus();
  @override
  String get name => 'pending';
  @override
  int get index => 0;
  @override
  String displayName(AppLocalizations localization) =>
      localization.statusPending;
}

class InProgressStatus extends MissionTaskStatus {
  const InProgressStatus();
  @override
  String get name => 'inProgress';
  @override
  int get index => 1;
  @override
  String displayName(AppLocalizations localization) =>
      localization.statusInProgress;
}

class CompletedStatus extends MissionTaskStatus {
  const CompletedStatus();
  @override
  String get name => 'completed';
  @override
  int get index => 2;
  @override
  String displayName(AppLocalizations localization) =>
      localization.statusCompleted;
}
