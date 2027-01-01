// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'تطبيق إدارة سجاد المساجد';

  @override
  String get dashboardTitle => 'لوحة التحكم';

  @override
  String get missionsTitle => 'المهام';

  @override
  String get mosquesTitle => 'المساجد';

  @override
  String get donorsTitle => 'فاعلو الخير';

  @override
  String get donorManagementTitle => 'إدارة فاعلي الخير';

  @override
  String get donorReviewTab => 'مراجعة الفروقات';

  @override
  String get donorRecordsTab => 'فاعلو الخير';

  @override
  String get donorAddAction => 'إضافة فاعل خير';

  @override
  String get donorEditAction => 'تعديل فاعل خير';

  @override
  String get donorDeleteConfirm =>
      'هل تريد حذف فاعل الخير؟ ستبقى مساهماته المسجلة في الحملات محفوظة.';

  @override
  String get donorRequiredField => 'هذا الحقل مطلوب';

  @override
  String get donorContributionAction => 'مساهمات الحملات';

  @override
  String get donorContributionTitle => 'مساهمة في حملة';

  @override
  String get donorCampaignLabel => 'الحملة';

  @override
  String get donorContributionAmountLabel => 'مبلغ المساهمة';

  @override
  String get donorContributionInvalid => 'أدخل مبلغًا صالحًا غير سالب';

  @override
  String get donorContributionSaved => 'تم حفظ المساهمة';

  @override
  String get donorNoCampaigns => 'أنشئ حملة قبل تسجيل مساهمة.';

  @override
  String get campaignsLoadingLabel => 'لا تزال الحملات قيد التحميل.';

  @override
  String get donorNoRecords => 'لم تتم إضافة فاعلي خير بعد.';

  @override
  String get donorReconciliationLoading => 'جارٍ تحميل تقرير المطابقة...';

  @override
  String get donorReconciliationEmpty => 'لا توجد حملات لمراجعتها.';

  @override
  String get donorReconciliationReferenceAmount => 'مجموع mission_donors';

  @override
  String get donorReconciliationComparedAmount => 'المبلغ المستلم في الحملة';

  @override
  String get donorReconciliationSourceReference =>
      'المصدر المرجعي: مساهمات فاعلي الخير بالحملة';

  @override
  String get donorReconciliationSourceCompared =>
      'المقارنة مع: المبلغ المستلم في الحملة';

  @override
  String get donorReconciliationPending => 'بحاجة إلى مراجعة';

  @override
  String get donorReconciliationMatched => 'متطابق';

  @override
  String get donorReconciliationReviewed => 'تمت المراجعة';

  @override
  String get donorReconciliationMarkReviewed => 'تحديد كمُراجع';

  @override
  String get donorReconciliationNoteTitle => 'ملاحظة المراجعة';

  @override
  String get donorReconciliationNoteHint =>
      'اشرح القرار اليدوي. لن تُعدّل قيم المصادر.';

  @override
  String get donorReconciliationNoteRequired => 'ملاحظة المراجعة مطلوبة';

  @override
  String get donorReconciliationReviewSaved => 'تم حفظ المراجعة';

  @override
  String get donorReconciliationMissingAmount => 'غير مسجل';

  @override
  String get donorOpenManagementTooltip => 'إدارة فاعلي الخير والمساهمات';

  @override
  String get workersTitle => 'المفرشون';

  @override
  String get transportersTitle => 'الناقلون';

  @override
  String get reportsTitle => 'التقارير';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get lockScreenTitle => 'قفل التطبيق';

  @override
  String get enterPasswordHint => 'أدخل كلمة المرور';

  @override
  String get incorrectPasswordBody =>
      'كلمة المرور غير صحيحة، يرجى المحاولة مرة أخرى';

  @override
  String get saveButton => 'حفظ';

  @override
  String get cancelButton => 'إلغاء';

  @override
  String get deleteButton => 'حذف';

  @override
  String get editButton => 'تعديل';

  @override
  String get addButton => 'إضافة';

  @override
  String get searchHint => 'بحث...';

  @override
  String get noDataBody => 'لا توجد بيانات لعرضها حالياً';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get phoneLabel => 'رقم الهاتف';

  @override
  String get notesLabel => 'ملاحظات العمل';

  @override
  String get addressLabel => 'العنوان';

  @override
  String get cityLabel => 'المدينة';

  @override
  String get districtLabel => 'الحي';

  @override
  String get villageLabel => 'القرية';

  @override
  String get priorityLabel => 'الأولوية';

  @override
  String get statusLabel => 'الحالة';

  @override
  String get transactionAdvance => 'سلفة';

  @override
  String get transactionEarning => 'استحقاق';

  @override
  String get donorListTitle => 'قائمة فاعلي الخير';

  @override
  String get addDonorTitle => 'إضافة فاعل خير';

  @override
  String get editDonorTitle => 'تعديل فاعل خير';

  @override
  String get donorDetailsTitle => 'تفاصيل فاعل خير';

  @override
  String get searchDonorHint => 'البحث عن متبرع...';

  @override
  String donorMissionsCount(Object count) {
    return '$count مهمة';
  }

  @override
  String get addedDateLabel => 'تاريخ الإضافة';

  @override
  String get workersListTitle => 'قائمة المفرشين';

  @override
  String get addWorkerTitle => 'إضافة مفرش';

  @override
  String get editWorkerTitle => 'تعديل مفرش';

  @override
  String get workerDetailsTitle => 'تفاصيل المفرش';

  @override
  String get searchWorkerHint => 'البحث عن مفرش...';

  @override
  String get totalWorkers => 'إجمالي المفرشين';

  @override
  String get activeTeams => 'فرق نشطة';

  @override
  String get availableLabel => 'متوفر';

  @override
  String get unavailableLabel => 'غير متوفر';

  @override
  String get roleLabel => 'الدور/المهنة';

  @override
  String get ratingLabel => 'التقييم';

  @override
  String get missionsLabel => 'المهام';

  @override
  String get workerAccountTitle => 'كشف حساب المفرش';

  @override
  String get accountBalance => 'الرصيد الحالي';

  @override
  String get totalEarningsLabel => 'إجمالي الاستحقاقات';

  @override
  String get totalAdvancesLabel => 'إجمالي السلف';

  @override
  String get addTransactionTitle => 'إضافة حركة مالية';

  @override
  String get amountLabel => 'المبلغ';

  @override
  String get transactionTypeLabel => 'نوع الحركة';

  @override
  String get descriptionLabel => 'الوصف';

  @override
  String get deleteWorkerTitle => 'حذف المفرش';

  @override
  String get deleteWorkerConfirm => 'هل أنت متأكد من حذف المفرش';

  @override
  String get transactionHistoryLabel => 'سجل المعاملات';

  @override
  String get financialSummaryLabel => 'الملخص المالي';

  @override
  String get exportPdfButton => 'تصدير PDF';

  @override
  String get idNumberLabel => 'رقم الهوية';

  @override
  String get transportersListTitle => 'قائمة الناقلين';

  @override
  String get addTransporterTitle => 'إضافة ناقل';

  @override
  String get editTransporterTitle => 'تعديل ناقل';

  @override
  String get transporterDetailsTitle => 'تفاصيل الناقل';

  @override
  String get searchTransporterHint => 'البحث عن ناقل...';

  @override
  String get totalTransporters => 'إجمالي الناقلين';

  @override
  String get transporterAccountTitle => 'كشف حساب الناقل';

  @override
  String get deleteTransporterTitle => 'حذف الناقل';

  @override
  String get deleteTransporterConfirm => 'هل أنت متأكد من حذف الناقل';

  @override
  String get transporterTypeLabel => 'نوع الوسيلة/الناقل';

  @override
  String get transporterTypePickup => 'ونيت (شاحنة صغيرة)';

  @override
  String get transporterTypeDina => 'دينا (شاحنة متوسطة)';

  @override
  String get transporterTypeTrailer => 'تريلا (شاحنة ثقيلة)';

  @override
  String get statusSurveying => 'معاينة';

  @override
  String get statusEstimating => 'تقدير تكلفة';

  @override
  String get statusPendingApproval => 'بانتظار الموافقة';

  @override
  String get statusApproved => 'معتمدة';

  @override
  String get statusPurchasing => 'تأمين مواد';

  @override
  String get statusExecuting => 'قيد التنفيذ';

  @override
  String get statusSettling => 'قيد التصفية';

  @override
  String get statusCompleted => 'مكتملة';

  @override
  String get statusCanceled => 'ملغاة';

  @override
  String get missionListTitle => 'قائمة المهام';

  @override
  String get addMissionTitle => 'إضافة مهمة جديدة';

  @override
  String get editMissionTitle => 'تعديل المهمة';

  @override
  String get missionDetailsTitle => 'تفاصيل المهمة';

  @override
  String get searchMissionHint => 'البحث عن مهمة أو مسجد...';

  @override
  String get totalMissionsLabel => 'إجمالي المهام';

  @override
  String get pendingMissionsLabel => 'مهام معلقة';

  @override
  String get completedMissionsLabel => 'مهام مكتملة';

  @override
  String get canceledMissionsLabel => 'مهام ملغاة';

  @override
  String get completionRateLabel => 'نسبة الإنجاز';

  @override
  String get mosqueNameLabel => 'اسم المسجد';

  @override
  String get missionDashboardTitle => 'لوحة تحكم المهام';

  @override
  String get addMosqueTitle => 'إضافة مسجد للمهمة';

  @override
  String get editMosqueTitle => 'تعديل بيانات المسجد';

  @override
  String get mosqueDetailsTitle => 'تفاصيل المسجد';

  @override
  String get imamNameLabel => 'اسم الإمام';

  @override
  String get imamPhoneLabel => 'رقم هاتف الإمام';

  @override
  String get carpetAreaLabel => 'مساحة السجاد (م٢)';

  @override
  String get insulationAreaLabel => 'مساحة العازل (م٢)';

  @override
  String get glueCountLabel => 'كمية الغراء (علبة)';

  @override
  String get priorityImportant => 'أولوية قصوى';

  @override
  String get priorityNormal => 'عادي';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusCompletedStatus => 'تم الإنجاز';

  @override
  String get taskNumberLabel => 'رقم المهمة المتسلسل';

  @override
  String get addMissionTaskTitle => 'إضافة زيارة مسجد';

  @override
  String get editMissionTaskTitle => 'تعديل زيارة المسجد';

  @override
  String get updateDeliveredQuantitiesTitle => 'تحديث الكميات المستلمة';

  @override
  String get invalidNonNegativeNumber => 'أدخل رقمًا أكبر من أو يساوي صفرًا';

  @override
  String get invalidNonNegativeInteger =>
      'أدخل عددًا صحيحًا أكبر من أو يساوي صفرًا';

  @override
  String get noMosquesForMissionMessage => 'أضف مسجدًا قبل إنشاء زيارة';

  @override
  String get assignedWorkersLabel => 'المفرشون المعينون';

  @override
  String get deliveryDetailsLabel => 'تفاصيل الاستلام';

  @override
  String get deliveredCarpetLabel => 'سجاد مستلم';

  @override
  String get deliveredInsulationLabel => 'عازل مستلم';

  @override
  String get deliveredGlueLabel => 'غراء مستلم';

  @override
  String get locationCoordinatesLabel => 'إحداثيات الموقع (GPS)';

  @override
  String get latitudeLabel => 'خط العرض';

  @override
  String get longitudeLabel => 'خط الطول';

  @override
  String get addWorkerToMosque => 'تعيين مفرش للمسجد';

  @override
  String get mosquesEmptyList => 'لم يتم إضافة مساجد لهذه المهمة بعد';

  @override
  String get costEstimationTitle => 'تقدير التكاليف';

  @override
  String get costEstimateFormTitle => 'نموذج تقدير التكاليف';

  @override
  String get materialCostsSection => 'تكاليف المواد';

  @override
  String get laborAndTransportSection => 'تكاليف العمالة والنقل';

  @override
  String get carpetPricePerMeter => 'سعر متر السجاد';

  @override
  String get insulationPricePerMeter => 'سعر متر العازل';

  @override
  String get gluePricePerUnit => 'سعر علبة الغراء';

  @override
  String get installationPricePerMeter => 'سعر تركيب المتر';

  @override
  String get transportCost => 'تكاليف النقل (مواد)';

  @override
  String get workerTransportCost => 'نقل العمال';

  @override
  String get estimatedTotal => 'الإجمالي التقديري';

  @override
  String get saveDraft => 'حفظ كمسودة';

  @override
  String get approveEstimate => 'اعتماد التقدير';

  @override
  String get currencyRial => 'ريال يمني';

  @override
  String get costSummaryTitle => 'ملخص التكاليف';

  @override
  String get costEstimateQuantitySource =>
      'الكميات مأخوذة من مجموع الكميات المخططة في مهام الحملة غير المحذوفة.';

  @override
  String get costEstimateSquareMeterUnit => 'م²';

  @override
  String get costEstimateGlueUnit => 'علبة';

  @override
  String get costEstimateFixedUnit => 'مبلغ ثابت';

  @override
  String get costEstimateSaved => 'تم حفظ تقدير التكلفة.';

  @override
  String get shareReport => 'مشاركة التقرير';

  @override
  String get exportPdf => 'تصدير PDF';

  @override
  String get whatsappShare => 'مشاركة واتساب';

  @override
  String get itemLabel => 'البند';

  @override
  String get quantityLabel => 'الكمية';

  @override
  String get priceLabel => 'السعر';

  @override
  String get totalLabel => 'الإجمالي';

  @override
  String get carpetItem => 'سجاد';

  @override
  String get insulationItem => 'عازل';

  @override
  String get glueItem => 'غراء';

  @override
  String get laborItem => 'أجور عمال (فرش)';

  @override
  String get transportItem => 'نقل لوجستي';

  @override
  String get workerTransportItem => 'مواصلات عمال';

  @override
  String get purchasesTitle => 'المشتريات';

  @override
  String get addPurchase => 'إضافة عملية شراء';

  @override
  String get purchaseSummaryTitle => 'ملخص المشتريات';

  @override
  String get materialCarpet => 'سجاد';

  @override
  String get materialInsulation => 'عازل';

  @override
  String get materialGlue => 'غراء';

  @override
  String get routePlanningTitle => 'خارطة الطريق';

  @override
  String get saveOrder => 'حفظ الترتيب';

  @override
  String get dragToReorder => 'اسحب لإعادة الترتيب';

  @override
  String get savedSuccessfully => 'تم الحفظ بنجاح';

  @override
  String get noDataFound => 'لا يوجد اي بيانات';

  @override
  String get taskExecutionTitle => 'تنفيذ المهام';

  @override
  String get executionDashboardTitle => 'لوحة التنفيذ';

  @override
  String get mosqueTaskTitle => 'مهمة المسجد';

  @override
  String get deliverMaterialsButton => 'استلام المواد';

  @override
  String get assignWorkersButton => 'تعيين المفرشين';

  @override
  String get payAdvanceButton => 'صرف سلفة';

  @override
  String get completeTaskButton => 'إكمال المهمة';

  @override
  String get executionSummaryLabel => 'ملخص التنفيذ';

  @override
  String get earnedAmountLabel => 'المبلغ المستحق';

  @override
  String get advanceAmountLabel => 'مبلغ السلفة';

  @override
  String get availableWorkersLabel => 'المفرشون المتاحون';

  @override
  String get noWorkersAssignedBody => 'لم يتم تعيين مفرشين لهذا المسجد.';

  @override
  String get materialsDeliveredBody => 'تم تسليم المواد للمسجد بنجاح.';

  @override
  String get advancePaidBody => 'تم صرف السلفة بنجاح.';

  @override
  String get taskCompletedBody => 'تم إكمال مهمة المسجد وتوزيع الأجور.';

  @override
  String get totalEarningsCalculatedBody =>
      'تم حساب وتوزيع الأجور على المفرشين المعينين بالتساوي.';

  @override
  String get mediaTypeImage => 'صورة';

  @override
  String get mediaTypeVideo => 'فيديو';

  @override
  String get mediaGalleryAll => 'الكل';

  @override
  String get mediaGalleryImages => 'الصور';

  @override
  String get mediaGalleryVideos => 'الفيديو';

  @override
  String get mediaEmptyTitle => 'لا توجد وسائط بعد.';

  @override
  String get mediaEmptyBody => 'أضف صورة أو فيديو لتوثيق العمل الميداني.';

  @override
  String get addFieldMediaTitle => 'توثيق عمل جديد';

  @override
  String get mediaCaptionLabel => 'ملاحظة / وصف التوثيق';

  @override
  String get mediaCaptionHint => 'اكتب وصفًا مختصرًا';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get recordVideo => 'تسجيل فيديو';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get deleteMediaTitle => 'حذف الوسيط';

  @override
  String get deleteMediaConfirmation =>
      'سيتم حذف الأصل والنسخة ذات العلامة المائية من الجهاز. هل تريد المتابعة؟';

  @override
  String get mediaInsufficientStorage =>
      'المساحة المتاحة غير كافية لحفظ هذا الوسيط. أفرغ مساحة ثم حاول مجددًا.';

  @override
  String get mediaSaveFailed =>
      'تعذر حفظ الوسيط. تحقق من المساحة وحاول مجددًا.';

  @override
  String get mediaDeleteFailed =>
      'تعذر إكمال حذف الوسيط؛ قد يبقى ملف داخلي غير معروض.';

  @override
  String get mediaPickerFailed => 'تعذر فتح الكاميرا أو معرض الوسائط.';

  @override
  String get mediaUnavailable => 'الملف غير متاح أو تعذر فتحه.';

  @override
  String get mediaAddedSuccess => 'تم حفظ الوسيط بنجاح';

  @override
  String get mediaDeletedSuccess => 'تم حذف الوسيط بنجاح';

  @override
  String get documentationTitle => 'التوثيق المرئي';

  @override
  String get addPhoto => 'إضافة صورة';

  @override
  String get addVideo => 'إضافة فيديو';

  @override
  String watermarkFormat(Object date, Object mosqueName, Object taskNumber) {
    return '$mosqueName - $date - رقم المهمة $taskNumber';
  }

  @override
  String get comprehensiveMissionReport => 'تقرير المهمة الشامل';

  @override
  String get comprehensiveMissionReportDesc =>
      'نظرة بانورامية على كافة مراحل العمل، من القياس حتى التسليم النهائي، متضمناً صور الموقع والجدول الزمني.';

  @override
  String get detailedCostReport => 'تقرير التكاليف المفصل';

  @override
  String get detailedCostReportDesc =>
      'تحليل مالي دقيق للمشتريات، المواد، والعمالة مع رصد الانحرافات عن الميزانية.';

  @override
  String get workerStatements => 'كشف حساب المفرشين';

  @override
  String get workerStatementsDesc =>
      'متابعة مستحقات العمال والمهام المنجزة ميدانياً لكل فريق.';

  @override
  String get transporterStatements => 'كشف حساب الناقلين';

  @override
  String get transporterStatementsDesc =>
      'سجل الرحلات اللوجستية وتكاليف النقل بين المخازن والمساجد.';

  @override
  String get mosqueStatusReport => 'تقرير حالة المساجد';

  @override
  String get mosqueStatusReportDesc =>
      'تتبع حالة الفرش الحالية، احتياجات الصيانة، والمساجد التي تتطلب تجديداً عاجلاً.';

  @override
  String get viewReport => 'عرض التقرير';

  @override
  String get openFinancialRecords => 'فتح السجلات المالية';

  @override
  String get downloadLocationList => 'تحميل قائمة المواقع';

  @override
  String get smartAnalytics => 'تحليلات ذكية';

  @override
  String get smartAnalyticsDesc =>
      'احصل على تنبؤات لاحتياجات الصيانة والميزانية القادمة';

  @override
  String get openDashboard => 'فتح لوحة التحكم';

  @override
  String get selectMission => 'اختر المهمة';

  @override
  String get reportViewer => 'عارض التقارير';

  @override
  String get securitySection => 'الحماية والأمان';

  @override
  String get appearanceSection => 'المظهر';

  @override
  String get backupSection => 'النسخ الاحتياطي';

  @override
  String get aboutSection => 'حول التطبيق';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get oldPassword => 'كلمة المرور القديمة';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get autoLock => 'القفل التلقائي';

  @override
  String get autoLock1Min => 'بعد دقيقة واحدة';

  @override
  String get autoLock5Min => 'بعد 5 دقائق';

  @override
  String get autoLock15Min => 'بعد 15 دقيقة';

  @override
  String get autoLockNever => 'أبداً';

  @override
  String get themeModeLight => 'فاتح';

  @override
  String get themeModeDark => 'داكن';

  @override
  String get themeModeSystem => 'تلقائي (حسب النظام)';

  @override
  String get defaultCurrency => 'العملة الافتراضية';

  @override
  String get exportDatabase => 'نسخ احتياطي لقاعدة البيانات';

  @override
  String get importDatabase => 'استعادة قاعدة البيانات';

  @override
  String get backupSuccess => 'تم إنشاء النسخة الاحتياطية بنجاح';

  @override
  String get backupPasswordDialogTitle => 'حماية النسخة الاحتياطية';

  @override
  String get backupPasswordDialogMessage =>
      'اختر كلمة مرور من 12 حرفاً على الأقل. ستحتاج إليها عند استعادة هذه النسخة.';

  @override
  String get backupPasswordHint => 'كلمة مرور النسخة الاحتياطية';

  @override
  String get backupPasswordLengthError =>
      'استخدم 12 حرفاً على الأقل لكلمة مرور النسخة الاحتياطية';

  @override
  String get backupButtonLabel => 'إنشاء النسخة الاحتياطية';

  @override
  String get restorePasswordDialogTitle => 'فتح النسخة الاحتياطية';

  @override
  String get restorePasswordDialogMessage =>
      'أدخل كلمة المرور التي استُخدمت عند إنشاء هذه النسخة.';

  @override
  String get restoreLegacyWarning =>
      'ملف قاعدة البيانات القديم هذا لا يحتوي على الوسائط. ستبقى الوسائط الموجودة على هذا الجهاز كما هي.';

  @override
  String get backupError => 'فشل إنشاء النسخة الاحتياطية';

  @override
  String get restoreSuccess =>
      'تم استعادة البيانات بنجاح، سيتم إعادة تشغيل التطبيق';

  @override
  String get restoreError => 'فشل استعادة البيانات، تأكد من صحة الملف';

  @override
  String get restoreWarning =>
      'تحذير: استعادة البيانات ستؤدي لاستبدال البيانات الحالية بالكامل. هل تريد الاستمرار؟';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get developerInfo => 'معلومات المطور';

  @override
  String get passwordChangedSuccess => 'تم تغيير كلمة المرور بنجاح';

  @override
  String get passwordMismatch => 'كلمة المرور غير متطابقة';

  @override
  String get invalidOldPassword => 'كلمة المرور القديمة غير صحيحة';

  @override
  String get notificationTypeOverdueTask => 'مهمة متأخرة';

  @override
  String get notificationTypeOverdueCampaign => 'حملة متأخرة';

  @override
  String get notificationTypeUnpaidWorker => 'مستحقات عامل';

  @override
  String get notificationTypeUnpaidTransporter => 'مستحقات ناقل';

  @override
  String get notificationTypeStalledMission => 'مهمة متعثرة';

  @override
  String overdueCampaignNotificationBody(Object campaignName) {
    return 'انتهى موعد حملة «$campaignName».';
  }

  @override
  String stalledCampaignNotificationBody(Object campaignName, int days) {
    return 'لم تُحدّث حملة «$campaignName» منذ $days أيام.';
  }

  @override
  String overdueTaskNotificationBody(
    int taskNumber,
    Object mosqueName,
    Object campaignName,
  ) {
    return 'المهمة $taskNumber في مسجد «$mosqueName» ضمن حملة «$campaignName» متأخرة.';
  }

  @override
  String overdueWorkerSettlementNotificationBody(
    Object partyName,
    Object campaignName,
    Object amount,
  ) {
    return 'للعامل «$partyName» مستحق متبقٍ قدره $amount في حملة «$campaignName».';
  }

  @override
  String overdueTransporterSettlementNotificationBody(
    Object partyName,
    Object campaignName,
    Object amount,
  ) {
    return 'للناقل «$partyName» مستحق متبقٍ قدره $amount في حملة «$campaignName».';
  }

  @override
  String get taskDueDateLabel => 'تاريخ الاستحقاق';

  @override
  String get noTaskDueDate => 'دون موعد';

  @override
  String get selectDateLabel => 'اختيار تاريخ';

  @override
  String get clearDateLabel => 'مسح التاريخ';

  @override
  String get localNotificationsEnabledTitle => 'التنبيهات المحلية';

  @override
  String get localNotificationsEnabledDescription =>
      'جدولة تذكير يومي للمواعيد المتأخرة عند توفر إذن Android.';

  @override
  String get localNotificationChannelName => 'تذكيرات المهام';

  @override
  String get localNotificationChannelDescription =>
      'تذكير يومي بالحملات والمهام والمستحقات المتأخرة';

  @override
  String get notificationsEmpty => 'لا توجد إشعارات حالياً';

  @override
  String get markAsRead => 'تحديد كمقروء';

  @override
  String get deleteNotification => 'حذف الإشعار';

  @override
  String get checkNotifications => 'تحديث الإشعارات';

  @override
  String get notificationsGenerated => 'تم تحديث الإشعارات بنجاح';

  @override
  String get settings => 'الإعدادات';

  @override
  String get appearance => 'المظهر';

  @override
  String get theme => 'الثيم';

  @override
  String get currency => 'العملة';

  @override
  String get security => 'الأمان';

  @override
  String get autoLockDesc => 'قفل التطبيق تلقائياً عند الخروج أو عدم النشاط';

  @override
  String get autoLockDuration => 'مدة القفل التلقائي';

  @override
  String get minutes => 'دقائق';

  @override
  String get backupRestore => 'النسخ الاحتياطي والاستعادة';

  @override
  String get backupData => 'نسخ البيانات';

  @override
  String get restoreData => 'استعادة البيانات';

  @override
  String get aboutApp => 'حول التطبيق';

  @override
  String get lightMode => 'وضع النهار';

  @override
  String get darkMode => 'وضع الليل';

  @override
  String get systemMode => 'تلقائي';

  @override
  String get warning => 'تحذير';

  @override
  String get importWarning =>
      'هل أنت متأكد من استعادة البيانات؟ سيتم استبدال البيانات الحالية.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get importSuccess => 'تم استيراد البيانات بنجاح';

  @override
  String get relatedTypeMissionLabel => 'مهمة كبرى';

  @override
  String get relatedTypeMissionTaskLabel => 'مهمة مسجد';

  @override
  String get relatedTypePurchaseLabel => 'عملية شراء';

  @override
  String get relatedTypeWorkerTransactionLabel => 'معاملة مالية لمفرش';

  @override
  String get relatedTypeTransporterTransactionLabel => 'معاملة مالية لناقل';

  @override
  String get mosquesRegistryTitle => 'سجل المساجد';

  @override
  String get searchMosqueHint => 'البحث عن مسجد، حي، أو إمام...';

  @override
  String get needsFlooringStatusLabel => 'يحتاج فرش';

  @override
  String get completedStatusLabel => 'مكتمل';

  @override
  String get quickCallButton => 'اتصال سريع';

  @override
  String get resourcesTitle => 'إدارة الموارد';

  @override
  String get workersTab => 'العمال';

  @override
  String get transportersTab => 'الناقلين';

  @override
  String get donorsTab => 'المتبرعين';

  @override
  String get availableStatusLabel => 'متاح';

  @override
  String get onMissionStatusLabel => 'في مهمة';

  @override
  String get addWorkerDescriptionLabel =>
      'قم بتعبئة بيانات العامل للانضمام إلى فريق الخدمات اللوجستية.';

  @override
  String get basicInformationSectionTitle => 'المعلومات الأساسية';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get enterWorkerNameHint => 'أدخل اسم العامل';

  @override
  String get jobTitleLabel => 'المسمى الوظيفي';

  @override
  String get selectJobTitleHint => 'اختر المسمى الوظيفي';

  @override
  String get contactNumberLabel => 'رقم التواصل';

  @override
  String get experienceSpecializationSectionTitle => 'الخبرة والتخصص';

  @override
  String get specializationLabel => 'التخصص الدقيق';

  @override
  String get specializationHint => 'مثال: حياكة يدوية، قياسات هندسية';

  @override
  String get initialRatingLevelLabel => 'مستوى التقييم الأولي';

  @override
  String get beginnerLabel => 'مبتدئ';

  @override
  String get experiencedLabel => 'متمرس';

  @override
  String get expertLabel => 'خبير';

  @override
  String get identityDataSectionTitle => 'بيانات الهوية';

  @override
  String get nationalIdLabel => 'رقم الهوية الوطنية / الإقامة';

  @override
  String get nationalIdHint => '1XXXXXXXXX';

  @override
  String get nationalIdVerificationInfoLabel =>
      'سيتم التحقق من رقم الهوية آلياً عبر نظام الموارد البشرية.';

  @override
  String get saveWorkerButton => 'حفظ العامل';

  @override
  String get addWorkerPageTitle => 'إضافة عامل جديد';

  @override
  String get campaignsListTitle => 'قائمة الحملات';

  @override
  String get addCampaignButton => 'إضافة حملة';

  @override
  String get campaignTitleLabel => 'اسم الحملة';

  @override
  String get campaignDescriptionLabel => 'وصف الحملة';

  @override
  String get campaignBudgetLabel => 'الميزانية الإجمالية';

  @override
  String get campaignTitleRequired => 'اسم الحملة مطلوب';

  @override
  String get campaignBudgetInvalid => 'أدخل ميزانية صحيحة غير سالبة';

  @override
  String get editCampaignTooltip => 'تعديل الحملة';

  @override
  String get deleteCampaignTooltip => 'حذف الحملة';

  @override
  String get deleteCampaignTitle => 'حذف الحملة';

  @override
  String deleteCampaignConfirmation(Object name) {
    return 'هل تريد حذف الحملة «$name»؟';
  }

  @override
  String get campaignsDescription =>
      'تتبع وإدارة حملات فرش المساجد الجارية والمخطط لها لضمان أعلى معايير الجودة والخدمة لبيوت الله.';

  @override
  String get filterLabel => 'تصفية';

  @override
  String get sortLabel => 'ترتيب';

  @override
  String get activeNow => 'جارية الآن';

  @override
  String get planned => 'مخطط لها';

  @override
  String get completed => 'مكتملة';

  @override
  String get coverageArea => 'نطاق التغطية';

  @override
  String get mosquesCountLabel => 'عدد المساجد';

  @override
  String get budgetProgress => 'تقدم الميزانية';

  @override
  String get fundingComplete => 'اكتمال التمويل';

  @override
  String get manageCampaign => 'إدارة الحملة';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get resourceOverview => 'نظرة عامة على الموارد';

  @override
  String get resourceOverviewDesc =>
      'يتم حالياً توزيع الموارد عبر 3 حملات نشطة. إجمالي مساحة الفرش المتعاقد عليها هذا الشهر بلغت 15,400 متر مربع.';

  @override
  String get installedArea => 'تم تركيبه';

  @override
  String get underPreparation => 'تحت التجهيز';

  @override
  String get assignWorkersPageTitle => 'إدارة فرش المساجد';

  @override
  String get mosqueAreaLabel => 'المنطقة';

  @override
  String get assignedAreaRequiredLabel => 'المساحة المطلوبة';

  @override
  String get expectedDeliveryDateLabel => 'الموعد المتوقع';

  @override
  String availableWorkersTitle(num count) {
    return 'العمال المتاحون ($count)';
  }

  @override
  String get workerSearchHint => 'بحث عن عامل أو تخصص...';

  @override
  String get allocateButton => 'تخصيص';

  @override
  String get selectedWorkersCountLabel => 'العمال المحددين';

  @override
  String get totalAllocatedCapacityLabel => 'القدرة الإجمالية المخصصة';

  @override
  String get confirmAllocationButton => 'تأكيد التخصيص';

  @override
  String get taskDetailsTitle => 'تفاصيل مهمة المسجد';

  @override
  String get taskExecutionProgressTitle => 'تقدم التنفيذ';

  @override
  String get requiredMaterialsSectionTitle => 'المواد المطلوبة';

  @override
  String get workTeamSectionTitle => 'فريق العمل';

  @override
  String get addWorkerButton => 'إضافة عامل';

  @override
  String get uploadExecutionPhotoButton => 'رفع صورة الإنجاز';

  @override
  String get openInMapsButton => 'فتح في الخرائط';

  @override
  String get mediaGalleryTitle => 'توثيق أعمال التنظيف';

  @override
  String get addMediaButton => 'إضافة وسائط';

  @override
  String get totalPhotosLabel => 'الإجمالي';

  @override
  String get pendingReviewLabel => 'بانتظار المراجعة';

  @override
  String get approvedLabel => 'تم اعتمادها';

  @override
  String get approvedBadge => 'معتمد';

  @override
  String get pendingBadge => 'قيد المراجعة';

  @override
  String get noteBadge => 'ملاحظة فنية';

  @override
  String get imageLabel => 'صورة';

  @override
  String get videoLabel => 'فيديو';

  @override
  String get successLabel => 'نجاح';

  @override
  String get errorLabel => 'خطأ';

  @override
  String get taskFinishedSuccess => 'تم إكمال المهمة بنجاح';

  @override
  String get missionTasksTitle => 'مهام المسجد الميدانية';

  @override
  String get executiveDashboardTitle => 'لوحة التحكم التنفيذية';

  @override
  String get executiveDashboardSubtitle =>
      'متابعة حالة مشاريع فرش المساجد والخدمات اللوجستية في الوقت الفعلي.';

  @override
  String get dashboardWelcomeBackLabel => 'أهلاً بعودتك،';

  @override
  String get fieldOperationsSupervisorTitle => 'مشرف التنفيذ الميداني';

  @override
  String get activeCampaignsTitle => 'الحملات الميدانية النشطة';

  @override
  String get noCampaignsMessage => 'لا توجد حملات مسجلة حالياً.';

  @override
  String get draftStatusLabel => 'مسودة';

  @override
  String get viewCampaignDetailsAndTasks => 'عرض التفاصيل والمهام ←';

  @override
  String get allCampaignsFilter => 'الكل';

  @override
  String campaignPeriodLabel(Object start, Object end) {
    return 'الفترة: $start إلى $end';
  }

  @override
  String get retryLabel => 'إعادة المحاولة';

  @override
  String donorMosqueCountLabel(int count) {
    return 'في $count مساجد';
  }

  @override
  String get totalCampaignsLabel => 'إجمالي الحملات';

  @override
  String get activeMissionsLabel => 'المهمات النشطة';

  @override
  String get activeMissionRunning => 'مهمة جارية';

  @override
  String get pendingPreparationLabel => 'مهمات قيد التجهيز';

  @override
  String get annualBudgetStatusLabel => 'حالة الميزانية السنوية';

  @override
  String get actualSpendingLabel => 'الإنفاق الفعلي';

  @override
  String get remainingLabel => 'المتبقي';

  @override
  String get currencySAR => 'ريال سعودي';

  @override
  String get urgentAlertsLabel => 'تنبيهات عاجلة';

  @override
  String get newLabel => 'جديد';

  @override
  String get followUpNowLabel => 'متابعة الآن';

  @override
  String get viewAllTasksLabel => 'عرض كافة المهام';

  @override
  String get recentMosquesServedLabel => 'آخر المساجد المخدومة';

  @override
  String get viewAllLabel => 'عرض الكل';

  @override
  String get completedLabel => 'مكتمل';

  @override
  String get inProgressLabel => 'قيد العمل';

  @override
  String get areaLabel => 'المساحة';

  @override
  String get viewDetailsLabel => 'عرض التفاصيل';

  @override
  String get increaseFromLastMonth => 'زيادة عن الشهر الماضي';

  @override
  String get totalCompletedTasksLabel => 'المهام المكتملة';

  @override
  String get totalPendingTasksLabel => 'المهام المعلقة';

  @override
  String get totalDelayedTasksLabel => 'المهام المتأخرة';

  @override
  String get totalInProgressTasksLabel => 'المهام قيد التنفيذ';

  @override
  String get reloadStatisticsLabel => 'إعادة تحميل الإحصاءات';

  @override
  String get currencyYER => 'YER';

  @override
  String get totalBudgetLabel => 'إجمالي الميزانية';

  @override
  String get totalExpensesLabel => 'إجمالي المصروفات';

  @override
  String get remainingBudgetLabel => 'الميزانية المتبقية';

  @override
  String get notificationsCategoryAll => 'الكل';

  @override
  String get notificationsCategoryOperations => 'عمليات';

  @override
  String get notificationsCategoryFinance => 'مالية';

  @override
  String get urgentNotificationsLabel => 'تنبيهات عاجلة';

  @override
  String get markAllAsReadLabel => 'تحديد الكل كمقروء';

  @override
  String get previousNotificationsLabel => 'الإشعارات السابقة';

  @override
  String get controlCenterLabel => 'مركز التحكم';

  @override
  String unreadNotificationsRequireAction(int count) {
    return 'لديك $count إشعارات غير مقروءة تتطلب إجراءً فورياً.';
  }

  @override
  String get urgentOperationsLabel => 'عاجل • عمليات';

  @override
  String get importantFinanceLabel => 'هام • مالية';

  @override
  String get detailsLabel => 'التفاصيل';

  @override
  String get emailNotificationsLabel => 'البريد الإلكتروني';

  @override
  String get mobileAlertsLabel => 'تنبيهات الجوال';

  @override
  String get generalSettingsTitle => 'الإعدادات العامة';

  @override
  String get autoLockWalletTitle => 'قفل المحفظة تلقائياً';

  @override
  String get backupLocalSubtitle =>
      'إنشاء نسخة احتياطية محلية آمنة لكافة البيانات';

  @override
  String get backupShareLabel => 'مشاركة / حفظ';

  @override
  String get backupShareSubject => 'نسخة احتياطية لقاعدة بيانات Carpets Tasks';

  @override
  String get backupShareText => 'نسخة احتياطية لقاعدة بيانات التطبيق';

  @override
  String get backupShareError => 'تعذرت مشاركة النسخة الاحتياطية';

  @override
  String get backLabel => 'رجوع';

  @override
  String get processingPleaseWait => 'جاري المعالجة... يرجى الانتظار';

  @override
  String get reloadSettingsButton => 'إعادة تحميل الإعدادات';

  @override
  String get restoreFileAccessError => 'تعذر الوصول إلى الملف المحدد';

  @override
  String get restorePickerError => 'تعذر اختيار ملف النسخة الاحتياطية';

  @override
  String get restoreConfirmationTitle => 'تأكيد استعادة البيانات';

  @override
  String get restoreConfirmationMessage =>
      'سيتم استبدال قاعدة البيانات الحالية. ستُنشأ نسخة أمان تلقائية قبل الاستبدال. هل تريد المتابعة؟';

  @override
  String get restoreButton => 'استعادة';

  @override
  String get restorePickerSubtitle => 'اختر ملف نسخة احتياطية صالحاً';

  @override
  String get yemeniRialLabel => 'ريال يمني (YER)';

  @override
  String get profileLabel => 'الملف الشخصي';

  @override
  String get editProfileLabel => 'تعديل البيانات';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get contactNumberSettingsLabel => 'رقم التواصل';

  @override
  String get appearanceLabel => 'المظهر';

  @override
  String get languageAndCurrencyLabel => 'اللغة والعملة';

  @override
  String get interfaceLanguageLabel => 'لغة الواجهة';

  @override
  String get arabicSaudiLabel => 'العربية (السعودية)';

  @override
  String get defaultCurrencyLabel => 'العملة الافتراضية';

  @override
  String get sarCurrencyLabel => 'ريال سعودي (SAR)';

  @override
  String get dataAndBackupLabel => 'البيانات والنسخ الاحتياطي';

  @override
  String get lastBackupLabel => 'آخر نسخة احتياطية';

  @override
  String get backupNowLabel => 'نسخ الآن';

  @override
  String get restoreDataLabel => 'استعادة البيانات';

  @override
  String get exportCsvLabel => 'تصدير كـ CSV';

  @override
  String get securityAndPrivacyLabel => 'الأمان والخصوصية';

  @override
  String get changePasswordLabel => 'تغيير كلمة المرور';

  @override
  String get twoFactorAuthLabel => 'المصادقة الثنائية';

  @override
  String get notEnabledLabel => 'غير مفعل';

  @override
  String get logoutLabel => 'تسجيل الخروج';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidNumberMessage => 'خطأ في الرقم';

  @override
  String get settlementLedgerTitle => 'دفتر التسويات';

  @override
  String get settlementWorker => 'عامل';

  @override
  String get settlementTransporter => 'ناقل';

  @override
  String get settlementObligation => 'التزام';

  @override
  String get settlementPayment => 'دفعة';

  @override
  String get settlementDue => 'المستحق';

  @override
  String get settlementPaid => 'المخصص';

  @override
  String get settlementRemaining => 'المتبقي';

  @override
  String get settlementUnallocated => 'غير المخصص';

  @override
  String get settlementOverdue => 'المتأخر';

  @override
  String get settlementParty => 'العامل أو الناقل';

  @override
  String get settlementAmount => 'المبلغ';

  @override
  String get settlementDueDate => 'تاريخ الاستحقاق';

  @override
  String get settlementNote => 'ملاحظة';

  @override
  String get settlementAddEntry => 'إضافة قيد للدفتر';

  @override
  String get settlementSave => 'حفظ';

  @override
  String get settlementNoEntries => 'لا توجد قيود تسوية لهذا الحساب.';

  @override
  String get settlementLegacyNotice =>
      'المعاملات التاريخية محفوظة كما هي ولا تدخل في هذا الدفتر. لم يُفترض لها تاريخ استحقاق أو تخصيص.';

  @override
  String get settlementReverse => 'عكس القيد';

  @override
  String get settlementReverseReason => 'سبب العكس';

  @override
  String get settlementReverseConfirm =>
      'هل تريد عكس هذا القيد؟ سيبقى القيد الأصلي محفوظاً في سجل التدقيق.';

  @override
  String get settlementPartyRequired => 'اختر عاملاً أو ناقلاً.';

  @override
  String get settlementAmountInvalid => 'أدخل مبلغاً أكبر من صفر.';

  @override
  String get settlementDueDateRequired =>
      'تاريخ الاستحقاق مطلوب للالتزام الجديد.';

  @override
  String get settlementSaved => 'تم حفظ قيد التسوية.';

  @override
  String get settlementReviewSource => 'المصدر أو مرجع المراجعة';

  @override
  String get settlementWorkerEarning => 'استحقاق';

  @override
  String get settlementWorkerAdvance => 'سلفة';

  @override
  String get settlementTransporterCharge => 'تكلفة مستحقة';

  @override
  String get settlementTransporterPayment => 'دفعة';

  @override
  String get settlementAuditHistory => 'سجل التدقيق';

  @override
  String get settlementAuditEntryCreated => 'تسجيل قيد في الدفتر';

  @override
  String get settlementAuditEntryReversed => 'عكس قيد';

  @override
  String get settlementAuditAllocationCreated => 'تخصيص مبلغ';

  @override
  String get settlementAuditAllocationReversed => 'عكس تخصيص';

  @override
  String get settlementEntryType => 'نوع القيد';

  @override
  String get settlementReversalEntry => 'قيد عكسي';

  @override
  String get settlementHistoricalReview => 'مراجعة المعاملات التاريخية';

  @override
  String get settlementReviewAction => 'تسجيل المراجعة';

  @override
  String get settlementReviewed => 'تمت المراجعة';

  @override
  String get settlementNotReviewed => 'لم تتم المراجعة';

  @override
  String get settlementDeletedRecord => 'محذوف منطقيًا';

  @override
  String get settlementOriginalType => 'النوع الأصلي';

  @override
  String get settlementReviewNote => 'قرار وملاحظة المراجعة';

  @override
  String get settlementAuditHistoricalReviewRecorded => 'مراجعة سجل تاريخي';

  @override
  String get currencyCodeLabel => 'رمز العملة';

  @override
  String get reportCampaign => 'تقرير الحملة';

  @override
  String get reportCosts => 'تقرير التكاليف';

  @override
  String get reportWorkerStatement => 'كشف العامل';

  @override
  String get reportTransporterStatement => 'كشف الناقل';

  @override
  String get reportMosqueStatus => 'حالة المساجد';

  @override
  String get reportSelectCampaign => 'اختر الحملة';

  @override
  String get reportSelectParty => 'اختر الاسم';

  @override
  String get reportGenerateButton => 'إنشاء التقرير';

  @override
  String get reportPreviewTitle => 'معاينة التقرير';

  @override
  String get reportExportExcelButton => 'تصدير Excel';

  @override
  String get reportShareButton => 'مشاركة الملف';

  @override
  String get reportGeneratedAt => 'تاريخ الإنشاء';

  @override
  String get reportNoData => 'لا توجد بيانات لهذا التقرير.';

  @override
  String get reportSectionCampaign => 'بيانات الحملة';

  @override
  String get reportSectionContributions => 'مساهمات فاعلي الخير';

  @override
  String get reportSectionEstimates => 'التقدير المعتمد';

  @override
  String get reportSectionPurchases => 'المشتريات الفعلية';

  @override
  String get reportSectionPurchaseTotals => 'إجمالي المشتريات حسب العملة';

  @override
  String get reportSectionAccount => 'الحساب';

  @override
  String get reportSectionLedger => 'قيود دفتر التسوية';

  @override
  String get reportSectionBalances => 'الأرصدة حسب العملة';

  @override
  String get reportSectionMosques => 'حالة زيارات المساجد';

  @override
  String get reportSectionTaskStatuses => 'ملخص حالات الزيارات';

  @override
  String get reportRecordIdLabel => 'المعرف';

  @override
  String get reportReceivedAmountLabel => 'المبلغ المستلم';

  @override
  String get reportStartDateLabel => 'تاريخ البدء';

  @override
  String get reportEndDateLabel => 'تاريخ الانتهاء';

  @override
  String get reportDonorNameLabel => 'فاعل الخير';

  @override
  String get reportCarpetQuantityLabel => 'كمية السجاد';

  @override
  String get reportInsulationQuantityLabel => 'كمية العازل';

  @override
  String get reportGlueQuantityLabel => 'كمية الغراء';

  @override
  String get reportEstimatedTotalLabel => 'إجمالي التقدير';

  @override
  String get reportMaterialTypeLabel => 'نوع المادة';

  @override
  String get reportUnitPriceLabel => 'سعر الوحدة';

  @override
  String get reportTotalLabel => 'الإجمالي';

  @override
  String get reportSupplierLabel => 'المورد';

  @override
  String get reportPurchaseDateLabel => 'تاريخ الشراء';

  @override
  String get reportPartyNameLabel => 'اسم الحساب';

  @override
  String get reportEntryKindLabel => 'نوع القيد';

  @override
  String get reportAllocatedAmountLabel => 'المبلغ المخصص';

  @override
  String get reportSourceLabel => 'المصدر';

  @override
  String get reportEffectLabel => 'الأثر';

  @override
  String get reportTaskStatusLabel => 'حالة الزيارة';

  @override
  String get reportStatusCountLabel => 'العدد';

  @override
  String get reportDeliveredCarpetLabel => 'السجاد المستلم';

  @override
  String get reportDeliveredInsulationLabel => 'العازل المستلم';

  @override
  String get reportDeliveredGlueLabel => 'الغراء المستلم';

  @override
  String get reportShareError => 'تعذرت مشاركة الملف.';

  @override
  String get reportSharePdf => 'إنشاء ومشاركة PDF';

  @override
  String get reportShareExcel => 'إنشاء ومشاركة Excel';

  @override
  String get mosqueDetailsSection => 'بيانات المسجد';

  @override
  String get mosquePersonnelSection => 'الأئمة والوكلاء';

  @override
  String get addImamAction => 'إضافة إمام';

  @override
  String get addAgentAction => 'إضافة وكيل';

  @override
  String get personRoleLabel => 'الصفة';

  @override
  String get imamRoleLabel => 'إمام';

  @override
  String get agentRoleLabel => 'وكيل';

  @override
  String get purchaseDetailsSection => 'تفاصيل المشتريات';

  @override
  String get purchaseSupplierSection => 'المورد والتاريخ';

  @override
  String get supplierNameOptionalLabel => 'اسم المورد (اختياري)';

  @override
  String get purchaseDateLabel => 'تاريخ الشراء';

  @override
  String get removeAssignmentLabel => 'إزالة التعيين';

  @override
  String removeAssignmentConfirmation(String worker) {
    return 'هل تريد إزالة $worker من هذه المهمة؟';
  }

  @override
  String editWorkerAssignmentTitle(String worker) {
    return 'تعديل تعيين $worker';
  }

  @override
  String allocateWorkerTitle(String worker) {
    return 'تعيين $worker';
  }

  @override
  String get workerAssignmentSection => 'تفاصيل التعيين';

  @override
  String get areaSquareMeterUnit => 'م²';

  @override
  String get expectedEarningsLabel => 'الأجر المتوقع (ريال يمني)';

  @override
  String get assignmentAreaInvalid => 'أدخل مساحة أكبر من صفر.';

  @override
  String get assignmentEarningsInvalid => 'أدخل أجراً صالحاً غير سالب.';

  @override
  String get resourcesTabLabel => 'الموارد';

  @override
  String get appLockTitle => 'قفل التطبيق';

  @override
  String get setAppPasswordTitle => 'إنشاء كلمة مرور التطبيق';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get unlockButton => 'فتح القفل';

  @override
  String get savePasswordButton => 'حفظ كلمة المرور';

  @override
  String get passwordsMustMatchError => 'يجب أن تتطابق كلمتا المرور.';

  @override
  String get appPasswordSaveError => 'تعذر حفظ كلمة مرور التطبيق.';

  @override
  String get incorrectPasswordError => 'كلمة المرور غير صحيحة.';

  @override
  String get appPasswordVerifyError => 'تعذر التحقق من كلمة مرور التطبيق.';

  @override
  String get passwordsDoNotMatchError => 'كلمتا المرور غير متطابقتين.';

  @override
  String get passwordChangedSuccessBody => 'تم تغيير كلمة المرور بنجاح.';

  @override
  String get profileAdminTitle => 'أحمد محمد (مدير العمليات)';

  @override
  String get deletePurchaseTitle => 'حذف عملية الشراء';

  @override
  String get deletePurchaseConfirmationBody =>
      'هل أنت متأكد من حذف عملية الشراء هذه؟';

  @override
  String get currentCampaignLabel => 'الحملة الحالية';

  @override
  String targetMosquesCountLabel(int count) {
    return 'المساجد المستهدفة: $count';
  }

  @override
  String completionProgressLabel(int completed, int total) {
    return 'نسبة الإنجاز: $completed/$total';
  }

  @override
  String get allTasksFilterLabel => 'الكل';

  @override
  String get pendingTasksFilterLabel => 'معلقة';

  @override
  String get inProgressTasksFilterLabel => 'قيد التنفيذ';

  @override
  String get completedTasksFilterLabel => 'مكتملة';

  @override
  String get noTasksForFilterBody => 'لا توجد مهام تطابق عامل التصفية المحدد.';

  @override
  String get fallbackMosqueNameLabel => 'مسجد غير معروف';

  @override
  String get fallbackMosqueDistrictLabel => 'حي غير معروف';

  @override
  String get fallbackMosqueCityLabel => 'مدينة غير معروفة';

  @override
  String get fallbackWorkerNameLabel => 'مفرش ميداني';

  @override
  String get noWorkersAssignedToTaskBody =>
      'لم يتم تعيين مفرشين لهذه المهمة بعد.';

  @override
  String get carpetProductDescription => 'سجاد بلجيكي عالي الجودة';

  @override
  String get insulationProductDescription => 'لباد وطني عازل (10 ملم)';

  @override
  String get glueProductDescription => 'صمغ تركي مخصص للمساجد';

  @override
  String deliveredAmountLabel(String amount, String unit) {
    return 'تم التسليم: $amount $unit';
  }

  @override
  String jumboGlueBoxesLabel(int count) {
    return '$count علب جامبو';
  }

  @override
  String glueBoxesLabel(int count) {
    return '$count علب';
  }

  @override
  String assignedAreaValueLabel(String area) {
    return '$area م²';
  }

  @override
  String workerCountValueLabel(int count) {
    return '$count مفرشين';
  }

  @override
  String get supplierLabel => 'المورد';

  @override
  String get missionAddedSuccessBody => 'تمت إضافة الحملة بنجاح.';

  @override
  String get missionUpdatedSuccessBody => 'تم تحديث الحملة بنجاح.';

  @override
  String get missionDeletedSuccessBody => 'تم حذف الحملة بنجاح.';

  @override
  String get donorAddedSuccessBody => 'تمت إضافة فاعل الخير بنجاح.';

  @override
  String get donorUpdatedSuccessBody => 'تم تحديث بيانات فاعل الخير بنجاح.';

  @override
  String get donorDeletedSuccessBody => 'تم حذف فاعل الخير بنجاح.';

  @override
  String get costEstimateAddedSuccessBody => 'تمت إضافة تقدير التكلفة بنجاح.';

  @override
  String get costEstimateUpdatedSuccessBody => 'تم تحديث تقدير التكلفة بنجاح.';

  @override
  String get missionDonorAddedSuccessBody => 'تمت إضافة المساهمة بنجاح.';

  @override
  String get missionDonorDeletedSuccessBody => 'تم حذف المساهمة بنجاح.';

  @override
  String get workerAssignedSuccessBody => 'تم تعيين المفرش بنجاح.';

  @override
  String get workerAssignmentUpdatedSuccessBody =>
      'تم تحديث تعيين المفرش بنجاح.';

  @override
  String get workerRemovedSuccessBody => 'تمت إزالة المفرش من المهمة.';

  @override
  String get missionTaskValuesInvalidError => 'بيانات مهمة المسجد غير صالحة.';

  @override
  String get missionTaskStatusInvalidError => 'حالة مهمة المسجد غير صالحة.';

  @override
  String get missionTaskStatusTransitionInvalidError =>
      'لا يمكن الانتقال إلى حالة المهمة المحددة.';

  @override
  String get deliveredQuantitiesNonNegativeError =>
      'يجب ألا تكون الكميات المستلمة سالبة.';

  @override
  String get deliveredQuantitiesExceedPlannedError =>
      'لا يمكن أن تتجاوز الكميات المستلمة الكميات المطلوبة.';

  @override
  String get arabicLanguageLabel => 'العربية';

  @override
  String get englishLanguageLabel => 'الإنجليزية';
}
