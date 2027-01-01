// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Mosque Carpet Management';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get missionsTitle => 'Missions';

  @override
  String get mosquesTitle => 'Mosques';

  @override
  String get donorsTitle => 'Donors';

  @override
  String get donorManagementTitle => 'Donor management';

  @override
  String get donorReviewTab => 'Review differences';

  @override
  String get donorRecordsTab => 'Donors';

  @override
  String get donorAddAction => 'Add donor';

  @override
  String get donorEditAction => 'Edit donor';

  @override
  String get donorDeleteConfirm =>
      'Delete this donor? Their saved campaign contributions will be retained.';

  @override
  String get donorRequiredField => 'This field is required';

  @override
  String get donorContributionAction => 'Campaign contributions';

  @override
  String get donorContributionTitle => 'Campaign contribution';

  @override
  String get donorCampaignLabel => 'Campaign';

  @override
  String get donorContributionAmountLabel => 'Contribution amount';

  @override
  String get donorContributionInvalid => 'Enter a valid non-negative amount';

  @override
  String get donorContributionSaved => 'Contribution saved';

  @override
  String get donorNoCampaigns =>
      'Create a campaign before recording a contribution.';

  @override
  String get campaignsLoadingLabel => 'Campaigns are still loading.';

  @override
  String get donorNoRecords => 'No donors have been added.';

  @override
  String get donorReconciliationLoading => 'Loading reconciliation report...';

  @override
  String get donorReconciliationEmpty =>
      'No campaigns are available to review.';

  @override
  String get donorReconciliationReferenceAmount => 'mission_donors total';

  @override
  String get donorReconciliationComparedAmount => 'Campaign receivedAmount';

  @override
  String get donorReconciliationSourceReference =>
      'Reference: campaign donor contributions';

  @override
  String get donorReconciliationSourceCompared =>
      'Compared with: campaign received amount';

  @override
  String get donorReconciliationPending => 'Needs review';

  @override
  String get donorReconciliationMatched => 'Matched';

  @override
  String get donorReconciliationReviewed => 'Reviewed';

  @override
  String get donorReconciliationMarkReviewed => 'Mark as reviewed';

  @override
  String get donorReconciliationNoteTitle => 'Review note';

  @override
  String get donorReconciliationNoteHint =>
      'Describe the manual decision. No source values will be changed.';

  @override
  String get donorReconciliationNoteRequired => 'A review note is required';

  @override
  String get donorReconciliationReviewSaved => 'Review saved';

  @override
  String get donorReconciliationMissingAmount => 'Not recorded';

  @override
  String get donorOpenManagementTooltip => 'Manage donors and contributions';

  @override
  String get workersTitle => 'Workers';

  @override
  String get transportersTitle => 'Transporters';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get lockScreenTitle => 'App Lock';

  @override
  String get enterPasswordHint => 'Enter Password';

  @override
  String get incorrectPasswordBody => 'Incorrect password, please try again';

  @override
  String get saveButton => 'Save';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteButton => 'Delete';

  @override
  String get editButton => 'Edit';

  @override
  String get addButton => 'Add';

  @override
  String get searchHint => 'Search...';

  @override
  String get noDataBody => 'No data to display currently';

  @override
  String get nameLabel => 'Name';

  @override
  String get phoneLabel => 'Phone Number';

  @override
  String get notesLabel => 'Work Notes';

  @override
  String get addressLabel => 'Address';

  @override
  String get cityLabel => 'City';

  @override
  String get districtLabel => 'District';

  @override
  String get villageLabel => 'Village';

  @override
  String get priorityLabel => 'Priority';

  @override
  String get statusLabel => 'Status';

  @override
  String get transactionAdvance => 'Advance';

  @override
  String get transactionEarning => 'Earning';

  @override
  String get donorListTitle => 'Donors List';

  @override
  String get addDonorTitle => 'Add Donor';

  @override
  String get editDonorTitle => 'Edit Donor';

  @override
  String get donorDetailsTitle => 'Donor Details';

  @override
  String get searchDonorHint => 'Search donor...';

  @override
  String donorMissionsCount(Object count) {
    return '$count Missions';
  }

  @override
  String get addedDateLabel => 'Added Date';

  @override
  String get workersListTitle => 'Workers List';

  @override
  String get addWorkerTitle => 'Add Worker';

  @override
  String get editWorkerTitle => 'Edit Worker';

  @override
  String get workerDetailsTitle => 'Worker Details';

  @override
  String get searchWorkerHint => 'Search worker...';

  @override
  String get totalWorkers => 'Total Workers';

  @override
  String get activeTeams => 'Active Teams';

  @override
  String get availableLabel => 'Available';

  @override
  String get unavailableLabel => 'Unavailable';

  @override
  String get roleLabel => 'Role/Job';

  @override
  String get ratingLabel => 'Rating';

  @override
  String get missionsLabel => 'Missions';

  @override
  String get workerAccountTitle => 'Worker Account Statement';

  @override
  String get accountBalance => 'Current Balance';

  @override
  String get totalEarningsLabel => 'Total Earnings';

  @override
  String get totalAdvancesLabel => 'Total Advances';

  @override
  String get addTransactionTitle => 'Add Financial Transaction';

  @override
  String get amountLabel => 'Amount';

  @override
  String get transactionTypeLabel => 'Transaction Type';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get deleteWorkerTitle => 'Delete Worker';

  @override
  String get deleteWorkerConfirm => 'Are you sure you want to delete worker';

  @override
  String get transactionHistoryLabel => 'Transaction History';

  @override
  String get financialSummaryLabel => 'Financial Summary';

  @override
  String get exportPdfButton => 'Export PDF';

  @override
  String get idNumberLabel => 'ID Number';

  @override
  String get transportersListTitle => 'Transporters List';

  @override
  String get addTransporterTitle => 'Add Transporter';

  @override
  String get editTransporterTitle => 'Edit Transporter';

  @override
  String get transporterDetailsTitle => 'Transporter Details';

  @override
  String get searchTransporterHint => 'Search transporter...';

  @override
  String get totalTransporters => 'Total Transporters';

  @override
  String get transporterAccountTitle => 'Transporter Account Statement';

  @override
  String get deleteTransporterTitle => 'Delete Transporter';

  @override
  String get deleteTransporterConfirm =>
      'Are you sure you want to delete transporter';

  @override
  String get transporterTypeLabel => 'Vehicle/Transporter Type';

  @override
  String get transporterTypePickup => 'Pickup (Small Truck)';

  @override
  String get transporterTypeDina => 'Dina (Medium Truck)';

  @override
  String get transporterTypeTrailer => 'Trailer (Heavy Truck)';

  @override
  String get statusSurveying => 'Surveying';

  @override
  String get statusEstimating => 'Estimating';

  @override
  String get statusPendingApproval => 'Pending Approval';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusPurchasing => 'Purchasing';

  @override
  String get statusExecuting => 'Executing';

  @override
  String get statusSettling => 'Settling';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCanceled => 'Canceled';

  @override
  String get missionListTitle => 'Missions List';

  @override
  String get addMissionTitle => 'Add New Mission';

  @override
  String get editMissionTitle => 'Edit Mission';

  @override
  String get missionDetailsTitle => 'Mission Details';

  @override
  String get searchMissionHint => 'Search for mission or mosque...';

  @override
  String get totalMissionsLabel => 'Total Missions';

  @override
  String get pendingMissionsLabel => 'Pending Missions';

  @override
  String get completedMissionsLabel => 'Completed Missions';

  @override
  String get canceledMissionsLabel => 'Canceled Missions';

  @override
  String get completionRateLabel => 'Completion Rate';

  @override
  String get mosqueNameLabel => 'Mosque Name';

  @override
  String get missionDashboardTitle => 'Mission Dashboard';

  @override
  String get addMosqueTitle => 'Add Mosque to Mission';

  @override
  String get editMosqueTitle => 'Edit Mosque Data';

  @override
  String get mosqueDetailsTitle => 'Mosque Details';

  @override
  String get imamNameLabel => 'Imam Name';

  @override
  String get imamPhoneLabel => 'Imam Phone';

  @override
  String get carpetAreaLabel => 'Carpet Area (m2)';

  @override
  String get insulationAreaLabel => 'Insulation Area (m2)';

  @override
  String get glueCountLabel => 'Glue Count (box)';

  @override
  String get priorityImportant => 'High Priority';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusCompletedStatus => 'Completed';

  @override
  String get taskNumberLabel => 'Task Sequence Number';

  @override
  String get addMissionTaskTitle => 'Add Mosque Visit';

  @override
  String get editMissionTaskTitle => 'Edit Mosque Visit';

  @override
  String get updateDeliveredQuantitiesTitle => 'Update delivered quantities';

  @override
  String get invalidNonNegativeNumber =>
      'Enter a number greater than or equal to zero';

  @override
  String get invalidNonNegativeInteger =>
      'Enter a whole number greater than or equal to zero';

  @override
  String get noMosquesForMissionMessage =>
      'Add a mosque before creating a visit';

  @override
  String get assignedWorkersLabel => 'Assigned Workers';

  @override
  String get deliveryDetailsLabel => 'Delivery Details';

  @override
  String get deliveredCarpetLabel => 'Delivered Carpet';

  @override
  String get deliveredInsulationLabel => 'Delivered Insulation';

  @override
  String get deliveredGlueLabel => 'Delivered Glue';

  @override
  String get locationCoordinatesLabel => 'Location Coordinates (GPS)';

  @override
  String get latitudeLabel => 'Latitude';

  @override
  String get longitudeLabel => 'Longitude';

  @override
  String get addWorkerToMosque => 'Assign Worker to Mosque';

  @override
  String get mosquesEmptyList => 'No mosques added to this mission yet';

  @override
  String get costEstimationTitle => 'Cost Estimation';

  @override
  String get costEstimateFormTitle => 'Cost Estimation Form';

  @override
  String get materialCostsSection => 'Material Costs';

  @override
  String get laborAndTransportSection => 'Labor and Transport Costs';

  @override
  String get carpetPricePerMeter => 'Carpet Price / m';

  @override
  String get insulationPricePerMeter => 'Insulation Price / m';

  @override
  String get gluePricePerUnit => 'Glue Price / unit';

  @override
  String get installationPricePerMeter => 'Installation Price / m';

  @override
  String get transportCost => 'Transport Cost (Materials)';

  @override
  String get workerTransportCost => 'Worker Transport';

  @override
  String get estimatedTotal => 'Estimated Total';

  @override
  String get saveDraft => 'Save as Draft';

  @override
  String get approveEstimate => 'Approve Estimate';

  @override
  String get currencyRial => 'YER';

  @override
  String get costSummaryTitle => 'Cost Summary';

  @override
  String get costEstimateQuantitySource =>
      'Quantities are summed from planned amounts in non-deleted campaign tasks.';

  @override
  String get costEstimateSquareMeterUnit => 'm²';

  @override
  String get costEstimateGlueUnit => 'box';

  @override
  String get costEstimateFixedUnit => 'fixed amount';

  @override
  String get costEstimateSaved => 'Cost estimate saved.';

  @override
  String get shareReport => 'Share Report';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get whatsappShare => 'WhatsApp Share';

  @override
  String get itemLabel => 'Item';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get priceLabel => 'Price';

  @override
  String get totalLabel => 'Total';

  @override
  String get carpetItem => 'Carpet';

  @override
  String get insulationItem => 'Insulation';

  @override
  String get glueItem => 'Glue';

  @override
  String get laborItem => 'Labor (Carpeting)';

  @override
  String get transportItem => 'Logistics';

  @override
  String get workerTransportItem => 'Worker Transport';

  @override
  String get purchasesTitle => 'Purchases';

  @override
  String get addPurchase => 'Add Purchase';

  @override
  String get purchaseSummaryTitle => 'Purchase Summary';

  @override
  String get materialCarpet => 'Carpet';

  @override
  String get materialInsulation => 'Insulation';

  @override
  String get materialGlue => 'Glue';

  @override
  String get routePlanningTitle => 'Route Planning';

  @override
  String get saveOrder => 'Save Order';

  @override
  String get dragToReorder => 'Drag to reorder';

  @override
  String get savedSuccessfully => 'Saved successfully';

  @override
  String get noDataFound => 'No Data Found';

  @override
  String get taskExecutionTitle => 'Task Execution';

  @override
  String get executionDashboardTitle => 'Execution Dashboard';

  @override
  String get mosqueTaskTitle => 'Mosque Task';

  @override
  String get deliverMaterialsButton => 'Deliver Materials';

  @override
  String get assignWorkersButton => 'Assign Workers';

  @override
  String get payAdvanceButton => 'Pay Advance';

  @override
  String get completeTaskButton => 'Complete Task';

  @override
  String get executionSummaryLabel => 'Execution Summary';

  @override
  String get earnedAmountLabel => 'Earned Amount';

  @override
  String get advanceAmountLabel => 'Advance Amount';

  @override
  String get availableWorkersLabel => 'Available Workers';

  @override
  String get noWorkersAssignedBody => 'No workers assigned to this mosque yet.';

  @override
  String get materialsDeliveredBody =>
      'Materials delivered to mosque successfully.';

  @override
  String get advancePaidBody => 'Advance paid successfully.';

  @override
  String get taskCompletedBody =>
      'Mosque task completed and earnings distributed.';

  @override
  String get totalEarningsCalculatedBody =>
      'Earnings calculated and distributed equally among assigned workers.';

  @override
  String get mediaTypeImage => 'Image';

  @override
  String get mediaTypeVideo => 'Video';

  @override
  String get mediaGalleryAll => 'All';

  @override
  String get mediaGalleryImages => 'Images';

  @override
  String get mediaGalleryVideos => 'Videos';

  @override
  String get mediaEmptyTitle => 'No media yet.';

  @override
  String get mediaEmptyBody => 'Add a photo or video to document field work.';

  @override
  String get addFieldMediaTitle => 'Document field work';

  @override
  String get mediaCaptionLabel => 'Caption';

  @override
  String get mediaCaptionHint => 'Enter a short description';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get recordVideo => 'Record video';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get deleteMediaTitle => 'Delete media';

  @override
  String get deleteMediaConfirmation =>
      'This removes the original and its watermarked image from this device. Continue?';

  @override
  String get mediaInsufficientStorage =>
      'There is not enough available storage to save this media. Free some space and try again.';

  @override
  String get mediaSaveFailed =>
      'Media could not be saved. Check available storage and try again.';

  @override
  String get mediaDeleteFailed =>
      'Media deletion could not be completed; a private file may remain unlisted.';

  @override
  String get mediaPickerFailed =>
      'The camera or media gallery could not be opened.';

  @override
  String get mediaUnavailable =>
      'The file is unavailable or could not be opened.';

  @override
  String get mediaAddedSuccess => 'Media saved successfully';

  @override
  String get mediaDeletedSuccess => 'Media deleted successfully';

  @override
  String get documentationTitle => 'Documentation';

  @override
  String get addPhoto => 'Add Photo';

  @override
  String get addVideo => 'Add Video';

  @override
  String watermarkFormat(Object date, Object mosqueName, Object taskNumber) {
    return '$mosqueName - $date - Task $taskNumber';
  }

  @override
  String get comprehensiveMissionReport => 'Comprehensive Mission Report';

  @override
  String get comprehensiveMissionReportDesc =>
      'A panoramic view of all work stages, from measurement to final delivery, including site photos and the timeline.';

  @override
  String get detailedCostReport => 'Detailed Cost Report';

  @override
  String get detailedCostReportDesc =>
      'A precise financial analysis of purchases, materials, and labor, monitoring budget deviations.';

  @override
  String get workerStatements => 'Worker Statements';

  @override
  String get workerStatementsDesc =>
      'Track worker dues and field tasks completed for each team.';

  @override
  String get transporterStatements => 'Transporter Statements';

  @override
  String get transporterStatementsDesc =>
      'Log of logistical trips and transport costs between warehouses and mosques.';

  @override
  String get mosqueStatusReport => 'Mosque Status Report';

  @override
  String get mosqueStatusReportDesc =>
      'Track current carpeting status, maintenance needs, and mosques requiring urgent renewal.';

  @override
  String get viewReport => 'View Report';

  @override
  String get openFinancialRecords => 'Open Financial Records';

  @override
  String get downloadLocationList => 'Download Location List';

  @override
  String get smartAnalytics => 'Smart Analytics';

  @override
  String get smartAnalyticsDesc =>
      'Get predictions for upcoming maintenance needs and budget.';

  @override
  String get openDashboard => 'Open Dashboard';

  @override
  String get selectMission => 'Select Mission';

  @override
  String get reportViewer => 'Report Viewer';

  @override
  String get securitySection => 'Security';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get backupSection => 'Backup & Restore';

  @override
  String get aboutSection => 'About App';

  @override
  String get changePassword => 'Change Password';

  @override
  String get oldPassword => 'Old Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmPassword => 'Confirm New Password';

  @override
  String get autoLock => 'Auto Lock';

  @override
  String get autoLock1Min => 'After 1 minute';

  @override
  String get autoLock5Min => 'After 5 minutes';

  @override
  String get autoLock15Min => 'After 15 minutes';

  @override
  String get autoLockNever => 'Never';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get themeModeSystem => 'System Default';

  @override
  String get defaultCurrency => 'Default Currency';

  @override
  String get exportDatabase => 'Backup Database';

  @override
  String get importDatabase => 'Restore Database';

  @override
  String get backupSuccess => 'Backup created successfully';

  @override
  String get backupPasswordDialogTitle => 'Protect the backup';

  @override
  String get backupPasswordDialogMessage =>
      'Choose a password with at least 12 characters. You will need it to restore this backup.';

  @override
  String get backupPasswordHint => 'Backup password';

  @override
  String get backupPasswordLengthError =>
      'Use at least 12 characters for the backup password';

  @override
  String get backupButtonLabel => 'Create backup';

  @override
  String get restorePasswordDialogTitle => 'Unlock backup';

  @override
  String get restorePasswordDialogMessage =>
      'Enter the password used when this backup was created.';

  @override
  String get restoreLegacyWarning =>
      'This older database file does not include media. Existing media on this device will be kept.';

  @override
  String get backupError => 'Failed to create backup';

  @override
  String get restoreSuccess => 'Data restored successfully, app will restart';

  @override
  String get restoreError => 'Failed to restore data, check file validity';

  @override
  String get restoreWarning =>
      'Warning: Restoring data will overwrite all current data. Do you want to continue?';

  @override
  String get appVersion => 'App Version';

  @override
  String get developerInfo => 'Developer Info';

  @override
  String get passwordChangedSuccess => 'Password changed successfully';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get invalidOldPassword => 'Invalid old password';

  @override
  String get notificationTypeOverdueTask => 'Overdue Task';

  @override
  String get notificationTypeOverdueCampaign => 'Overdue Campaign';

  @override
  String get notificationTypeUnpaidWorker => 'Worker Dues';

  @override
  String get notificationTypeUnpaidTransporter => 'Transporter Dues';

  @override
  String get notificationTypeStalledMission => 'Stalled Mission';

  @override
  String overdueCampaignNotificationBody(Object campaignName) {
    return 'Campaign \"$campaignName\" is past its end date.';
  }

  @override
  String stalledCampaignNotificationBody(Object campaignName, int days) {
    return 'Campaign \"$campaignName\" has not been updated for $days days.';
  }

  @override
  String overdueTaskNotificationBody(
    int taskNumber,
    Object mosqueName,
    Object campaignName,
  ) {
    return 'Task $taskNumber at \"$mosqueName\" in campaign \"$campaignName\" is overdue.';
  }

  @override
  String overdueWorkerSettlementNotificationBody(
    Object partyName,
    Object campaignName,
    Object amount,
  ) {
    return 'Worker \"$partyName\" has $amount outstanding in campaign \"$campaignName\".';
  }

  @override
  String overdueTransporterSettlementNotificationBody(
    Object partyName,
    Object campaignName,
    Object amount,
  ) {
    return 'Transporter \"$partyName\" has $amount outstanding in campaign \"$campaignName\".';
  }

  @override
  String get taskDueDateLabel => 'Due date';

  @override
  String get noTaskDueDate => 'No due date';

  @override
  String get selectDateLabel => 'Select date';

  @override
  String get clearDateLabel => 'Clear date';

  @override
  String get localNotificationsEnabledTitle => 'Local reminders';

  @override
  String get localNotificationsEnabledDescription =>
      'Schedule a daily reminder for overdue items when Android permission is available.';

  @override
  String get localNotificationChannelName => 'Task reminders';

  @override
  String get localNotificationChannelDescription =>
      'Daily reminders for overdue campaigns, tasks, and dues';

  @override
  String get notificationsEmpty => 'No notifications currently';

  @override
  String get markAsRead => 'Mark as read';

  @override
  String get deleteNotification => 'Delete notification';

  @override
  String get checkNotifications => 'Check notifications';

  @override
  String get notificationsGenerated => 'Notifications updated successfully';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get currency => 'Currency';

  @override
  String get security => 'Security';

  @override
  String get autoLockDesc => 'Lock app automatically on exit or inactivity';

  @override
  String get autoLockDuration => 'Auto Lock Duration';

  @override
  String get minutes => 'minutes';

  @override
  String get backupRestore => 'Backup & Restore';

  @override
  String get backupData => 'Backup Data';

  @override
  String get restoreData => 'Restore Data';

  @override
  String get aboutApp => 'About App';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get systemMode => 'System Mode';

  @override
  String get warning => 'Warning';

  @override
  String get importWarning =>
      'Are you sure you want to restore data? Current data will be overwritten.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get importSuccess => 'Data imported successfully';

  @override
  String get relatedTypeMissionLabel => 'Mission';

  @override
  String get relatedTypeMissionTaskLabel => 'Mosque Task';

  @override
  String get relatedTypePurchaseLabel => 'Purchase';

  @override
  String get relatedTypeWorkerTransactionLabel => 'Worker Transaction';

  @override
  String get relatedTypeTransporterTransactionLabel =>
      'Transporter Transaction';

  @override
  String get mosquesRegistryTitle => 'Mosques Registry';

  @override
  String get searchMosqueHint => 'Search for mosque, district, or imam...';

  @override
  String get needsFlooringStatusLabel => 'Needs Flooring';

  @override
  String get completedStatusLabel => 'Completed';

  @override
  String get quickCallButton => 'Quick Call';

  @override
  String get resourcesTitle => 'Resources Management';

  @override
  String get workersTab => 'Workers';

  @override
  String get transportersTab => 'Transporters';

  @override
  String get donorsTab => 'Donors';

  @override
  String get availableStatusLabel => 'Available';

  @override
  String get onMissionStatusLabel => 'On Mission';

  @override
  String get addWorkerDescriptionLabel =>
      'Fill in the worker details to join the logistics team.';

  @override
  String get basicInformationSectionTitle => 'Basic Information';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get enterWorkerNameHint => 'Enter worker name';

  @override
  String get jobTitleLabel => 'Job Title';

  @override
  String get selectJobTitleHint => 'Select job title';

  @override
  String get contactNumberLabel => 'Contact Number';

  @override
  String get experienceSpecializationSectionTitle =>
      'Experience & Specialization';

  @override
  String get specializationLabel => 'Detailed Specialization';

  @override
  String get specializationHint =>
      'e.g., Hand weaving, engineering measurements';

  @override
  String get initialRatingLevelLabel => 'Initial Rating Level';

  @override
  String get beginnerLabel => 'Beginner';

  @override
  String get experiencedLabel => 'Experienced';

  @override
  String get expertLabel => 'Expert';

  @override
  String get identityDataSectionTitle => 'Identity Data';

  @override
  String get nationalIdLabel => 'National ID / Iqama Number';

  @override
  String get nationalIdHint => '1XXXXXXXXX';

  @override
  String get nationalIdVerificationInfoLabel =>
      'The ID number will be verified automatically by the HR system.';

  @override
  String get saveWorkerButton => 'Save Worker';

  @override
  String get addWorkerPageTitle => 'Add New Worker';

  @override
  String get campaignsListTitle => 'Campaigns List';

  @override
  String get addCampaignButton => 'Add campaign';

  @override
  String get campaignTitleLabel => 'Campaign name';

  @override
  String get campaignDescriptionLabel => 'Campaign description';

  @override
  String get campaignBudgetLabel => 'Total budget';

  @override
  String get campaignTitleRequired => 'Campaign name is required';

  @override
  String get campaignBudgetInvalid => 'Enter a valid non-negative budget';

  @override
  String get editCampaignTooltip => 'Edit campaign';

  @override
  String get deleteCampaignTooltip => 'Delete campaign';

  @override
  String get deleteCampaignTitle => 'Delete campaign';

  @override
  String deleteCampaignConfirmation(Object name) {
    return 'Delete campaign “$name”?';
  }

  @override
  String get campaignsDescription =>
      'Track and manage ongoing and planned mosque carpeting campaigns to ensure the highest standards of quality and service for the houses of God.';

  @override
  String get filterLabel => 'Filter';

  @override
  String get sortLabel => 'Sort';

  @override
  String get activeNow => 'Active Now';

  @override
  String get planned => 'Planned';

  @override
  String get completed => 'Completed';

  @override
  String get coverageArea => 'Coverage Area';

  @override
  String get mosquesCountLabel => 'Mosques Count';

  @override
  String get budgetProgress => 'Budget Progress';

  @override
  String get fundingComplete => 'Funding Complete';

  @override
  String get manageCampaign => 'Manage Campaign';

  @override
  String get viewDetails => 'View Details';

  @override
  String get resourceOverview => 'Resource Overview';

  @override
  String get resourceOverviewDesc =>
      'Resources are currently distributed across 3 active campaigns. The total area contracted this month is 15,400 square meters.';

  @override
  String get installedArea => 'Installed Area';

  @override
  String get underPreparation => 'Under Preparation';

  @override
  String get assignWorkersPageTitle => 'Mosque Carpet Management';

  @override
  String get mosqueAreaLabel => 'Region';

  @override
  String get assignedAreaRequiredLabel => 'Required Area';

  @override
  String get expectedDeliveryDateLabel => 'Expected Date';

  @override
  String availableWorkersTitle(num count) {
    return 'Available Workers ($count)';
  }

  @override
  String get workerSearchHint => 'Search for worker or specialty...';

  @override
  String get allocateButton => 'Assign';

  @override
  String get selectedWorkersCountLabel => 'Selected Workers';

  @override
  String get totalAllocatedCapacityLabel => 'Total Assigned Capacity';

  @override
  String get confirmAllocationButton => 'Confirm Assignment';

  @override
  String get taskDetailsTitle => 'Mosque Task Details';

  @override
  String get taskExecutionProgressTitle => 'Execution Progress';

  @override
  String get requiredMaterialsSectionTitle => 'Required Materials';

  @override
  String get workTeamSectionTitle => 'Work Team';

  @override
  String get addWorkerButton => 'Add Worker';

  @override
  String get uploadExecutionPhotoButton => 'Upload Achievement Photo';

  @override
  String get openInMapsButton => 'Open in Maps';

  @override
  String get mediaGalleryTitle => 'Cleaning Documentation';

  @override
  String get addMediaButton => 'Add Media';

  @override
  String get totalPhotosLabel => 'Total';

  @override
  String get pendingReviewLabel => 'Pending Review';

  @override
  String get approvedLabel => 'Approved';

  @override
  String get approvedBadge => 'Approved';

  @override
  String get pendingBadge => 'Pending';

  @override
  String get noteBadge => 'Technical Note';

  @override
  String get imageLabel => 'Image';

  @override
  String get videoLabel => 'Video';

  @override
  String get successLabel => 'Success';

  @override
  String get errorLabel => 'Error';

  @override
  String get taskFinishedSuccess => 'Task completed successfully';

  @override
  String get missionTasksTitle => 'Mosque Field Tasks';

  @override
  String get executiveDashboardTitle => 'Executive Dashboard';

  @override
  String get executiveDashboardSubtitle =>
      'Real-time monitoring of mosque carpet projects and logistics services.';

  @override
  String get dashboardWelcomeBackLabel => 'Welcome back,';

  @override
  String get fieldOperationsSupervisorTitle => 'Field Operations Supervisor';

  @override
  String get activeCampaignsTitle => 'Active Field Campaigns';

  @override
  String get noCampaignsMessage => 'No campaigns have been registered yet.';

  @override
  String get draftStatusLabel => 'Draft';

  @override
  String get viewCampaignDetailsAndTasks => 'View details and tasks →';

  @override
  String get allCampaignsFilter => 'All';

  @override
  String campaignPeriodLabel(Object start, Object end) {
    return 'Period: $start to $end';
  }

  @override
  String get retryLabel => 'Retry';

  @override
  String donorMosqueCountLabel(int count) {
    return 'in $count mosques';
  }

  @override
  String get totalCampaignsLabel => 'Total Campaigns';

  @override
  String get activeMissionsLabel => 'Active Missions';

  @override
  String get activeMissionRunning => 'mission running';

  @override
  String get pendingPreparationLabel => 'missions in preparation';

  @override
  String get annualBudgetStatusLabel => 'Annual Budget Status';

  @override
  String get actualSpendingLabel => 'Actual Spending';

  @override
  String get remainingLabel => 'Remaining';

  @override
  String get currencySAR => 'SAR';

  @override
  String get urgentAlertsLabel => 'Urgent Alerts';

  @override
  String get newLabel => 'New';

  @override
  String get followUpNowLabel => 'Follow up now';

  @override
  String get viewAllTasksLabel => 'View All Tasks';

  @override
  String get recentMosquesServedLabel => 'Recently Served Mosques';

  @override
  String get viewAllLabel => 'View All';

  @override
  String get completedLabel => 'Completed';

  @override
  String get inProgressLabel => 'In Progress';

  @override
  String get areaLabel => 'Area';

  @override
  String get viewDetailsLabel => 'View Details';

  @override
  String get increaseFromLastMonth => 'increase from last month';

  @override
  String get totalCompletedTasksLabel => 'Completed Tasks';

  @override
  String get totalPendingTasksLabel => 'Pending Tasks';

  @override
  String get totalDelayedTasksLabel => 'Delayed Tasks';

  @override
  String get totalInProgressTasksLabel => 'Tasks In Progress';

  @override
  String get reloadStatisticsLabel => 'Reload statistics';

  @override
  String get currencyYER => 'YER';

  @override
  String get totalBudgetLabel => 'Total Budget';

  @override
  String get totalExpensesLabel => 'Total Expenses';

  @override
  String get remainingBudgetLabel => 'Remaining Budget';

  @override
  String get notificationsCategoryAll => 'All';

  @override
  String get notificationsCategoryOperations => 'Operations';

  @override
  String get notificationsCategoryFinance => 'Finance';

  @override
  String get urgentNotificationsLabel => 'Urgent Alerts';

  @override
  String get markAllAsReadLabel => 'Mark all as read';

  @override
  String get previousNotificationsLabel => 'Previous Notifications';

  @override
  String get controlCenterLabel => 'Control Center';

  @override
  String unreadNotificationsRequireAction(int count) {
    return 'You have $count unread notifications requiring immediate action.';
  }

  @override
  String get urgentOperationsLabel => 'Urgent • Operations';

  @override
  String get importantFinanceLabel => 'Important • Finance';

  @override
  String get detailsLabel => 'Details';

  @override
  String get emailNotificationsLabel => 'Email';

  @override
  String get mobileAlertsLabel => 'Mobile Alerts';

  @override
  String get generalSettingsTitle => 'General Settings';

  @override
  String get autoLockWalletTitle => 'Automatic wallet lock';

  @override
  String get backupLocalSubtitle => 'Create a secure local backup of all data';

  @override
  String get backupShareLabel => 'Share / Save';

  @override
  String get backupShareSubject => 'Carpets Tasks SQLite backup';

  @override
  String get backupShareText => 'Carpets Tasks database backup';

  @override
  String get backupShareError => 'Unable to share the backup';

  @override
  String get backLabel => 'Back';

  @override
  String get processingPleaseWait => 'Processing... please wait';

  @override
  String get reloadSettingsButton => 'Reload settings';

  @override
  String get restoreFileAccessError => 'Unable to access the selected file';

  @override
  String get restorePickerError => 'Unable to select the backup file';

  @override
  String get restoreConfirmationTitle => 'Confirm data restore';

  @override
  String get restoreConfirmationMessage =>
      'The current database will be replaced. An automatic safety backup will be created first. Continue?';

  @override
  String get restoreButton => 'Restore';

  @override
  String get restorePickerSubtitle => 'Choose a valid backup file';

  @override
  String get yemeniRialLabel => 'Yemeni Rial (YER)';

  @override
  String get profileLabel => 'Profile';

  @override
  String get editProfileLabel => 'Edit Profile';

  @override
  String get emailLabel => 'Email';

  @override
  String get contactNumberSettingsLabel => 'Contact Number';

  @override
  String get appearanceLabel => 'Appearance';

  @override
  String get languageAndCurrencyLabel => 'Language & Currency';

  @override
  String get interfaceLanguageLabel => 'Interface Language';

  @override
  String get arabicSaudiLabel => 'Arabic (Saudi)';

  @override
  String get defaultCurrencyLabel => 'Default Currency';

  @override
  String get sarCurrencyLabel => 'Saudi Riyal (SAR)';

  @override
  String get dataAndBackupLabel => 'Data & Backup';

  @override
  String get lastBackupLabel => 'Last Backup';

  @override
  String get backupNowLabel => 'Backup Now';

  @override
  String get restoreDataLabel => 'Restore Data';

  @override
  String get exportCsvLabel => 'Export as CSV';

  @override
  String get securityAndPrivacyLabel => 'Security & Privacy';

  @override
  String get changePasswordLabel => 'Change Password';

  @override
  String get twoFactorAuthLabel => 'Two-Factor Authentication';

  @override
  String get notEnabledLabel => 'Not Enabled';

  @override
  String get logoutLabel => 'Log Out';

  @override
  String get fieldRequired => 'this field is required';

  @override
  String get invalidNumberMessage => 'Invalid Number Message';

  @override
  String get settlementLedgerTitle => 'Settlement ledger';

  @override
  String get settlementWorker => 'Worker';

  @override
  String get settlementTransporter => 'Transporter';

  @override
  String get settlementObligation => 'Obligation';

  @override
  String get settlementPayment => 'Payment';

  @override
  String get settlementDue => 'Due';

  @override
  String get settlementPaid => 'Allocated';

  @override
  String get settlementRemaining => 'Remaining';

  @override
  String get settlementUnallocated => 'Unallocated';

  @override
  String get settlementOverdue => 'Overdue';

  @override
  String get settlementParty => 'Worker or transporter';

  @override
  String get settlementAmount => 'Amount';

  @override
  String get settlementDueDate => 'Due date';

  @override
  String get settlementNote => 'Note';

  @override
  String get settlementAddEntry => 'Add ledger entry';

  @override
  String get settlementSave => 'Save';

  @override
  String get settlementNoEntries => 'No settlement entries for this account.';

  @override
  String get settlementLegacyNotice =>
      'Historical transactions are unchanged and are not included in this ledger. No due dates or allocations were inferred.';

  @override
  String get settlementReverse => 'Reverse entry';

  @override
  String get settlementReverseReason => 'Reason for reversal';

  @override
  String get settlementReverseConfirm =>
      'Reverse this entry? The original record will remain in the audit history.';

  @override
  String get settlementPartyRequired => 'Select a worker or transporter.';

  @override
  String get settlementAmountInvalid => 'Enter an amount greater than zero.';

  @override
  String get settlementDueDateRequired =>
      'A due date is required for a new obligation.';

  @override
  String get settlementSaved => 'Settlement entry saved.';

  @override
  String get settlementReviewSource => 'Source or review reference';

  @override
  String get settlementWorkerEarning => 'Earning';

  @override
  String get settlementWorkerAdvance => 'Advance';

  @override
  String get settlementTransporterCharge => 'Charge';

  @override
  String get settlementTransporterPayment => 'Payment';

  @override
  String get settlementAuditHistory => 'Audit history';

  @override
  String get settlementAuditEntryCreated => 'Ledger entry recorded';

  @override
  String get settlementAuditEntryReversed => 'Ledger entry reversed';

  @override
  String get settlementAuditAllocationCreated => 'Amount allocated';

  @override
  String get settlementAuditAllocationReversed => 'Allocation reversed';

  @override
  String get settlementEntryType => 'Entry type';

  @override
  String get settlementReversalEntry => 'Reversal';

  @override
  String get settlementHistoricalReview => 'Historical transaction review';

  @override
  String get settlementReviewAction => 'Record review';

  @override
  String get settlementReviewed => 'Reviewed';

  @override
  String get settlementNotReviewed => 'Not reviewed';

  @override
  String get settlementDeletedRecord => 'Logically deleted';

  @override
  String get settlementOriginalType => 'Original type';

  @override
  String get settlementReviewNote => 'Review decision and note';

  @override
  String get settlementAuditHistoricalReviewRecorded =>
      'Historical record reviewed';

  @override
  String get currencyCodeLabel => 'Currency';

  @override
  String get reportCampaign => 'Campaign report';

  @override
  String get reportCosts => 'Costs report';

  @override
  String get reportWorkerStatement => 'Worker statement';

  @override
  String get reportTransporterStatement => 'Transporter statement';

  @override
  String get reportMosqueStatus => 'Mosque status';

  @override
  String get reportSelectCampaign => 'Select campaign';

  @override
  String get reportSelectParty => 'Select a person';

  @override
  String get reportGenerateButton => 'Generate report';

  @override
  String get reportPreviewTitle => 'Report preview';

  @override
  String get reportExportExcelButton => 'Export Excel';

  @override
  String get reportShareButton => 'Share file';

  @override
  String get reportGeneratedAt => 'Generated at';

  @override
  String get reportNoData => 'There is no data for this report.';

  @override
  String get reportSectionCampaign => 'Campaign details';

  @override
  String get reportSectionContributions => 'Donor contributions';

  @override
  String get reportSectionEstimates => 'Cost estimate';

  @override
  String get reportSectionPurchases => 'Actual purchases';

  @override
  String get reportSectionPurchaseTotals => 'Purchase totals by currency';

  @override
  String get reportSectionAccount => 'Account';

  @override
  String get reportSectionLedger => 'Settlement ledger entries';

  @override
  String get reportSectionBalances => 'Balances by currency';

  @override
  String get reportSectionMosques => 'Mosque task status';

  @override
  String get reportSectionTaskStatuses => 'Task status summary';

  @override
  String get reportRecordIdLabel => 'ID';

  @override
  String get reportReceivedAmountLabel => 'Received amount';

  @override
  String get reportStartDateLabel => 'Start date';

  @override
  String get reportEndDateLabel => 'End date';

  @override
  String get reportDonorNameLabel => 'Donor';

  @override
  String get reportCarpetQuantityLabel => 'Carpet quantity';

  @override
  String get reportInsulationQuantityLabel => 'Insulation quantity';

  @override
  String get reportGlueQuantityLabel => 'Glue quantity';

  @override
  String get reportEstimatedTotalLabel => 'Estimated total';

  @override
  String get reportMaterialTypeLabel => 'Material';

  @override
  String get reportUnitPriceLabel => 'Unit price';

  @override
  String get reportTotalLabel => 'Total';

  @override
  String get reportSupplierLabel => 'Supplier';

  @override
  String get reportPurchaseDateLabel => 'Purchase date';

  @override
  String get reportPartyNameLabel => 'Account name';

  @override
  String get reportEntryKindLabel => 'Entry type';

  @override
  String get reportAllocatedAmountLabel => 'Allocated amount';

  @override
  String get reportSourceLabel => 'Source';

  @override
  String get reportEffectLabel => 'Effect';

  @override
  String get reportTaskStatusLabel => 'Task status';

  @override
  String get reportStatusCountLabel => 'Count';

  @override
  String get reportDeliveredCarpetLabel => 'Carpet delivered';

  @override
  String get reportDeliveredInsulationLabel => 'Insulation delivered';

  @override
  String get reportDeliveredGlueLabel => 'Glue delivered';

  @override
  String get reportShareError => 'The file could not be shared.';

  @override
  String get reportSharePdf => 'Create and share PDF';

  @override
  String get reportShareExcel => 'Create and share Excel';

  @override
  String get mosqueDetailsSection => 'Mosque details';

  @override
  String get mosquePersonnelSection => 'Imams and agents';

  @override
  String get addImamAction => 'Add imam';

  @override
  String get addAgentAction => 'Add agent';

  @override
  String get personRoleLabel => 'Role';

  @override
  String get imamRoleLabel => 'Imam';

  @override
  String get agentRoleLabel => 'Agent';

  @override
  String get purchaseDetailsSection => 'Purchase details';

  @override
  String get purchaseSupplierSection => 'Supplier and date';

  @override
  String get supplierNameOptionalLabel => 'Supplier name (optional)';

  @override
  String get purchaseDateLabel => 'Purchase date';

  @override
  String get removeAssignmentLabel => 'Remove assignment';

  @override
  String removeAssignmentConfirmation(String worker) {
    return 'Remove $worker from this task?';
  }

  @override
  String editWorkerAssignmentTitle(String worker) {
    return 'Edit assignment for $worker';
  }

  @override
  String allocateWorkerTitle(String worker) {
    return 'Assign $worker';
  }

  @override
  String get workerAssignmentSection => 'Assignment details';

  @override
  String get areaSquareMeterUnit => 'm²';

  @override
  String get expectedEarningsLabel => 'Expected earnings (YER)';

  @override
  String get assignmentAreaInvalid => 'Enter an area greater than zero.';

  @override
  String get assignmentEarningsInvalid => 'Enter a valid non-negative amount.';

  @override
  String get resourcesTabLabel => 'Resources';

  @override
  String get appLockTitle => 'App lock';

  @override
  String get setAppPasswordTitle => 'Set app password';

  @override
  String get passwordLabel => 'Password';

  @override
  String get unlockButton => 'Unlock';

  @override
  String get savePasswordButton => 'Save password';

  @override
  String get passwordsMustMatchError => 'Passwords must match.';

  @override
  String get appPasswordSaveError => 'Could not save the app password.';

  @override
  String get incorrectPasswordError => 'Incorrect password.';

  @override
  String get appPasswordVerifyError => 'Could not verify the app password.';

  @override
  String get passwordsDoNotMatchError => 'Passwords do not match.';

  @override
  String get passwordChangedSuccessBody => 'Password changed successfully.';

  @override
  String get profileAdminTitle => 'Ahmed Mohammed (Operations Manager)';

  @override
  String get deletePurchaseTitle => 'Delete purchase';

  @override
  String get deletePurchaseConfirmationBody =>
      'Are you sure you want to delete this purchase?';

  @override
  String get currentCampaignLabel => 'Current campaign';

  @override
  String targetMosquesCountLabel(int count) {
    return 'Target mosques: $count';
  }

  @override
  String completionProgressLabel(int completed, int total) {
    return 'Completion: $completed/$total';
  }

  @override
  String get allTasksFilterLabel => 'All';

  @override
  String get pendingTasksFilterLabel => 'Pending';

  @override
  String get inProgressTasksFilterLabel => 'In progress';

  @override
  String get completedTasksFilterLabel => 'Completed';

  @override
  String get noTasksForFilterBody => 'No tasks match the selected filter.';

  @override
  String get fallbackMosqueNameLabel => 'Unknown mosque';

  @override
  String get fallbackMosqueDistrictLabel => 'Unknown district';

  @override
  String get fallbackMosqueCityLabel => 'Unknown city';

  @override
  String get fallbackWorkerNameLabel => 'Field worker';

  @override
  String get noWorkersAssignedToTaskBody =>
      'No workers have been assigned to this task yet.';

  @override
  String get carpetProductDescription => 'High-quality Belgian carpet';

  @override
  String get insulationProductDescription => 'National insulating felt (10 mm)';

  @override
  String get glueProductDescription => 'Turkish adhesive for mosques';

  @override
  String deliveredAmountLabel(String amount, String unit) {
    return 'Delivered: $amount $unit';
  }

  @override
  String jumboGlueBoxesLabel(int count) {
    return '$count jumbo boxes';
  }

  @override
  String glueBoxesLabel(int count) {
    return '$count boxes';
  }

  @override
  String assignedAreaValueLabel(String area) {
    return '$area m²';
  }

  @override
  String workerCountValueLabel(int count) {
    return '$count workers';
  }

  @override
  String get supplierLabel => 'Supplier';

  @override
  String get missionAddedSuccessBody => 'Campaign added successfully.';

  @override
  String get missionUpdatedSuccessBody => 'Campaign updated successfully.';

  @override
  String get missionDeletedSuccessBody => 'Campaign deleted successfully.';

  @override
  String get donorAddedSuccessBody => 'Donor added successfully.';

  @override
  String get donorUpdatedSuccessBody => 'Donor updated successfully.';

  @override
  String get donorDeletedSuccessBody => 'Donor deleted successfully.';

  @override
  String get costEstimateAddedSuccessBody =>
      'Cost estimate added successfully.';

  @override
  String get costEstimateUpdatedSuccessBody =>
      'Cost estimate updated successfully.';

  @override
  String get missionDonorAddedSuccessBody => 'Contribution added successfully.';

  @override
  String get missionDonorDeletedSuccessBody =>
      'Contribution deleted successfully.';

  @override
  String get workerAssignedSuccessBody => 'Worker assigned successfully.';

  @override
  String get workerAssignmentUpdatedSuccessBody =>
      'Worker assignment updated successfully.';

  @override
  String get workerRemovedSuccessBody => 'Worker removed from the task.';

  @override
  String get missionTaskValuesInvalidError =>
      'The mosque task details are invalid.';

  @override
  String get missionTaskStatusInvalidError =>
      'The mosque task status is invalid.';

  @override
  String get missionTaskStatusTransitionInvalidError =>
      'The task cannot transition to the selected status.';

  @override
  String get deliveredQuantitiesNonNegativeError =>
      'Delivered quantities cannot be negative.';

  @override
  String get deliveredQuantitiesExceedPlannedError =>
      'Delivered quantities cannot exceed the planned quantities.';

  @override
  String get arabicLanguageLabel => 'Arabic';

  @override
  String get englishLanguageLabel => 'English';
}
