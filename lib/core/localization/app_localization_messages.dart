import '../../l10n/app_localizations.dart';

extension AppLocalizationMessages on AppLocalizations {
  String localizeMessage(String message) => switch (message) {
    'missionAddedSuccessBody' => missionAddedSuccessBody,
    'missionUpdatedSuccessBody' => missionUpdatedSuccessBody,
    'missionDeletedSuccessBody' => missionDeletedSuccessBody,
    'donorAddedSuccessBody' => donorAddedSuccessBody,
    'donorUpdatedSuccessBody' => donorUpdatedSuccessBody,
    'donorDeletedSuccessBody' => donorDeletedSuccessBody,
    'costEstimateAddedSuccessBody' => costEstimateAddedSuccessBody,
    'costEstimateUpdatedSuccessBody' => costEstimateUpdatedSuccessBody,
    'missionDonorAddedSuccessBody' => missionDonorAddedSuccessBody,
    'missionDonorDeletedSuccessBody' => missionDonorDeletedSuccessBody,
    'workerAssignedSuccessBody' => workerAssignedSuccessBody,
    'workerAssignmentUpdatedSuccessBody' => workerAssignmentUpdatedSuccessBody,
    'workerRemovedSuccessBody' => workerRemovedSuccessBody,
    'missionTaskValuesInvalidError' => missionTaskValuesInvalidError,
    'missionTaskStatusInvalidError' => missionTaskStatusInvalidError,
    'missionTaskStatusTransitionInvalidError' =>
      missionTaskStatusTransitionInvalidError,
    'deliveredQuantitiesNonNegativeError' =>
      deliveredQuantitiesNonNegativeError,
    'deliveredQuantitiesExceedPlannedError' =>
      deliveredQuantitiesExceedPlannedError,
    _ => message,
  };
}
