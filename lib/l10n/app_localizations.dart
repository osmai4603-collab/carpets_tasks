import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق إدارة سجاد المساجد'**
  String get appName;

  /// No description provided for @dashboardTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة التحكم'**
  String get dashboardTitle;

  /// No description provided for @missionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get missionsTitle;

  /// No description provided for @mosquesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المساجد'**
  String get mosquesTitle;

  /// No description provided for @donorsTitle.
  ///
  /// In ar, this message translates to:
  /// **'فاعلو الخير'**
  String get donorsTitle;

  /// No description provided for @donorManagementTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة فاعلي الخير'**
  String get donorManagementTitle;

  /// No description provided for @donorReviewTab.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الفروقات'**
  String get donorReviewTab;

  /// No description provided for @donorRecordsTab.
  ///
  /// In ar, this message translates to:
  /// **'فاعلو الخير'**
  String get donorRecordsTab;

  /// No description provided for @donorAddAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فاعل خير'**
  String get donorAddAction;

  /// No description provided for @donorEditAction.
  ///
  /// In ar, this message translates to:
  /// **'تعديل فاعل خير'**
  String get donorEditAction;

  /// No description provided for @donorDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف فاعل الخير؟ ستبقى مساهماته المسجلة في الحملات محفوظة.'**
  String get donorDeleteConfirm;

  /// No description provided for @donorRequiredField.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get donorRequiredField;

  /// No description provided for @donorContributionAction.
  ///
  /// In ar, this message translates to:
  /// **'مساهمات الحملات'**
  String get donorContributionAction;

  /// No description provided for @donorContributionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مساهمة في حملة'**
  String get donorContributionTitle;

  /// No description provided for @donorCampaignLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحملة'**
  String get donorCampaignLabel;

  /// No description provided for @donorContributionAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ المساهمة'**
  String get donorContributionAmountLabel;

  /// No description provided for @donorContributionInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغًا صالحًا غير سالب'**
  String get donorContributionInvalid;

  /// No description provided for @donorContributionSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ المساهمة'**
  String get donorContributionSaved;

  /// No description provided for @donorNoCampaigns.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حملة قبل تسجيل مساهمة.'**
  String get donorNoCampaigns;

  /// No description provided for @campaignsLoadingLabel.
  ///
  /// In ar, this message translates to:
  /// **'لا تزال الحملات قيد التحميل.'**
  String get campaignsLoadingLabel;

  /// No description provided for @donorNoRecords.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة فاعلي خير بعد.'**
  String get donorNoRecords;

  /// No description provided for @donorReconciliationLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل تقرير المطابقة...'**
  String get donorReconciliationLoading;

  /// No description provided for @donorReconciliationEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حملات لمراجعتها.'**
  String get donorReconciliationEmpty;

  /// No description provided for @donorReconciliationReferenceAmount.
  ///
  /// In ar, this message translates to:
  /// **'مجموع mission_donors'**
  String get donorReconciliationReferenceAmount;

  /// No description provided for @donorReconciliationComparedAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم في الحملة'**
  String get donorReconciliationComparedAmount;

  /// No description provided for @donorReconciliationSourceReference.
  ///
  /// In ar, this message translates to:
  /// **'المصدر المرجعي: مساهمات فاعلي الخير بالحملة'**
  String get donorReconciliationSourceReference;

  /// No description provided for @donorReconciliationSourceCompared.
  ///
  /// In ar, this message translates to:
  /// **'المقارنة مع: المبلغ المستلم في الحملة'**
  String get donorReconciliationSourceCompared;

  /// No description provided for @donorReconciliationPending.
  ///
  /// In ar, this message translates to:
  /// **'بحاجة إلى مراجعة'**
  String get donorReconciliationPending;

  /// No description provided for @donorReconciliationMatched.
  ///
  /// In ar, this message translates to:
  /// **'متطابق'**
  String get donorReconciliationMatched;

  /// No description provided for @donorReconciliationReviewed.
  ///
  /// In ar, this message translates to:
  /// **'تمت المراجعة'**
  String get donorReconciliationReviewed;

  /// No description provided for @donorReconciliationMarkReviewed.
  ///
  /// In ar, this message translates to:
  /// **'تحديد كمُراجع'**
  String get donorReconciliationMarkReviewed;

  /// No description provided for @donorReconciliationNoteTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة المراجعة'**
  String get donorReconciliationNoteTitle;

  /// No description provided for @donorReconciliationNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'اشرح القرار اليدوي. لن تُعدّل قيم المصادر.'**
  String get donorReconciliationNoteHint;

  /// No description provided for @donorReconciliationNoteRequired.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة المراجعة مطلوبة'**
  String get donorReconciliationNoteRequired;

  /// No description provided for @donorReconciliationReviewSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ المراجعة'**
  String get donorReconciliationReviewSaved;

  /// No description provided for @donorReconciliationMissingAmount.
  ///
  /// In ar, this message translates to:
  /// **'غير مسجل'**
  String get donorReconciliationMissingAmount;

  /// No description provided for @donorOpenManagementTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إدارة فاعلي الخير والمساهمات'**
  String get donorOpenManagementTooltip;

  /// No description provided for @workersTitle.
  ///
  /// In ar, this message translates to:
  /// **'المفرشون'**
  String get workersTitle;

  /// No description provided for @transportersTitle.
  ///
  /// In ar, this message translates to:
  /// **'الناقلون'**
  String get transportersTitle;

  /// No description provided for @reportsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقارير'**
  String get reportsTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTitle;

  /// No description provided for @lockScreenTitle.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get lockScreenTitle;

  /// No description provided for @enterPasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور'**
  String get enterPasswordHint;

  /// No description provided for @incorrectPasswordBody.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور غير صحيحة، يرجى المحاولة مرة أخرى'**
  String get incorrectPasswordBody;

  /// No description provided for @saveButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get saveButton;

  /// No description provided for @cancelButton.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancelButton;

  /// No description provided for @deleteButton.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get deleteButton;

  /// No description provided for @editButton.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get editButton;

  /// No description provided for @addButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get addButton;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'بحث...'**
  String get searchHint;

  /// No description provided for @noDataBody.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات لعرضها حالياً'**
  String get noDataBody;

  /// No description provided for @nameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get nameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phoneLabel;

  /// No description provided for @notesLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات العمل'**
  String get notesLabel;

  /// No description provided for @addressLabel.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get addressLabel;

  /// No description provided for @cityLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get cityLabel;

  /// No description provided for @districtLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحي'**
  String get districtLabel;

  /// No description provided for @villageLabel.
  ///
  /// In ar, this message translates to:
  /// **'القرية'**
  String get villageLabel;

  /// No description provided for @priorityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية'**
  String get priorityLabel;

  /// No description provided for @statusLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get statusLabel;

  /// No description provided for @transactionAdvance.
  ///
  /// In ar, this message translates to:
  /// **'سلفة'**
  String get transactionAdvance;

  /// No description provided for @transactionEarning.
  ///
  /// In ar, this message translates to:
  /// **'استحقاق'**
  String get transactionEarning;

  /// No description provided for @donorListTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة فاعلي الخير'**
  String get donorListTitle;

  /// No description provided for @addDonorTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فاعل خير'**
  String get addDonorTitle;

  /// No description provided for @editDonorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل فاعل خير'**
  String get editDonorTitle;

  /// No description provided for @donorDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل فاعل خير'**
  String get donorDetailsTitle;

  /// No description provided for @searchDonorHint.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن متبرع...'**
  String get searchDonorHint;

  /// No description provided for @donorMissionsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مهمة'**
  String donorMissionsCount(Object count);

  /// No description provided for @addedDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإضافة'**
  String get addedDateLabel;

  /// No description provided for @workersListTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة المفرشين'**
  String get workersListTitle;

  /// No description provided for @addWorkerTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مفرش'**
  String get addWorkerTitle;

  /// No description provided for @editWorkerTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل مفرش'**
  String get editWorkerTitle;

  /// No description provided for @workerDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المفرش'**
  String get workerDetailsTitle;

  /// No description provided for @searchWorkerHint.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن مفرش...'**
  String get searchWorkerHint;

  /// No description provided for @totalWorkers.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المفرشين'**
  String get totalWorkers;

  /// No description provided for @activeTeams.
  ///
  /// In ar, this message translates to:
  /// **'فرق نشطة'**
  String get activeTeams;

  /// No description provided for @availableLabel.
  ///
  /// In ar, this message translates to:
  /// **'متوفر'**
  String get availableLabel;

  /// No description provided for @unavailableLabel.
  ///
  /// In ar, this message translates to:
  /// **'غير متوفر'**
  String get unavailableLabel;

  /// No description provided for @roleLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدور/المهنة'**
  String get roleLabel;

  /// No description provided for @ratingLabel.
  ///
  /// In ar, this message translates to:
  /// **'التقييم'**
  String get ratingLabel;

  /// No description provided for @missionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get missionsLabel;

  /// No description provided for @workerAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف حساب المفرش'**
  String get workerAccountTitle;

  /// No description provided for @accountBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الحالي'**
  String get accountBalance;

  /// No description provided for @totalEarningsLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الاستحقاقات'**
  String get totalEarningsLabel;

  /// No description provided for @totalAdvancesLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي السلف'**
  String get totalAdvancesLabel;

  /// No description provided for @addTransactionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حركة مالية'**
  String get addTransactionTitle;

  /// No description provided for @amountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get amountLabel;

  /// No description provided for @transactionTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحركة'**
  String get transactionTypeLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get descriptionLabel;

  /// No description provided for @deleteWorkerTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف المفرش'**
  String get deleteWorkerTitle;

  /// No description provided for @deleteWorkerConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف المفرش'**
  String get deleteWorkerConfirm;

  /// No description provided for @transactionHistoryLabel.
  ///
  /// In ar, this message translates to:
  /// **'سجل المعاملات'**
  String get transactionHistoryLabel;

  /// No description provided for @financialSummaryLabel.
  ///
  /// In ar, this message translates to:
  /// **'الملخص المالي'**
  String get financialSummaryLabel;

  /// No description provided for @exportPdfButton.
  ///
  /// In ar, this message translates to:
  /// **'تصدير PDF'**
  String get exportPdfButton;

  /// No description provided for @idNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهوية'**
  String get idNumberLabel;

  /// No description provided for @transportersListTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الناقلين'**
  String get transportersListTitle;

  /// No description provided for @addTransporterTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ناقل'**
  String get addTransporterTitle;

  /// No description provided for @editTransporterTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل ناقل'**
  String get editTransporterTitle;

  /// No description provided for @transporterDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الناقل'**
  String get transporterDetailsTitle;

  /// No description provided for @searchTransporterHint.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن ناقل...'**
  String get searchTransporterHint;

  /// No description provided for @totalTransporters.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الناقلين'**
  String get totalTransporters;

  /// No description provided for @transporterAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف حساب الناقل'**
  String get transporterAccountTitle;

  /// No description provided for @deleteTransporterTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الناقل'**
  String get deleteTransporterTitle;

  /// No description provided for @deleteTransporterConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف الناقل'**
  String get deleteTransporterConfirm;

  /// No description provided for @transporterTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع الوسيلة/الناقل'**
  String get transporterTypeLabel;

  /// No description provided for @transporterTypePickup.
  ///
  /// In ar, this message translates to:
  /// **'ونيت (شاحنة صغيرة)'**
  String get transporterTypePickup;

  /// No description provided for @transporterTypeDina.
  ///
  /// In ar, this message translates to:
  /// **'دينا (شاحنة متوسطة)'**
  String get transporterTypeDina;

  /// No description provided for @transporterTypeTrailer.
  ///
  /// In ar, this message translates to:
  /// **'تريلا (شاحنة ثقيلة)'**
  String get transporterTypeTrailer;

  /// No description provided for @statusSurveying.
  ///
  /// In ar, this message translates to:
  /// **'معاينة'**
  String get statusSurveying;

  /// No description provided for @statusEstimating.
  ///
  /// In ar, this message translates to:
  /// **'تقدير تكلفة'**
  String get statusEstimating;

  /// No description provided for @statusPendingApproval.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الموافقة'**
  String get statusPendingApproval;

  /// No description provided for @statusApproved.
  ///
  /// In ar, this message translates to:
  /// **'معتمدة'**
  String get statusApproved;

  /// No description provided for @statusPurchasing.
  ///
  /// In ar, this message translates to:
  /// **'تأمين مواد'**
  String get statusPurchasing;

  /// No description provided for @statusExecuting.
  ///
  /// In ar, this message translates to:
  /// **'قيد التنفيذ'**
  String get statusExecuting;

  /// No description provided for @statusSettling.
  ///
  /// In ar, this message translates to:
  /// **'قيد التصفية'**
  String get statusSettling;

  /// No description provided for @statusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get statusCompleted;

  /// No description provided for @statusCanceled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get statusCanceled;

  /// No description provided for @missionListTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة المهام'**
  String get missionListTitle;

  /// No description provided for @addMissionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مهمة جديدة'**
  String get addMissionTitle;

  /// No description provided for @editMissionTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المهمة'**
  String get editMissionTitle;

  /// No description provided for @missionDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المهمة'**
  String get missionDetailsTitle;

  /// No description provided for @searchMissionHint.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن مهمة أو مسجد...'**
  String get searchMissionHint;

  /// No description provided for @totalMissionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المهام'**
  String get totalMissionsLabel;

  /// No description provided for @pendingMissionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'مهام معلقة'**
  String get pendingMissionsLabel;

  /// No description provided for @completedMissionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'مهام مكتملة'**
  String get completedMissionsLabel;

  /// No description provided for @canceledMissionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'مهام ملغاة'**
  String get canceledMissionsLabel;

  /// No description provided for @completionRateLabel.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الإنجاز'**
  String get completionRateLabel;

  /// No description provided for @mosqueNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المسجد'**
  String get mosqueNameLabel;

  /// No description provided for @missionDashboardTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة تحكم المهام'**
  String get missionDashboardTitle;

  /// No description provided for @addMosqueTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مسجد للمهمة'**
  String get addMosqueTitle;

  /// No description provided for @editMosqueTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بيانات المسجد'**
  String get editMosqueTitle;

  /// No description provided for @mosqueDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المسجد'**
  String get mosqueDetailsTitle;

  /// No description provided for @imamNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الإمام'**
  String get imamNameLabel;

  /// No description provided for @imamPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم هاتف الإمام'**
  String get imamPhoneLabel;

  /// No description provided for @carpetAreaLabel.
  ///
  /// In ar, this message translates to:
  /// **'مساحة السجاد (م٢)'**
  String get carpetAreaLabel;

  /// No description provided for @insulationAreaLabel.
  ///
  /// In ar, this message translates to:
  /// **'مساحة العازل (م٢)'**
  String get insulationAreaLabel;

  /// No description provided for @glueCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'كمية الغراء (علبة)'**
  String get glueCountLabel;

  /// No description provided for @priorityImportant.
  ///
  /// In ar, this message translates to:
  /// **'أولوية قصوى'**
  String get priorityImportant;

  /// No description provided for @priorityNormal.
  ///
  /// In ar, this message translates to:
  /// **'عادي'**
  String get priorityNormal;

  /// No description provided for @statusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get statusPending;

  /// No description provided for @statusInProgress.
  ///
  /// In ar, this message translates to:
  /// **'قيد التنفيذ'**
  String get statusInProgress;

  /// No description provided for @statusCompletedStatus.
  ///
  /// In ar, this message translates to:
  /// **'تم الإنجاز'**
  String get statusCompletedStatus;

  /// No description provided for @taskNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم المهمة المتسلسل'**
  String get taskNumberLabel;

  /// No description provided for @addMissionTaskTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة زيارة مسجد'**
  String get addMissionTaskTitle;

  /// No description provided for @editMissionTaskTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل زيارة المسجد'**
  String get editMissionTaskTitle;

  /// No description provided for @updateDeliveredQuantitiesTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الكميات المستلمة'**
  String get updateDeliveredQuantitiesTitle;

  /// No description provided for @invalidNonNegativeNumber.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا أكبر من أو يساوي صفرًا'**
  String get invalidNonNegativeNumber;

  /// No description provided for @invalidNonNegativeInteger.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عددًا صحيحًا أكبر من أو يساوي صفرًا'**
  String get invalidNonNegativeInteger;

  /// No description provided for @noMosquesForMissionMessage.
  ///
  /// In ar, this message translates to:
  /// **'أضف مسجدًا قبل إنشاء زيارة'**
  String get noMosquesForMissionMessage;

  /// No description provided for @assignedWorkersLabel.
  ///
  /// In ar, this message translates to:
  /// **'المفرشون المعينون'**
  String get assignedWorkersLabel;

  /// No description provided for @deliveryDetailsLabel.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الاستلام'**
  String get deliveryDetailsLabel;

  /// No description provided for @deliveredCarpetLabel.
  ///
  /// In ar, this message translates to:
  /// **'سجاد مستلم'**
  String get deliveredCarpetLabel;

  /// No description provided for @deliveredInsulationLabel.
  ///
  /// In ar, this message translates to:
  /// **'عازل مستلم'**
  String get deliveredInsulationLabel;

  /// No description provided for @deliveredGlueLabel.
  ///
  /// In ar, this message translates to:
  /// **'غراء مستلم'**
  String get deliveredGlueLabel;

  /// No description provided for @locationCoordinatesLabel.
  ///
  /// In ar, this message translates to:
  /// **'إحداثيات الموقع (GPS)'**
  String get locationCoordinatesLabel;

  /// No description provided for @latitudeLabel.
  ///
  /// In ar, this message translates to:
  /// **'خط العرض'**
  String get latitudeLabel;

  /// No description provided for @longitudeLabel.
  ///
  /// In ar, this message translates to:
  /// **'خط الطول'**
  String get longitudeLabel;

  /// No description provided for @addWorkerToMosque.
  ///
  /// In ar, this message translates to:
  /// **'تعيين مفرش للمسجد'**
  String get addWorkerToMosque;

  /// No description provided for @mosquesEmptyList.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم إضافة مساجد لهذه المهمة بعد'**
  String get mosquesEmptyList;

  /// No description provided for @costEstimationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقدير التكاليف'**
  String get costEstimationTitle;

  /// No description provided for @costEstimateFormTitle.
  ///
  /// In ar, this message translates to:
  /// **'نموذج تقدير التكاليف'**
  String get costEstimateFormTitle;

  /// No description provided for @materialCostsSection.
  ///
  /// In ar, this message translates to:
  /// **'تكاليف المواد'**
  String get materialCostsSection;

  /// No description provided for @laborAndTransportSection.
  ///
  /// In ar, this message translates to:
  /// **'تكاليف العمالة والنقل'**
  String get laborAndTransportSection;

  /// No description provided for @carpetPricePerMeter.
  ///
  /// In ar, this message translates to:
  /// **'سعر متر السجاد'**
  String get carpetPricePerMeter;

  /// No description provided for @insulationPricePerMeter.
  ///
  /// In ar, this message translates to:
  /// **'سعر متر العازل'**
  String get insulationPricePerMeter;

  /// No description provided for @gluePricePerUnit.
  ///
  /// In ar, this message translates to:
  /// **'سعر علبة الغراء'**
  String get gluePricePerUnit;

  /// No description provided for @installationPricePerMeter.
  ///
  /// In ar, this message translates to:
  /// **'سعر تركيب المتر'**
  String get installationPricePerMeter;

  /// No description provided for @transportCost.
  ///
  /// In ar, this message translates to:
  /// **'تكاليف النقل (مواد)'**
  String get transportCost;

  /// No description provided for @workerTransportCost.
  ///
  /// In ar, this message translates to:
  /// **'نقل العمال'**
  String get workerTransportCost;

  /// No description provided for @estimatedTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي التقديري'**
  String get estimatedTotal;

  /// No description provided for @saveDraft.
  ///
  /// In ar, this message translates to:
  /// **'حفظ كمسودة'**
  String get saveDraft;

  /// No description provided for @approveEstimate.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد التقدير'**
  String get approveEstimate;

  /// No description provided for @currencyRial.
  ///
  /// In ar, this message translates to:
  /// **'ريال يمني'**
  String get currencyRial;

  /// No description provided for @costSummaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص التكاليف'**
  String get costSummaryTitle;

  /// No description provided for @costEstimateQuantitySource.
  ///
  /// In ar, this message translates to:
  /// **'الكميات مأخوذة من مجموع الكميات المخططة في مهام الحملة غير المحذوفة.'**
  String get costEstimateQuantitySource;

  /// No description provided for @costEstimateSquareMeterUnit.
  ///
  /// In ar, this message translates to:
  /// **'م²'**
  String get costEstimateSquareMeterUnit;

  /// No description provided for @costEstimateGlueUnit.
  ///
  /// In ar, this message translates to:
  /// **'علبة'**
  String get costEstimateGlueUnit;

  /// No description provided for @costEstimateFixedUnit.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ ثابت'**
  String get costEstimateFixedUnit;

  /// No description provided for @costEstimateSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ تقدير التكلفة.'**
  String get costEstimateSaved;

  /// No description provided for @shareReport.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة التقرير'**
  String get shareReport;

  /// No description provided for @exportPdf.
  ///
  /// In ar, this message translates to:
  /// **'تصدير PDF'**
  String get exportPdf;

  /// No description provided for @whatsappShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة واتساب'**
  String get whatsappShare;

  /// No description provided for @itemLabel.
  ///
  /// In ar, this message translates to:
  /// **'البند'**
  String get itemLabel;

  /// No description provided for @quantityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get quantityLabel;

  /// No description provided for @priceLabel.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get priceLabel;

  /// No description provided for @totalLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get totalLabel;

  /// No description provided for @carpetItem.
  ///
  /// In ar, this message translates to:
  /// **'سجاد'**
  String get carpetItem;

  /// No description provided for @insulationItem.
  ///
  /// In ar, this message translates to:
  /// **'عازل'**
  String get insulationItem;

  /// No description provided for @glueItem.
  ///
  /// In ar, this message translates to:
  /// **'غراء'**
  String get glueItem;

  /// No description provided for @laborItem.
  ///
  /// In ar, this message translates to:
  /// **'أجور عمال (فرش)'**
  String get laborItem;

  /// No description provided for @transportItem.
  ///
  /// In ar, this message translates to:
  /// **'نقل لوجستي'**
  String get transportItem;

  /// No description provided for @workerTransportItem.
  ///
  /// In ar, this message translates to:
  /// **'مواصلات عمال'**
  String get workerTransportItem;

  /// No description provided for @purchasesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المشتريات'**
  String get purchasesTitle;

  /// No description provided for @addPurchase.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عملية شراء'**
  String get addPurchase;

  /// No description provided for @purchaseSummaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص المشتريات'**
  String get purchaseSummaryTitle;

  /// No description provided for @materialCarpet.
  ///
  /// In ar, this message translates to:
  /// **'سجاد'**
  String get materialCarpet;

  /// No description provided for @materialInsulation.
  ///
  /// In ar, this message translates to:
  /// **'عازل'**
  String get materialInsulation;

  /// No description provided for @materialGlue.
  ///
  /// In ar, this message translates to:
  /// **'غراء'**
  String get materialGlue;

  /// No description provided for @routePlanningTitle.
  ///
  /// In ar, this message translates to:
  /// **'خارطة الطريق'**
  String get routePlanningTitle;

  /// No description provided for @saveOrder.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الترتيب'**
  String get saveOrder;

  /// No description provided for @dragToReorder.
  ///
  /// In ar, this message translates to:
  /// **'اسحب لإعادة الترتيب'**
  String get dragToReorder;

  /// No description provided for @savedSuccessfully.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ بنجاح'**
  String get savedSuccessfully;

  /// No description provided for @noDataFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اي بيانات'**
  String get noDataFound;

  /// No description provided for @taskExecutionTitle.
  ///
  /// In ar, this message translates to:
  /// **'تنفيذ المهام'**
  String get taskExecutionTitle;

  /// No description provided for @executionDashboardTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة التنفيذ'**
  String get executionDashboardTitle;

  /// No description provided for @mosqueTaskTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهمة المسجد'**
  String get mosqueTaskTitle;

  /// No description provided for @deliverMaterialsButton.
  ///
  /// In ar, this message translates to:
  /// **'استلام المواد'**
  String get deliverMaterialsButton;

  /// No description provided for @assignWorkersButton.
  ///
  /// In ar, this message translates to:
  /// **'تعيين المفرشين'**
  String get assignWorkersButton;

  /// No description provided for @payAdvanceButton.
  ///
  /// In ar, this message translates to:
  /// **'صرف سلفة'**
  String get payAdvanceButton;

  /// No description provided for @completeTaskButton.
  ///
  /// In ar, this message translates to:
  /// **'إكمال المهمة'**
  String get completeTaskButton;

  /// No description provided for @executionSummaryLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملخص التنفيذ'**
  String get executionSummaryLabel;

  /// No description provided for @earnedAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستحق'**
  String get earnedAmountLabel;

  /// No description provided for @advanceAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ السلفة'**
  String get advanceAmountLabel;

  /// No description provided for @availableWorkersLabel.
  ///
  /// In ar, this message translates to:
  /// **'المفرشون المتاحون'**
  String get availableWorkersLabel;

  /// No description provided for @noWorkersAssignedBody.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تعيين مفرشين لهذا المسجد.'**
  String get noWorkersAssignedBody;

  /// No description provided for @materialsDeliveredBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تسليم المواد للمسجد بنجاح.'**
  String get materialsDeliveredBody;

  /// No description provided for @advancePaidBody.
  ///
  /// In ar, this message translates to:
  /// **'تم صرف السلفة بنجاح.'**
  String get advancePaidBody;

  /// No description provided for @taskCompletedBody.
  ///
  /// In ar, this message translates to:
  /// **'تم إكمال مهمة المسجد وتوزيع الأجور.'**
  String get taskCompletedBody;

  /// No description provided for @totalEarningsCalculatedBody.
  ///
  /// In ar, this message translates to:
  /// **'تم حساب وتوزيع الأجور على المفرشين المعينين بالتساوي.'**
  String get totalEarningsCalculatedBody;

  /// No description provided for @mediaTypeImage.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get mediaTypeImage;

  /// No description provided for @mediaTypeVideo.
  ///
  /// In ar, this message translates to:
  /// **'فيديو'**
  String get mediaTypeVideo;

  /// No description provided for @mediaGalleryAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get mediaGalleryAll;

  /// No description provided for @mediaGalleryImages.
  ///
  /// In ar, this message translates to:
  /// **'الصور'**
  String get mediaGalleryImages;

  /// No description provided for @mediaGalleryVideos.
  ///
  /// In ar, this message translates to:
  /// **'الفيديو'**
  String get mediaGalleryVideos;

  /// No description provided for @mediaEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وسائط بعد.'**
  String get mediaEmptyTitle;

  /// No description provided for @mediaEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف صورة أو فيديو لتوثيق العمل الميداني.'**
  String get mediaEmptyBody;

  /// No description provided for @addFieldMediaTitle.
  ///
  /// In ar, this message translates to:
  /// **'توثيق عمل جديد'**
  String get addFieldMediaTitle;

  /// No description provided for @mediaCaptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة / وصف التوثيق'**
  String get mediaCaptionLabel;

  /// No description provided for @mediaCaptionHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب وصفًا مختصرًا'**
  String get mediaCaptionHint;

  /// No description provided for @takePhoto.
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة'**
  String get takePhoto;

  /// No description provided for @recordVideo.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل فيديو'**
  String get recordVideo;

  /// No description provided for @chooseFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من المعرض'**
  String get chooseFromGallery;

  /// No description provided for @deleteMediaTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الوسيط'**
  String get deleteMediaTitle;

  /// No description provided for @deleteMediaConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف الأصل والنسخة ذات العلامة المائية من الجهاز. هل تريد المتابعة؟'**
  String get deleteMediaConfirmation;

  /// No description provided for @mediaInsufficientStorage.
  ///
  /// In ar, this message translates to:
  /// **'المساحة المتاحة غير كافية لحفظ هذا الوسيط. أفرغ مساحة ثم حاول مجددًا.'**
  String get mediaInsufficientStorage;

  /// No description provided for @mediaSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ الوسيط. تحقق من المساحة وحاول مجددًا.'**
  String get mediaSaveFailed;

  /// No description provided for @mediaDeleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال حذف الوسيط؛ قد يبقى ملف داخلي غير معروض.'**
  String get mediaDeleteFailed;

  /// No description provided for @mediaPickerFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح الكاميرا أو معرض الوسائط.'**
  String get mediaPickerFailed;

  /// No description provided for @mediaUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الملف غير متاح أو تعذر فتحه.'**
  String get mediaUnavailable;

  /// No description provided for @mediaAddedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الوسيط بنجاح'**
  String get mediaAddedSuccess;

  /// No description provided for @mediaDeletedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الوسيط بنجاح'**
  String get mediaDeletedSuccess;

  /// No description provided for @documentationTitle.
  ///
  /// In ar, this message translates to:
  /// **'التوثيق المرئي'**
  String get documentationTitle;

  /// No description provided for @addPhoto.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صورة'**
  String get addPhoto;

  /// No description provided for @addVideo.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فيديو'**
  String get addVideo;

  /// No description provided for @watermarkFormat.
  ///
  /// In ar, this message translates to:
  /// **'{mosqueName} - {date} - رقم المهمة {taskNumber}'**
  String watermarkFormat(Object date, Object mosqueName, Object taskNumber);

  /// No description provided for @comprehensiveMissionReport.
  ///
  /// In ar, this message translates to:
  /// **'تقرير المهمة الشامل'**
  String get comprehensiveMissionReport;

  /// No description provided for @comprehensiveMissionReportDesc.
  ///
  /// In ar, this message translates to:
  /// **'نظرة بانورامية على كافة مراحل العمل، من القياس حتى التسليم النهائي، متضمناً صور الموقع والجدول الزمني.'**
  String get comprehensiveMissionReportDesc;

  /// No description provided for @detailedCostReport.
  ///
  /// In ar, this message translates to:
  /// **'تقرير التكاليف المفصل'**
  String get detailedCostReport;

  /// No description provided for @detailedCostReportDesc.
  ///
  /// In ar, this message translates to:
  /// **'تحليل مالي دقيق للمشتريات، المواد، والعمالة مع رصد الانحرافات عن الميزانية.'**
  String get detailedCostReportDesc;

  /// No description provided for @workerStatements.
  ///
  /// In ar, this message translates to:
  /// **'كشف حساب المفرشين'**
  String get workerStatements;

  /// No description provided for @workerStatementsDesc.
  ///
  /// In ar, this message translates to:
  /// **'متابعة مستحقات العمال والمهام المنجزة ميدانياً لكل فريق.'**
  String get workerStatementsDesc;

  /// No description provided for @transporterStatements.
  ///
  /// In ar, this message translates to:
  /// **'كشف حساب الناقلين'**
  String get transporterStatements;

  /// No description provided for @transporterStatementsDesc.
  ///
  /// In ar, this message translates to:
  /// **'سجل الرحلات اللوجستية وتكاليف النقل بين المخازن والمساجد.'**
  String get transporterStatementsDesc;

  /// No description provided for @mosqueStatusReport.
  ///
  /// In ar, this message translates to:
  /// **'تقرير حالة المساجد'**
  String get mosqueStatusReport;

  /// No description provided for @mosqueStatusReportDesc.
  ///
  /// In ar, this message translates to:
  /// **'تتبع حالة الفرش الحالية، احتياجات الصيانة، والمساجد التي تتطلب تجديداً عاجلاً.'**
  String get mosqueStatusReportDesc;

  /// No description provided for @viewReport.
  ///
  /// In ar, this message translates to:
  /// **'عرض التقرير'**
  String get viewReport;

  /// No description provided for @openFinancialRecords.
  ///
  /// In ar, this message translates to:
  /// **'فتح السجلات المالية'**
  String get openFinancialRecords;

  /// No description provided for @downloadLocationList.
  ///
  /// In ar, this message translates to:
  /// **'تحميل قائمة المواقع'**
  String get downloadLocationList;

  /// No description provided for @smartAnalytics.
  ///
  /// In ar, this message translates to:
  /// **'تحليلات ذكية'**
  String get smartAnalytics;

  /// No description provided for @smartAnalyticsDesc.
  ///
  /// In ar, this message translates to:
  /// **'احصل على تنبؤات لاحتياجات الصيانة والميزانية القادمة'**
  String get smartAnalyticsDesc;

  /// No description provided for @openDashboard.
  ///
  /// In ar, this message translates to:
  /// **'فتح لوحة التحكم'**
  String get openDashboard;

  /// No description provided for @selectMission.
  ///
  /// In ar, this message translates to:
  /// **'اختر المهمة'**
  String get selectMission;

  /// No description provided for @reportViewer.
  ///
  /// In ar, this message translates to:
  /// **'عارض التقارير'**
  String get reportViewer;

  /// No description provided for @securitySection.
  ///
  /// In ar, this message translates to:
  /// **'الحماية والأمان'**
  String get securitySection;

  /// No description provided for @appearanceSection.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get appearanceSection;

  /// No description provided for @backupSection.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي'**
  String get backupSection;

  /// No description provided for @aboutSection.
  ///
  /// In ar, this message translates to:
  /// **'حول التطبيق'**
  String get aboutSection;

  /// No description provided for @changePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get changePassword;

  /// No description provided for @oldPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور القديمة'**
  String get oldPassword;

  /// No description provided for @newPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get confirmPassword;

  /// No description provided for @autoLock.
  ///
  /// In ar, this message translates to:
  /// **'القفل التلقائي'**
  String get autoLock;

  /// No description provided for @autoLock1Min.
  ///
  /// In ar, this message translates to:
  /// **'بعد دقيقة واحدة'**
  String get autoLock1Min;

  /// No description provided for @autoLock5Min.
  ///
  /// In ar, this message translates to:
  /// **'بعد 5 دقائق'**
  String get autoLock5Min;

  /// No description provided for @autoLock15Min.
  ///
  /// In ar, this message translates to:
  /// **'بعد 15 دقيقة'**
  String get autoLock15Min;

  /// No description provided for @autoLockNever.
  ///
  /// In ar, this message translates to:
  /// **'أبداً'**
  String get autoLockNever;

  /// No description provided for @themeModeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeModeDark;

  /// No description provided for @themeModeSystem.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي (حسب النظام)'**
  String get themeModeSystem;

  /// No description provided for @defaultCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة الافتراضية'**
  String get defaultCurrency;

  /// No description provided for @exportDatabase.
  ///
  /// In ar, this message translates to:
  /// **'نسخ احتياطي لقاعدة البيانات'**
  String get exportDatabase;

  /// No description provided for @importDatabase.
  ///
  /// In ar, this message translates to:
  /// **'استعادة قاعدة البيانات'**
  String get importDatabase;

  /// No description provided for @backupSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء النسخة الاحتياطية بنجاح'**
  String get backupSuccess;

  /// No description provided for @backupPasswordDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'حماية النسخة الاحتياطية'**
  String get backupPasswordDialogTitle;

  /// No description provided for @backupPasswordDialogMessage.
  ///
  /// In ar, this message translates to:
  /// **'اختر كلمة مرور من 12 حرفاً على الأقل. ستحتاج إليها عند استعادة هذه النسخة.'**
  String get backupPasswordDialogMessage;

  /// No description provided for @backupPasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'كلمة مرور النسخة الاحتياطية'**
  String get backupPasswordHint;

  /// No description provided for @backupPasswordLengthError.
  ///
  /// In ar, this message translates to:
  /// **'استخدم 12 حرفاً على الأقل لكلمة مرور النسخة الاحتياطية'**
  String get backupPasswordLengthError;

  /// No description provided for @backupButtonLabel.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء النسخة الاحتياطية'**
  String get backupButtonLabel;

  /// No description provided for @restorePasswordDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'فتح النسخة الاحتياطية'**
  String get restorePasswordDialogTitle;

  /// No description provided for @restorePasswordDialogMessage.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور التي استُخدمت عند إنشاء هذه النسخة.'**
  String get restorePasswordDialogMessage;

  /// No description provided for @restoreLegacyWarning.
  ///
  /// In ar, this message translates to:
  /// **'ملف قاعدة البيانات القديم هذا لا يحتوي على الوسائط. ستبقى الوسائط الموجودة على هذا الجهاز كما هي.'**
  String get restoreLegacyWarning;

  /// No description provided for @backupError.
  ///
  /// In ar, this message translates to:
  /// **'فشل إنشاء النسخة الاحتياطية'**
  String get backupError;

  /// No description provided for @restoreSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم استعادة البيانات بنجاح، سيتم إعادة تشغيل التطبيق'**
  String get restoreSuccess;

  /// No description provided for @restoreError.
  ///
  /// In ar, this message translates to:
  /// **'فشل استعادة البيانات، تأكد من صحة الملف'**
  String get restoreError;

  /// No description provided for @restoreWarning.
  ///
  /// In ar, this message translates to:
  /// **'تحذير: استعادة البيانات ستؤدي لاستبدال البيانات الحالية بالكامل. هل تريد الاستمرار؟'**
  String get restoreWarning;

  /// No description provided for @appVersion.
  ///
  /// In ar, this message translates to:
  /// **'إصدار التطبيق'**
  String get appVersion;

  /// No description provided for @developerInfo.
  ///
  /// In ar, this message translates to:
  /// **'معلومات المطور'**
  String get developerInfo;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور بنجاح'**
  String get passwordChangedSuccess;

  /// No description provided for @passwordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور غير متطابقة'**
  String get passwordMismatch;

  /// No description provided for @invalidOldPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور القديمة غير صحيحة'**
  String get invalidOldPassword;

  /// No description provided for @notificationTypeOverdueTask.
  ///
  /// In ar, this message translates to:
  /// **'مهمة متأخرة'**
  String get notificationTypeOverdueTask;

  /// No description provided for @notificationTypeOverdueCampaign.
  ///
  /// In ar, this message translates to:
  /// **'حملة متأخرة'**
  String get notificationTypeOverdueCampaign;

  /// No description provided for @notificationTypeUnpaidWorker.
  ///
  /// In ar, this message translates to:
  /// **'مستحقات عامل'**
  String get notificationTypeUnpaidWorker;

  /// No description provided for @notificationTypeUnpaidTransporter.
  ///
  /// In ar, this message translates to:
  /// **'مستحقات ناقل'**
  String get notificationTypeUnpaidTransporter;

  /// No description provided for @notificationTypeStalledMission.
  ///
  /// In ar, this message translates to:
  /// **'مهمة متعثرة'**
  String get notificationTypeStalledMission;

  /// No description provided for @overdueCampaignNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'انتهى موعد حملة «{campaignName}».'**
  String overdueCampaignNotificationBody(Object campaignName);

  /// No description provided for @stalledCampaignNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحدّث حملة «{campaignName}» منذ {days} أيام.'**
  String stalledCampaignNotificationBody(Object campaignName, int days);

  /// No description provided for @overdueTaskNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'المهمة {taskNumber} في مسجد «{mosqueName}» ضمن حملة «{campaignName}» متأخرة.'**
  String overdueTaskNotificationBody(
    int taskNumber,
    Object mosqueName,
    Object campaignName,
  );

  /// No description provided for @overdueWorkerSettlementNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'للعامل «{partyName}» مستحق متبقٍ قدره {amount} في حملة «{campaignName}».'**
  String overdueWorkerSettlementNotificationBody(
    Object partyName,
    Object campaignName,
    Object amount,
  );

  /// No description provided for @overdueTransporterSettlementNotificationBody.
  ///
  /// In ar, this message translates to:
  /// **'للناقل «{partyName}» مستحق متبقٍ قدره {amount} في حملة «{campaignName}».'**
  String overdueTransporterSettlementNotificationBody(
    Object partyName,
    Object campaignName,
    Object amount,
  );

  /// No description provided for @taskDueDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الاستحقاق'**
  String get taskDueDateLabel;

  /// No description provided for @noTaskDueDate.
  ///
  /// In ar, this message translates to:
  /// **'دون موعد'**
  String get noTaskDueDate;

  /// No description provided for @selectDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'اختيار تاريخ'**
  String get selectDateLabel;

  /// No description provided for @clearDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'مسح التاريخ'**
  String get clearDateLabel;

  /// No description provided for @localNotificationsEnabledTitle.
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات المحلية'**
  String get localNotificationsEnabledTitle;

  /// No description provided for @localNotificationsEnabledDescription.
  ///
  /// In ar, this message translates to:
  /// **'جدولة تذكير يومي للمواعيد المتأخرة عند توفر إذن Android.'**
  String get localNotificationsEnabledDescription;

  /// No description provided for @localNotificationChannelName.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات المهام'**
  String get localNotificationChannelName;

  /// No description provided for @localNotificationChannelDescription.
  ///
  /// In ar, this message translates to:
  /// **'تذكير يومي بالحملات والمهام والمستحقات المتأخرة'**
  String get localNotificationChannelDescription;

  /// No description provided for @notificationsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات حالياً'**
  String get notificationsEmpty;

  /// No description provided for @markAsRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد كمقروء'**
  String get markAsRead;

  /// No description provided for @deleteNotification.
  ///
  /// In ar, this message translates to:
  /// **'حذف الإشعار'**
  String get deleteNotification;

  /// No description provided for @checkNotifications.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الإشعارات'**
  String get checkNotifications;

  /// No description provided for @notificationsGenerated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الإشعارات بنجاح'**
  String get notificationsGenerated;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In ar, this message translates to:
  /// **'الثيم'**
  String get theme;

  /// No description provided for @currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get currency;

  /// No description provided for @security.
  ///
  /// In ar, this message translates to:
  /// **'الأمان'**
  String get security;

  /// No description provided for @autoLockDesc.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق تلقائياً عند الخروج أو عدم النشاط'**
  String get autoLockDesc;

  /// No description provided for @autoLockDuration.
  ///
  /// In ar, this message translates to:
  /// **'مدة القفل التلقائي'**
  String get autoLockDuration;

  /// No description provided for @minutes.
  ///
  /// In ar, this message translates to:
  /// **'دقائق'**
  String get minutes;

  /// No description provided for @backupRestore.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي والاستعادة'**
  String get backupRestore;

  /// No description provided for @backupData.
  ///
  /// In ar, this message translates to:
  /// **'نسخ البيانات'**
  String get backupData;

  /// No description provided for @restoreData.
  ///
  /// In ar, this message translates to:
  /// **'استعادة البيانات'**
  String get restoreData;

  /// No description provided for @aboutApp.
  ///
  /// In ar, this message translates to:
  /// **'حول التطبيق'**
  String get aboutApp;

  /// No description provided for @lightMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع النهار'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع الليل'**
  String get darkMode;

  /// No description provided for @systemMode.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get systemMode;

  /// No description provided for @warning.
  ///
  /// In ar, this message translates to:
  /// **'تحذير'**
  String get warning;

  /// No description provided for @importWarning.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من استعادة البيانات؟ سيتم استبدال البيانات الحالية.'**
  String get importWarning;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @importSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم استيراد البيانات بنجاح'**
  String get importSuccess;

  /// No description provided for @relatedTypeMissionLabel.
  ///
  /// In ar, this message translates to:
  /// **'مهمة كبرى'**
  String get relatedTypeMissionLabel;

  /// No description provided for @relatedTypeMissionTaskLabel.
  ///
  /// In ar, this message translates to:
  /// **'مهمة مسجد'**
  String get relatedTypeMissionTaskLabel;

  /// No description provided for @relatedTypePurchaseLabel.
  ///
  /// In ar, this message translates to:
  /// **'عملية شراء'**
  String get relatedTypePurchaseLabel;

  /// No description provided for @relatedTypeWorkerTransactionLabel.
  ///
  /// In ar, this message translates to:
  /// **'معاملة مالية لمفرش'**
  String get relatedTypeWorkerTransactionLabel;

  /// No description provided for @relatedTypeTransporterTransactionLabel.
  ///
  /// In ar, this message translates to:
  /// **'معاملة مالية لناقل'**
  String get relatedTypeTransporterTransactionLabel;

  /// No description provided for @mosquesRegistryTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل المساجد'**
  String get mosquesRegistryTitle;

  /// No description provided for @searchMosqueHint.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن مسجد، حي، أو إمام...'**
  String get searchMosqueHint;

  /// No description provided for @needsFlooringStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج فرش'**
  String get needsFlooringStatusLabel;

  /// No description provided for @completedStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get completedStatusLabel;

  /// No description provided for @quickCallButton.
  ///
  /// In ar, this message translates to:
  /// **'اتصال سريع'**
  String get quickCallButton;

  /// No description provided for @resourcesTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الموارد'**
  String get resourcesTitle;

  /// No description provided for @workersTab.
  ///
  /// In ar, this message translates to:
  /// **'العمال'**
  String get workersTab;

  /// No description provided for @transportersTab.
  ///
  /// In ar, this message translates to:
  /// **'الناقلين'**
  String get transportersTab;

  /// No description provided for @donorsTab.
  ///
  /// In ar, this message translates to:
  /// **'المتبرعين'**
  String get donorsTab;

  /// No description provided for @availableStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get availableStatusLabel;

  /// No description provided for @onMissionStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'في مهمة'**
  String get onMissionStatusLabel;

  /// No description provided for @addWorkerDescriptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'قم بتعبئة بيانات العامل للانضمام إلى فريق الخدمات اللوجستية.'**
  String get addWorkerDescriptionLabel;

  /// No description provided for @basicInformationSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات الأساسية'**
  String get basicInformationSectionTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullNameLabel;

  /// No description provided for @enterWorkerNameHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم العامل'**
  String get enterWorkerNameHint;

  /// No description provided for @jobTitleLabel.
  ///
  /// In ar, this message translates to:
  /// **'المسمى الوظيفي'**
  String get jobTitleLabel;

  /// No description provided for @selectJobTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر المسمى الوظيفي'**
  String get selectJobTitleHint;

  /// No description provided for @contactNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم التواصل'**
  String get contactNumberLabel;

  /// No description provided for @experienceSpecializationSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخبرة والتخصص'**
  String get experienceSpecializationSectionTitle;

  /// No description provided for @specializationLabel.
  ///
  /// In ar, this message translates to:
  /// **'التخصص الدقيق'**
  String get specializationLabel;

  /// No description provided for @specializationHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: حياكة يدوية، قياسات هندسية'**
  String get specializationHint;

  /// No description provided for @initialRatingLevelLabel.
  ///
  /// In ar, this message translates to:
  /// **'مستوى التقييم الأولي'**
  String get initialRatingLevelLabel;

  /// No description provided for @beginnerLabel.
  ///
  /// In ar, this message translates to:
  /// **'مبتدئ'**
  String get beginnerLabel;

  /// No description provided for @experiencedLabel.
  ///
  /// In ar, this message translates to:
  /// **'متمرس'**
  String get experiencedLabel;

  /// No description provided for @expertLabel.
  ///
  /// In ar, this message translates to:
  /// **'خبير'**
  String get expertLabel;

  /// No description provided for @identityDataSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الهوية'**
  String get identityDataSectionTitle;

  /// No description provided for @nationalIdLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهوية الوطنية / الإقامة'**
  String get nationalIdLabel;

  /// No description provided for @nationalIdHint.
  ///
  /// In ar, this message translates to:
  /// **'1XXXXXXXXX'**
  String get nationalIdHint;

  /// No description provided for @nationalIdVerificationInfoLabel.
  ///
  /// In ar, this message translates to:
  /// **'سيتم التحقق من رقم الهوية آلياً عبر نظام الموارد البشرية.'**
  String get nationalIdVerificationInfoLabel;

  /// No description provided for @saveWorkerButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ العامل'**
  String get saveWorkerButton;

  /// No description provided for @addWorkerPageTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عامل جديد'**
  String get addWorkerPageTitle;

  /// No description provided for @campaignsListTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الحملات'**
  String get campaignsListTitle;

  /// No description provided for @addCampaignButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حملة'**
  String get addCampaignButton;

  /// No description provided for @campaignTitleLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الحملة'**
  String get campaignTitleLabel;

  /// No description provided for @campaignDescriptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'وصف الحملة'**
  String get campaignDescriptionLabel;

  /// No description provided for @campaignBudgetLabel.
  ///
  /// In ar, this message translates to:
  /// **'الميزانية الإجمالية'**
  String get campaignBudgetLabel;

  /// No description provided for @campaignTitleRequired.
  ///
  /// In ar, this message translates to:
  /// **'اسم الحملة مطلوب'**
  String get campaignTitleRequired;

  /// No description provided for @campaignBudgetInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل ميزانية صحيحة غير سالبة'**
  String get campaignBudgetInvalid;

  /// No description provided for @editCampaignTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الحملة'**
  String get editCampaignTooltip;

  /// No description provided for @deleteCampaignTooltip.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحملة'**
  String get deleteCampaignTooltip;

  /// No description provided for @deleteCampaignTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحملة'**
  String get deleteCampaignTitle;

  /// No description provided for @deleteCampaignConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف الحملة «{name}»؟'**
  String deleteCampaignConfirmation(Object name);

  /// No description provided for @campaignsDescription.
  ///
  /// In ar, this message translates to:
  /// **'تتبع وإدارة حملات فرش المساجد الجارية والمخطط لها لضمان أعلى معايير الجودة والخدمة لبيوت الله.'**
  String get campaignsDescription;

  /// No description provided for @filterLabel.
  ///
  /// In ar, this message translates to:
  /// **'تصفية'**
  String get filterLabel;

  /// No description provided for @sortLabel.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب'**
  String get sortLabel;

  /// No description provided for @activeNow.
  ///
  /// In ar, this message translates to:
  /// **'جارية الآن'**
  String get activeNow;

  /// No description provided for @planned.
  ///
  /// In ar, this message translates to:
  /// **'مخطط لها'**
  String get planned;

  /// No description provided for @completed.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get completed;

  /// No description provided for @coverageArea.
  ///
  /// In ar, this message translates to:
  /// **'نطاق التغطية'**
  String get coverageArea;

  /// No description provided for @mosquesCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'عدد المساجد'**
  String get mosquesCountLabel;

  /// No description provided for @budgetProgress.
  ///
  /// In ar, this message translates to:
  /// **'تقدم الميزانية'**
  String get budgetProgress;

  /// No description provided for @fundingComplete.
  ///
  /// In ar, this message translates to:
  /// **'اكتمال التمويل'**
  String get fundingComplete;

  /// No description provided for @manageCampaign.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الحملة'**
  String get manageCampaign;

  /// No description provided for @viewDetails.
  ///
  /// In ar, this message translates to:
  /// **'عرض التفاصيل'**
  String get viewDetails;

  /// No description provided for @resourceOverview.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة على الموارد'**
  String get resourceOverview;

  /// No description provided for @resourceOverviewDesc.
  ///
  /// In ar, this message translates to:
  /// **'يتم حالياً توزيع الموارد عبر 3 حملات نشطة. إجمالي مساحة الفرش المتعاقد عليها هذا الشهر بلغت 15,400 متر مربع.'**
  String get resourceOverviewDesc;

  /// No description provided for @installedArea.
  ///
  /// In ar, this message translates to:
  /// **'تم تركيبه'**
  String get installedArea;

  /// No description provided for @underPreparation.
  ///
  /// In ar, this message translates to:
  /// **'تحت التجهيز'**
  String get underPreparation;

  /// No description provided for @assignWorkersPageTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة فرش المساجد'**
  String get assignWorkersPageTitle;

  /// No description provided for @mosqueAreaLabel.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة'**
  String get mosqueAreaLabel;

  /// No description provided for @assignedAreaRequiredLabel.
  ///
  /// In ar, this message translates to:
  /// **'المساحة المطلوبة'**
  String get assignedAreaRequiredLabel;

  /// No description provided for @expectedDeliveryDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'الموعد المتوقع'**
  String get expectedDeliveryDateLabel;

  /// No description provided for @availableWorkersTitle.
  ///
  /// In ar, this message translates to:
  /// **'العمال المتاحون ({count})'**
  String availableWorkersTitle(num count);

  /// No description provided for @workerSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'بحث عن عامل أو تخصص...'**
  String get workerSearchHint;

  /// No description provided for @allocateButton.
  ///
  /// In ar, this message translates to:
  /// **'تخصيص'**
  String get allocateButton;

  /// No description provided for @selectedWorkersCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'العمال المحددين'**
  String get selectedWorkersCountLabel;

  /// No description provided for @totalAllocatedCapacityLabel.
  ///
  /// In ar, this message translates to:
  /// **'القدرة الإجمالية المخصصة'**
  String get totalAllocatedCapacityLabel;

  /// No description provided for @confirmAllocationButton.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التخصيص'**
  String get confirmAllocationButton;

  /// No description provided for @taskDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل مهمة المسجد'**
  String get taskDetailsTitle;

  /// No description provided for @taskExecutionProgressTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقدم التنفيذ'**
  String get taskExecutionProgressTitle;

  /// No description provided for @requiredMaterialsSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'المواد المطلوبة'**
  String get requiredMaterialsSectionTitle;

  /// No description provided for @workTeamSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'فريق العمل'**
  String get workTeamSectionTitle;

  /// No description provided for @addWorkerButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عامل'**
  String get addWorkerButton;

  /// No description provided for @uploadExecutionPhotoButton.
  ///
  /// In ar, this message translates to:
  /// **'رفع صورة الإنجاز'**
  String get uploadExecutionPhotoButton;

  /// No description provided for @openInMapsButton.
  ///
  /// In ar, this message translates to:
  /// **'فتح في الخرائط'**
  String get openInMapsButton;

  /// No description provided for @mediaGalleryTitle.
  ///
  /// In ar, this message translates to:
  /// **'توثيق أعمال التنظيف'**
  String get mediaGalleryTitle;

  /// No description provided for @addMediaButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة وسائط'**
  String get addMediaButton;

  /// No description provided for @totalPhotosLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get totalPhotosLabel;

  /// No description provided for @pendingReviewLabel.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار المراجعة'**
  String get pendingReviewLabel;

  /// No description provided for @approvedLabel.
  ///
  /// In ar, this message translates to:
  /// **'تم اعتمادها'**
  String get approvedLabel;

  /// No description provided for @approvedBadge.
  ///
  /// In ar, this message translates to:
  /// **'معتمد'**
  String get approvedBadge;

  /// No description provided for @pendingBadge.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get pendingBadge;

  /// No description provided for @noteBadge.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة فنية'**
  String get noteBadge;

  /// No description provided for @imageLabel.
  ///
  /// In ar, this message translates to:
  /// **'صورة'**
  String get imageLabel;

  /// No description provided for @videoLabel.
  ///
  /// In ar, this message translates to:
  /// **'فيديو'**
  String get videoLabel;

  /// No description provided for @successLabel.
  ///
  /// In ar, this message translates to:
  /// **'نجاح'**
  String get successLabel;

  /// No description provided for @errorLabel.
  ///
  /// In ar, this message translates to:
  /// **'خطأ'**
  String get errorLabel;

  /// No description provided for @taskFinishedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إكمال المهمة بنجاح'**
  String get taskFinishedSuccess;

  /// No description provided for @missionTasksTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهام المسجد الميدانية'**
  String get missionTasksTitle;

  /// No description provided for @executiveDashboardTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة التحكم التنفيذية'**
  String get executiveDashboardTitle;

  /// No description provided for @executiveDashboardSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'متابعة حالة مشاريع فرش المساجد والخدمات اللوجستية في الوقت الفعلي.'**
  String get executiveDashboardSubtitle;

  /// No description provided for @dashboardWelcomeBackLabel.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بعودتك،'**
  String get dashboardWelcomeBackLabel;

  /// No description provided for @fieldOperationsSupervisorTitle.
  ///
  /// In ar, this message translates to:
  /// **'مشرف التنفيذ الميداني'**
  String get fieldOperationsSupervisorTitle;

  /// No description provided for @activeCampaignsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحملات الميدانية النشطة'**
  String get activeCampaignsTitle;

  /// No description provided for @noCampaignsMessage.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حملات مسجلة حالياً.'**
  String get noCampaignsMessage;

  /// No description provided for @draftStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get draftStatusLabel;

  /// No description provided for @viewCampaignDetailsAndTasks.
  ///
  /// In ar, this message translates to:
  /// **'عرض التفاصيل والمهام ←'**
  String get viewCampaignDetailsAndTasks;

  /// No description provided for @allCampaignsFilter.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allCampaignsFilter;

  /// No description provided for @campaignPeriodLabel.
  ///
  /// In ar, this message translates to:
  /// **'الفترة: {start} إلى {end}'**
  String campaignPeriodLabel(Object start, Object end);

  /// No description provided for @retryLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retryLabel;

  /// No description provided for @donorMosqueCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'في {count} مساجد'**
  String donorMosqueCountLabel(int count);

  /// No description provided for @totalCampaignsLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الحملات'**
  String get totalCampaignsLabel;

  /// No description provided for @activeMissionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'المهمات النشطة'**
  String get activeMissionsLabel;

  /// No description provided for @activeMissionRunning.
  ///
  /// In ar, this message translates to:
  /// **'مهمة جارية'**
  String get activeMissionRunning;

  /// No description provided for @pendingPreparationLabel.
  ///
  /// In ar, this message translates to:
  /// **'مهمات قيد التجهيز'**
  String get pendingPreparationLabel;

  /// No description provided for @annualBudgetStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'حالة الميزانية السنوية'**
  String get annualBudgetStatusLabel;

  /// No description provided for @actualSpendingLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإنفاق الفعلي'**
  String get actualSpendingLabel;

  /// No description provided for @remainingLabel.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get remainingLabel;

  /// No description provided for @currencySAR.
  ///
  /// In ar, this message translates to:
  /// **'ريال سعودي'**
  String get currencySAR;

  /// No description provided for @urgentAlertsLabel.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات عاجلة'**
  String get urgentAlertsLabel;

  /// No description provided for @newLabel.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get newLabel;

  /// No description provided for @followUpNowLabel.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الآن'**
  String get followUpNowLabel;

  /// No description provided for @viewAllTasksLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرض كافة المهام'**
  String get viewAllTasksLabel;

  /// No description provided for @recentMosquesServedLabel.
  ///
  /// In ar, this message translates to:
  /// **'آخر المساجد المخدومة'**
  String get recentMosquesServedLabel;

  /// No description provided for @viewAllLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAllLabel;

  /// No description provided for @completedLabel.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get completedLabel;

  /// No description provided for @inProgressLabel.
  ///
  /// In ar, this message translates to:
  /// **'قيد العمل'**
  String get inProgressLabel;

  /// No description provided for @areaLabel.
  ///
  /// In ar, this message translates to:
  /// **'المساحة'**
  String get areaLabel;

  /// No description provided for @viewDetailsLabel.
  ///
  /// In ar, this message translates to:
  /// **'عرض التفاصيل'**
  String get viewDetailsLabel;

  /// No description provided for @increaseFromLastMonth.
  ///
  /// In ar, this message translates to:
  /// **'زيادة عن الشهر الماضي'**
  String get increaseFromLastMonth;

  /// No description provided for @totalCompletedTasksLabel.
  ///
  /// In ar, this message translates to:
  /// **'المهام المكتملة'**
  String get totalCompletedTasksLabel;

  /// No description provided for @totalPendingTasksLabel.
  ///
  /// In ar, this message translates to:
  /// **'المهام المعلقة'**
  String get totalPendingTasksLabel;

  /// No description provided for @totalDelayedTasksLabel.
  ///
  /// In ar, this message translates to:
  /// **'المهام المتأخرة'**
  String get totalDelayedTasksLabel;

  /// No description provided for @totalInProgressTasksLabel.
  ///
  /// In ar, this message translates to:
  /// **'المهام قيد التنفيذ'**
  String get totalInProgressTasksLabel;

  /// No description provided for @reloadStatisticsLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تحميل الإحصاءات'**
  String get reloadStatisticsLabel;

  /// No description provided for @currencyYER.
  ///
  /// In ar, this message translates to:
  /// **'YER'**
  String get currencyYER;

  /// No description provided for @totalBudgetLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الميزانية'**
  String get totalBudgetLabel;

  /// No description provided for @totalExpensesLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المصروفات'**
  String get totalExpensesLabel;

  /// No description provided for @remainingBudgetLabel.
  ///
  /// In ar, this message translates to:
  /// **'الميزانية المتبقية'**
  String get remainingBudgetLabel;

  /// No description provided for @notificationsCategoryAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get notificationsCategoryAll;

  /// No description provided for @notificationsCategoryOperations.
  ///
  /// In ar, this message translates to:
  /// **'عمليات'**
  String get notificationsCategoryOperations;

  /// No description provided for @notificationsCategoryFinance.
  ///
  /// In ar, this message translates to:
  /// **'مالية'**
  String get notificationsCategoryFinance;

  /// No description provided for @urgentNotificationsLabel.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات عاجلة'**
  String get urgentNotificationsLabel;

  /// No description provided for @markAllAsReadLabel.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل كمقروء'**
  String get markAllAsReadLabel;

  /// No description provided for @previousNotificationsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات السابقة'**
  String get previousNotificationsLabel;

  /// No description provided for @controlCenterLabel.
  ///
  /// In ar, this message translates to:
  /// **'مركز التحكم'**
  String get controlCenterLabel;

  /// No description provided for @unreadNotificationsRequireAction.
  ///
  /// In ar, this message translates to:
  /// **'لديك {count} إشعارات غير مقروءة تتطلب إجراءً فورياً.'**
  String unreadNotificationsRequireAction(int count);

  /// No description provided for @urgentOperationsLabel.
  ///
  /// In ar, this message translates to:
  /// **'عاجل • عمليات'**
  String get urgentOperationsLabel;

  /// No description provided for @importantFinanceLabel.
  ///
  /// In ar, this message translates to:
  /// **'هام • مالية'**
  String get importantFinanceLabel;

  /// No description provided for @detailsLabel.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get detailsLabel;

  /// No description provided for @emailNotificationsLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailNotificationsLabel;

  /// No description provided for @mobileAlertsLabel.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات الجوال'**
  String get mobileAlertsLabel;

  /// No description provided for @generalSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات العامة'**
  String get generalSettingsTitle;

  /// No description provided for @autoLockWalletTitle.
  ///
  /// In ar, this message translates to:
  /// **'قفل المحفظة تلقائياً'**
  String get autoLockWalletTitle;

  /// No description provided for @backupLocalSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء نسخة احتياطية محلية آمنة لكافة البيانات'**
  String get backupLocalSubtitle;

  /// No description provided for @backupShareLabel.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة / حفظ'**
  String get backupShareLabel;

  /// No description provided for @backupShareSubject.
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية لقاعدة بيانات Carpets Tasks'**
  String get backupShareSubject;

  /// No description provided for @backupShareText.
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية لقاعدة بيانات التطبيق'**
  String get backupShareText;

  /// No description provided for @backupShareError.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت مشاركة النسخة الاحتياطية'**
  String get backupShareError;

  /// No description provided for @backLabel.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get backLabel;

  /// No description provided for @processingPleaseWait.
  ///
  /// In ar, this message translates to:
  /// **'جاري المعالجة... يرجى الانتظار'**
  String get processingPleaseWait;

  /// No description provided for @reloadSettingsButton.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تحميل الإعدادات'**
  String get reloadSettingsButton;

  /// No description provided for @restoreFileAccessError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الوصول إلى الملف المحدد'**
  String get restoreFileAccessError;

  /// No description provided for @restorePickerError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر اختيار ملف النسخة الاحتياطية'**
  String get restorePickerError;

  /// No description provided for @restoreConfirmationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد استعادة البيانات'**
  String get restoreConfirmationTitle;

  /// No description provided for @restoreConfirmationMessage.
  ///
  /// In ar, this message translates to:
  /// **'سيتم استبدال قاعدة البيانات الحالية. ستُنشأ نسخة أمان تلقائية قبل الاستبدال. هل تريد المتابعة؟'**
  String get restoreConfirmationMessage;

  /// No description provided for @restoreButton.
  ///
  /// In ar, this message translates to:
  /// **'استعادة'**
  String get restoreButton;

  /// No description provided for @restorePickerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر ملف نسخة احتياطية صالحاً'**
  String get restorePickerSubtitle;

  /// No description provided for @yemeniRialLabel.
  ///
  /// In ar, this message translates to:
  /// **'ريال يمني (YER)'**
  String get yemeniRialLabel;

  /// No description provided for @profileLabel.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profileLabel;

  /// No description provided for @editProfileLabel.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البيانات'**
  String get editProfileLabel;

  /// No description provided for @emailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailLabel;

  /// No description provided for @contactNumberSettingsLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم التواصل'**
  String get contactNumberSettingsLabel;

  /// No description provided for @appearanceLabel.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get appearanceLabel;

  /// No description provided for @languageAndCurrencyLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللغة والعملة'**
  String get languageAndCurrencyLabel;

  /// No description provided for @interfaceLanguageLabel.
  ///
  /// In ar, this message translates to:
  /// **'لغة الواجهة'**
  String get interfaceLanguageLabel;

  /// No description provided for @arabicSaudiLabel.
  ///
  /// In ar, this message translates to:
  /// **'العربية (السعودية)'**
  String get arabicSaudiLabel;

  /// No description provided for @defaultCurrencyLabel.
  ///
  /// In ar, this message translates to:
  /// **'العملة الافتراضية'**
  String get defaultCurrencyLabel;

  /// No description provided for @sarCurrencyLabel.
  ///
  /// In ar, this message translates to:
  /// **'ريال سعودي (SAR)'**
  String get sarCurrencyLabel;

  /// No description provided for @dataAndBackupLabel.
  ///
  /// In ar, this message translates to:
  /// **'البيانات والنسخ الاحتياطي'**
  String get dataAndBackupLabel;

  /// No description provided for @lastBackupLabel.
  ///
  /// In ar, this message translates to:
  /// **'آخر نسخة احتياطية'**
  String get lastBackupLabel;

  /// No description provided for @backupNowLabel.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الآن'**
  String get backupNowLabel;

  /// No description provided for @restoreDataLabel.
  ///
  /// In ar, this message translates to:
  /// **'استعادة البيانات'**
  String get restoreDataLabel;

  /// No description provided for @exportCsvLabel.
  ///
  /// In ar, this message translates to:
  /// **'تصدير كـ CSV'**
  String get exportCsvLabel;

  /// No description provided for @securityAndPrivacyLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأمان والخصوصية'**
  String get securityAndPrivacyLabel;

  /// No description provided for @changePasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get changePasswordLabel;

  /// No description provided for @twoFactorAuthLabel.
  ///
  /// In ar, this message translates to:
  /// **'المصادقة الثنائية'**
  String get twoFactorAuthLabel;

  /// No description provided for @notEnabledLabel.
  ///
  /// In ar, this message translates to:
  /// **'غير مفعل'**
  String get notEnabledLabel;

  /// No description provided for @logoutLabel.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logoutLabel;

  /// No description provided for @fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get fieldRequired;

  /// No description provided for @invalidNumberMessage.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في الرقم'**
  String get invalidNumberMessage;

  /// No description provided for @settlementLedgerTitle.
  ///
  /// In ar, this message translates to:
  /// **'دفتر التسويات'**
  String get settlementLedgerTitle;

  /// No description provided for @settlementWorker.
  ///
  /// In ar, this message translates to:
  /// **'عامل'**
  String get settlementWorker;

  /// No description provided for @settlementTransporter.
  ///
  /// In ar, this message translates to:
  /// **'ناقل'**
  String get settlementTransporter;

  /// No description provided for @settlementObligation.
  ///
  /// In ar, this message translates to:
  /// **'التزام'**
  String get settlementObligation;

  /// No description provided for @settlementPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة'**
  String get settlementPayment;

  /// No description provided for @settlementDue.
  ///
  /// In ar, this message translates to:
  /// **'المستحق'**
  String get settlementDue;

  /// No description provided for @settlementPaid.
  ///
  /// In ar, this message translates to:
  /// **'المخصص'**
  String get settlementPaid;

  /// No description provided for @settlementRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get settlementRemaining;

  /// No description provided for @settlementUnallocated.
  ///
  /// In ar, this message translates to:
  /// **'غير المخصص'**
  String get settlementUnallocated;

  /// No description provided for @settlementOverdue.
  ///
  /// In ar, this message translates to:
  /// **'المتأخر'**
  String get settlementOverdue;

  /// No description provided for @settlementParty.
  ///
  /// In ar, this message translates to:
  /// **'العامل أو الناقل'**
  String get settlementParty;

  /// No description provided for @settlementAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get settlementAmount;

  /// No description provided for @settlementDueDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الاستحقاق'**
  String get settlementDueDate;

  /// No description provided for @settlementNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get settlementNote;

  /// No description provided for @settlementAddEntry.
  ///
  /// In ar, this message translates to:
  /// **'إضافة قيد للدفتر'**
  String get settlementAddEntry;

  /// No description provided for @settlementSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get settlementSave;

  /// No description provided for @settlementNoEntries.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قيود تسوية لهذا الحساب.'**
  String get settlementNoEntries;

  /// No description provided for @settlementLegacyNotice.
  ///
  /// In ar, this message translates to:
  /// **'المعاملات التاريخية محفوظة كما هي ولا تدخل في هذا الدفتر. لم يُفترض لها تاريخ استحقاق أو تخصيص.'**
  String get settlementLegacyNotice;

  /// No description provided for @settlementReverse.
  ///
  /// In ar, this message translates to:
  /// **'عكس القيد'**
  String get settlementReverse;

  /// No description provided for @settlementReverseReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب العكس'**
  String get settlementReverseReason;

  /// No description provided for @settlementReverseConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد عكس هذا القيد؟ سيبقى القيد الأصلي محفوظاً في سجل التدقيق.'**
  String get settlementReverseConfirm;

  /// No description provided for @settlementPartyRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر عاملاً أو ناقلاً.'**
  String get settlementPartyRequired;

  /// No description provided for @settlementAmountInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً أكبر من صفر.'**
  String get settlementAmountInvalid;

  /// No description provided for @settlementDueDateRequired.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الاستحقاق مطلوب للالتزام الجديد.'**
  String get settlementDueDateRequired;

  /// No description provided for @settlementSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ قيد التسوية.'**
  String get settlementSaved;

  /// No description provided for @settlementReviewSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر أو مرجع المراجعة'**
  String get settlementReviewSource;

  /// No description provided for @settlementWorkerEarning.
  ///
  /// In ar, this message translates to:
  /// **'استحقاق'**
  String get settlementWorkerEarning;

  /// No description provided for @settlementWorkerAdvance.
  ///
  /// In ar, this message translates to:
  /// **'سلفة'**
  String get settlementWorkerAdvance;

  /// No description provided for @settlementTransporterCharge.
  ///
  /// In ar, this message translates to:
  /// **'تكلفة مستحقة'**
  String get settlementTransporterCharge;

  /// No description provided for @settlementTransporterPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة'**
  String get settlementTransporterPayment;

  /// No description provided for @settlementAuditHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل التدقيق'**
  String get settlementAuditHistory;

  /// No description provided for @settlementAuditEntryCreated.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل قيد في الدفتر'**
  String get settlementAuditEntryCreated;

  /// No description provided for @settlementAuditEntryReversed.
  ///
  /// In ar, this message translates to:
  /// **'عكس قيد'**
  String get settlementAuditEntryReversed;

  /// No description provided for @settlementAuditAllocationCreated.
  ///
  /// In ar, this message translates to:
  /// **'تخصيص مبلغ'**
  String get settlementAuditAllocationCreated;

  /// No description provided for @settlementAuditAllocationReversed.
  ///
  /// In ar, this message translates to:
  /// **'عكس تخصيص'**
  String get settlementAuditAllocationReversed;

  /// No description provided for @settlementEntryType.
  ///
  /// In ar, this message translates to:
  /// **'نوع القيد'**
  String get settlementEntryType;

  /// No description provided for @settlementReversalEntry.
  ///
  /// In ar, this message translates to:
  /// **'قيد عكسي'**
  String get settlementReversalEntry;

  /// No description provided for @settlementHistoricalReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة المعاملات التاريخية'**
  String get settlementHistoricalReview;

  /// No description provided for @settlementReviewAction.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل المراجعة'**
  String get settlementReviewAction;

  /// No description provided for @settlementReviewed.
  ///
  /// In ar, this message translates to:
  /// **'تمت المراجعة'**
  String get settlementReviewed;

  /// No description provided for @settlementNotReviewed.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم المراجعة'**
  String get settlementNotReviewed;

  /// No description provided for @settlementDeletedRecord.
  ///
  /// In ar, this message translates to:
  /// **'محذوف منطقيًا'**
  String get settlementDeletedRecord;

  /// No description provided for @settlementOriginalType.
  ///
  /// In ar, this message translates to:
  /// **'النوع الأصلي'**
  String get settlementOriginalType;

  /// No description provided for @settlementReviewNote.
  ///
  /// In ar, this message translates to:
  /// **'قرار وملاحظة المراجعة'**
  String get settlementReviewNote;

  /// No description provided for @settlementAuditHistoricalReviewRecorded.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة سجل تاريخي'**
  String get settlementAuditHistoricalReviewRecorded;

  /// No description provided for @currencyCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'رمز العملة'**
  String get currencyCodeLabel;

  /// No description provided for @reportCampaign.
  ///
  /// In ar, this message translates to:
  /// **'تقرير الحملة'**
  String get reportCampaign;

  /// No description provided for @reportCosts.
  ///
  /// In ar, this message translates to:
  /// **'تقرير التكاليف'**
  String get reportCosts;

  /// No description provided for @reportWorkerStatement.
  ///
  /// In ar, this message translates to:
  /// **'كشف العامل'**
  String get reportWorkerStatement;

  /// No description provided for @reportTransporterStatement.
  ///
  /// In ar, this message translates to:
  /// **'كشف الناقل'**
  String get reportTransporterStatement;

  /// No description provided for @reportMosqueStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة المساجد'**
  String get reportMosqueStatus;

  /// No description provided for @reportSelectCampaign.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحملة'**
  String get reportSelectCampaign;

  /// No description provided for @reportSelectParty.
  ///
  /// In ar, this message translates to:
  /// **'اختر الاسم'**
  String get reportSelectParty;

  /// No description provided for @reportGenerateButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء التقرير'**
  String get reportGenerateButton;

  /// No description provided for @reportPreviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'معاينة التقرير'**
  String get reportPreviewTitle;

  /// No description provided for @reportExportExcelButton.
  ///
  /// In ar, this message translates to:
  /// **'تصدير Excel'**
  String get reportExportExcelButton;

  /// No description provided for @reportShareButton.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة الملف'**
  String get reportShareButton;

  /// No description provided for @reportGeneratedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإنشاء'**
  String get reportGeneratedAt;

  /// No description provided for @reportNoData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات لهذا التقرير.'**
  String get reportNoData;

  /// No description provided for @reportSectionCampaign.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الحملة'**
  String get reportSectionCampaign;

  /// No description provided for @reportSectionContributions.
  ///
  /// In ar, this message translates to:
  /// **'مساهمات فاعلي الخير'**
  String get reportSectionContributions;

  /// No description provided for @reportSectionEstimates.
  ///
  /// In ar, this message translates to:
  /// **'التقدير المعتمد'**
  String get reportSectionEstimates;

  /// No description provided for @reportSectionPurchases.
  ///
  /// In ar, this message translates to:
  /// **'المشتريات الفعلية'**
  String get reportSectionPurchases;

  /// No description provided for @reportSectionPurchaseTotals.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المشتريات حسب العملة'**
  String get reportSectionPurchaseTotals;

  /// No description provided for @reportSectionAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get reportSectionAccount;

  /// No description provided for @reportSectionLedger.
  ///
  /// In ar, this message translates to:
  /// **'قيود دفتر التسوية'**
  String get reportSectionLedger;

  /// No description provided for @reportSectionBalances.
  ///
  /// In ar, this message translates to:
  /// **'الأرصدة حسب العملة'**
  String get reportSectionBalances;

  /// No description provided for @reportSectionMosques.
  ///
  /// In ar, this message translates to:
  /// **'حالة زيارات المساجد'**
  String get reportSectionMosques;

  /// No description provided for @reportSectionTaskStatuses.
  ///
  /// In ar, this message translates to:
  /// **'ملخص حالات الزيارات'**
  String get reportSectionTaskStatuses;

  /// No description provided for @reportRecordIdLabel.
  ///
  /// In ar, this message translates to:
  /// **'المعرف'**
  String get reportRecordIdLabel;

  /// No description provided for @reportReceivedAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم'**
  String get reportReceivedAmountLabel;

  /// No description provided for @reportStartDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ البدء'**
  String get reportStartDateLabel;

  /// No description provided for @reportEndDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانتهاء'**
  String get reportEndDateLabel;

  /// No description provided for @reportDonorNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'فاعل الخير'**
  String get reportDonorNameLabel;

  /// No description provided for @reportCarpetQuantityLabel.
  ///
  /// In ar, this message translates to:
  /// **'كمية السجاد'**
  String get reportCarpetQuantityLabel;

  /// No description provided for @reportInsulationQuantityLabel.
  ///
  /// In ar, this message translates to:
  /// **'كمية العازل'**
  String get reportInsulationQuantityLabel;

  /// No description provided for @reportGlueQuantityLabel.
  ///
  /// In ar, this message translates to:
  /// **'كمية الغراء'**
  String get reportGlueQuantityLabel;

  /// No description provided for @reportEstimatedTotalLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي التقدير'**
  String get reportEstimatedTotalLabel;

  /// No description provided for @reportMaterialTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع المادة'**
  String get reportMaterialTypeLabel;

  /// No description provided for @reportUnitPriceLabel.
  ///
  /// In ar, this message translates to:
  /// **'سعر الوحدة'**
  String get reportUnitPriceLabel;

  /// No description provided for @reportTotalLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get reportTotalLabel;

  /// No description provided for @reportSupplierLabel.
  ///
  /// In ar, this message translates to:
  /// **'المورد'**
  String get reportSupplierLabel;

  /// No description provided for @reportPurchaseDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الشراء'**
  String get reportPurchaseDateLabel;

  /// No description provided for @reportPartyNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الحساب'**
  String get reportPartyNameLabel;

  /// No description provided for @reportEntryKindLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع القيد'**
  String get reportEntryKindLabel;

  /// No description provided for @reportAllocatedAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المخصص'**
  String get reportAllocatedAmountLabel;

  /// No description provided for @reportSourceLabel.
  ///
  /// In ar, this message translates to:
  /// **'المصدر'**
  String get reportSourceLabel;

  /// No description provided for @reportEffectLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأثر'**
  String get reportEffectLabel;

  /// No description provided for @reportTaskStatusLabel.
  ///
  /// In ar, this message translates to:
  /// **'حالة الزيارة'**
  String get reportTaskStatusLabel;

  /// No description provided for @reportStatusCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'العدد'**
  String get reportStatusCountLabel;

  /// No description provided for @reportDeliveredCarpetLabel.
  ///
  /// In ar, this message translates to:
  /// **'السجاد المستلم'**
  String get reportDeliveredCarpetLabel;

  /// No description provided for @reportDeliveredInsulationLabel.
  ///
  /// In ar, this message translates to:
  /// **'العازل المستلم'**
  String get reportDeliveredInsulationLabel;

  /// No description provided for @reportDeliveredGlueLabel.
  ///
  /// In ar, this message translates to:
  /// **'الغراء المستلم'**
  String get reportDeliveredGlueLabel;

  /// No description provided for @reportShareError.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت مشاركة الملف.'**
  String get reportShareError;

  /// No description provided for @reportSharePdf.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء ومشاركة PDF'**
  String get reportSharePdf;

  /// No description provided for @reportShareExcel.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء ومشاركة Excel'**
  String get reportShareExcel;

  /// No description provided for @mosqueDetailsSection.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المسجد'**
  String get mosqueDetailsSection;

  /// No description provided for @mosquePersonnelSection.
  ///
  /// In ar, this message translates to:
  /// **'الأئمة والوكلاء'**
  String get mosquePersonnelSection;

  /// No description provided for @addImamAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة إمام'**
  String get addImamAction;

  /// No description provided for @addAgentAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة وكيل'**
  String get addAgentAction;

  /// No description provided for @personRoleLabel.
  ///
  /// In ar, this message translates to:
  /// **'الصفة'**
  String get personRoleLabel;

  /// No description provided for @imamRoleLabel.
  ///
  /// In ar, this message translates to:
  /// **'إمام'**
  String get imamRoleLabel;

  /// No description provided for @agentRoleLabel.
  ///
  /// In ar, this message translates to:
  /// **'وكيل'**
  String get agentRoleLabel;

  /// No description provided for @purchaseDetailsSection.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المشتريات'**
  String get purchaseDetailsSection;

  /// No description provided for @purchaseSupplierSection.
  ///
  /// In ar, this message translates to:
  /// **'المورد والتاريخ'**
  String get purchaseSupplierSection;

  /// No description provided for @supplierNameOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المورد (اختياري)'**
  String get supplierNameOptionalLabel;

  /// No description provided for @purchaseDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الشراء'**
  String get purchaseDateLabel;

  /// No description provided for @removeAssignmentLabel.
  ///
  /// In ar, this message translates to:
  /// **'إزالة التعيين'**
  String get removeAssignmentLabel;

  /// No description provided for @removeAssignmentConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إزالة {worker} من هذه المهمة؟'**
  String removeAssignmentConfirmation(String worker);

  /// No description provided for @editWorkerAssignmentTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل تعيين {worker}'**
  String editWorkerAssignmentTitle(String worker);

  /// No description provided for @allocateWorkerTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعيين {worker}'**
  String allocateWorkerTitle(String worker);

  /// No description provided for @workerAssignmentSection.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل التعيين'**
  String get workerAssignmentSection;

  /// No description provided for @areaSquareMeterUnit.
  ///
  /// In ar, this message translates to:
  /// **'م²'**
  String get areaSquareMeterUnit;

  /// No description provided for @expectedEarningsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأجر المتوقع (ريال يمني)'**
  String get expectedEarningsLabel;

  /// No description provided for @assignmentAreaInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مساحة أكبر من صفر.'**
  String get assignmentAreaInvalid;

  /// No description provided for @assignmentEarningsInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل أجراً صالحاً غير سالب.'**
  String get assignmentEarningsInvalid;

  /// No description provided for @resourcesTabLabel.
  ///
  /// In ar, this message translates to:
  /// **'الموارد'**
  String get resourcesTabLabel;

  /// No description provided for @appLockTitle.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get appLockTitle;

  /// No description provided for @setAppPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء كلمة مرور التطبيق'**
  String get setAppPasswordTitle;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get passwordLabel;

  /// No description provided for @unlockButton.
  ///
  /// In ar, this message translates to:
  /// **'فتح القفل'**
  String get unlockButton;

  /// No description provided for @savePasswordButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ كلمة المرور'**
  String get savePasswordButton;

  /// No description provided for @passwordsMustMatchError.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تتطابق كلمتا المرور.'**
  String get passwordsMustMatchError;

  /// No description provided for @appPasswordSaveError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ كلمة مرور التطبيق.'**
  String get appPasswordSaveError;

  /// No description provided for @incorrectPasswordError.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور غير صحيحة.'**
  String get incorrectPasswordError;

  /// No description provided for @appPasswordVerifyError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر التحقق من كلمة مرور التطبيق.'**
  String get appPasswordVerifyError;

  /// No description provided for @passwordsDoNotMatchError.
  ///
  /// In ar, this message translates to:
  /// **'كلمتا المرور غير متطابقتين.'**
  String get passwordsDoNotMatchError;

  /// No description provided for @passwordChangedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور بنجاح.'**
  String get passwordChangedSuccessBody;

  /// No description provided for @profileAdminTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحمد محمد (مدير العمليات)'**
  String get profileAdminTitle;

  /// No description provided for @deletePurchaseTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف عملية الشراء'**
  String get deletePurchaseTitle;

  /// No description provided for @deletePurchaseConfirmationBody.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف عملية الشراء هذه؟'**
  String get deletePurchaseConfirmationBody;

  /// No description provided for @currentCampaignLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحملة الحالية'**
  String get currentCampaignLabel;

  /// No description provided for @targetMosquesCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المساجد المستهدفة: {count}'**
  String targetMosquesCountLabel(int count);

  /// No description provided for @completionProgressLabel.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الإنجاز: {completed}/{total}'**
  String completionProgressLabel(int completed, int total);

  /// No description provided for @allTasksFilterLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allTasksFilterLabel;

  /// No description provided for @pendingTasksFilterLabel.
  ///
  /// In ar, this message translates to:
  /// **'معلقة'**
  String get pendingTasksFilterLabel;

  /// No description provided for @inProgressTasksFilterLabel.
  ///
  /// In ar, this message translates to:
  /// **'قيد التنفيذ'**
  String get inProgressTasksFilterLabel;

  /// No description provided for @completedTasksFilterLabel.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get completedTasksFilterLabel;

  /// No description provided for @noTasksForFilterBody.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام تطابق عامل التصفية المحدد.'**
  String get noTasksForFilterBody;

  /// No description provided for @fallbackMosqueNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'مسجد غير معروف'**
  String get fallbackMosqueNameLabel;

  /// No description provided for @fallbackMosqueDistrictLabel.
  ///
  /// In ar, this message translates to:
  /// **'حي غير معروف'**
  String get fallbackMosqueDistrictLabel;

  /// No description provided for @fallbackMosqueCityLabel.
  ///
  /// In ar, this message translates to:
  /// **'مدينة غير معروفة'**
  String get fallbackMosqueCityLabel;

  /// No description provided for @fallbackWorkerNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'مفرش ميداني'**
  String get fallbackWorkerNameLabel;

  /// No description provided for @noWorkersAssignedToTaskBody.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تعيين مفرشين لهذه المهمة بعد.'**
  String get noWorkersAssignedToTaskBody;

  /// No description provided for @carpetProductDescription.
  ///
  /// In ar, this message translates to:
  /// **'سجاد بلجيكي عالي الجودة'**
  String get carpetProductDescription;

  /// No description provided for @insulationProductDescription.
  ///
  /// In ar, this message translates to:
  /// **'لباد وطني عازل (10 ملم)'**
  String get insulationProductDescription;

  /// No description provided for @glueProductDescription.
  ///
  /// In ar, this message translates to:
  /// **'صمغ تركي مخصص للمساجد'**
  String get glueProductDescription;

  /// No description provided for @deliveredAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم: {amount} {unit}'**
  String deliveredAmountLabel(String amount, String unit);

  /// No description provided for @jumboGlueBoxesLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} علب جامبو'**
  String jumboGlueBoxesLabel(int count);

  /// No description provided for @glueBoxesLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} علب'**
  String glueBoxesLabel(int count);

  /// No description provided for @assignedAreaValueLabel.
  ///
  /// In ar, this message translates to:
  /// **'{area} م²'**
  String assignedAreaValueLabel(String area);

  /// No description provided for @workerCountValueLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} مفرشين'**
  String workerCountValueLabel(int count);

  /// No description provided for @supplierLabel.
  ///
  /// In ar, this message translates to:
  /// **'المورد'**
  String get supplierLabel;

  /// No description provided for @missionAddedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الحملة بنجاح.'**
  String get missionAddedSuccessBody;

  /// No description provided for @missionUpdatedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الحملة بنجاح.'**
  String get missionUpdatedSuccessBody;

  /// No description provided for @missionDeletedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الحملة بنجاح.'**
  String get missionDeletedSuccessBody;

  /// No description provided for @donorAddedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة فاعل الخير بنجاح.'**
  String get donorAddedSuccessBody;

  /// No description provided for @donorUpdatedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث بيانات فاعل الخير بنجاح.'**
  String get donorUpdatedSuccessBody;

  /// No description provided for @donorDeletedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف فاعل الخير بنجاح.'**
  String get donorDeletedSuccessBody;

  /// No description provided for @costEstimateAddedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة تقدير التكلفة بنجاح.'**
  String get costEstimateAddedSuccessBody;

  /// No description provided for @costEstimateUpdatedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث تقدير التكلفة بنجاح.'**
  String get costEstimateUpdatedSuccessBody;

  /// No description provided for @missionDonorAddedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة المساهمة بنجاح.'**
  String get missionDonorAddedSuccessBody;

  /// No description provided for @missionDonorDeletedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المساهمة بنجاح.'**
  String get missionDonorDeletedSuccessBody;

  /// No description provided for @workerAssignedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تعيين المفرش بنجاح.'**
  String get workerAssignedSuccessBody;

  /// No description provided for @workerAssignmentUpdatedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث تعيين المفرش بنجاح.'**
  String get workerAssignmentUpdatedSuccessBody;

  /// No description provided for @workerRemovedSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تمت إزالة المفرش من المهمة.'**
  String get workerRemovedSuccessBody;

  /// No description provided for @missionTaskValuesInvalidError.
  ///
  /// In ar, this message translates to:
  /// **'بيانات مهمة المسجد غير صالحة.'**
  String get missionTaskValuesInvalidError;

  /// No description provided for @missionTaskStatusInvalidError.
  ///
  /// In ar, this message translates to:
  /// **'حالة مهمة المسجد غير صالحة.'**
  String get missionTaskStatusInvalidError;

  /// No description provided for @missionTaskStatusTransitionInvalidError.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن الانتقال إلى حالة المهمة المحددة.'**
  String get missionTaskStatusTransitionInvalidError;

  /// No description provided for @deliveredQuantitiesNonNegativeError.
  ///
  /// In ar, this message translates to:
  /// **'يجب ألا تكون الكميات المستلمة سالبة.'**
  String get deliveredQuantitiesNonNegativeError;

  /// No description provided for @deliveredQuantitiesExceedPlannedError.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن أن تتجاوز الكميات المستلمة الكميات المطلوبة.'**
  String get deliveredQuantitiesExceedPlannedError;

  /// No description provided for @arabicLanguageLabel.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabicLanguageLabel;

  /// No description provided for @englishLanguageLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإنجليزية'**
  String get englishLanguageLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
