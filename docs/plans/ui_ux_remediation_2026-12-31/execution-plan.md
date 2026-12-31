# الخطة التنفيذية — التحسين الشامل للواجهات ومعالجة العيوب الوظيفية

## هوية الخطة

- **Plan ID:** `PLAN-CARPETS-UIUX-REMEDIATION`
- **الإصدار:** `1.2.0`
- **الحالة:** `BASELINED` (بعد إصلاحات التدقيق CR-UIUX-003)
- **Manifest:** `2.1.0`
- **العقود:** WorkPackage `1.1.0`؛ Execution وVerification `1.0.0` (مراجعات العقود: `2`)
- **المواصفة:** `TCA-SPEC-001@1.0.0`
- **المسار:** `docs/plans/ui_ux_remediation_2026-12-31/`

## موجات التنفيذ وحزم العمل

| الموجة | الحزمة | المخرج الرئيسي | المهارات المساندة |
| --- | --- | --- | --- |
| WAVE-001 | `WP-UIUX-BASE-001` | `UI_UX_BASELINE_ASSESSMENT.md` + سجل الأسباب الجذرية | `architecture-auditor`, `design-system-tokens-auditor`, `usability-heuristics-auditor` |
| WAVE-002 | `WP-UIUX-DS-001` | `UI_DESIGN_SYSTEM_SPECIFICATION.md` + تحديث `AppTheme`/`AppColorScheme` | `design-system-tokens-auditor`, `color-contrast-auditor`, `ui-design-principles-auditor` |
| WAVE-003 | `WP-UIUX-NAV-001` | تفعيل `AppRouter`، صفحات النماذج المستقلة، إصلاح المتبرعين، `mosque_personnel` | `forms-ux-auditor`, `usability-heuristics-auditor`, `sqlite3_management` |
| WAVE-004 | `WP-UIUX-L10N-001` | `LOCALIZATION_AND_DIRECTIONALITY_AUDIT.md`، RTL/LTR عام، LTR رقمي، شريط التنقل | `typography-readability-auditor`, `responsive-layout-auditor` |
| WAVE-005 | `WP-UIUX-FUNC-001` | إصلاح `SettingsCubit`/`CarpetsApp`، خارطة الطريق، قائمة الحملات | `usability-heuristics-auditor`, `performance_auditor`, `architecture-auditor` |
| WAVE-006 | `WP-UIUX-CURR-001` | `MULTI_CURRENCY_IMPLEMENTATION_REPORT.md`، جدول العملات والترحيل | `sqlite3_management`, `functional-auditor` |
| WAVE-007 | `WP-UIUX-AUDIT-001` | `UI_UX_REMEDIATION_REPORT.md`, `UI_UX_ACCEPTANCE_TEST_REPORT.md`, `REMAINING_ISSUES.md` | جميع مهارات الواجهة السبعة + `integration_test` |

## ملخص الملاحظات المرجعية المثبتة من فحص الكود

- `lib/core/routing/app_router.dart` معطّل بالكامل (معلّق)، والتنقل يتم عبر `Navigator.push` متفرق.
- `lib/core/theme/app_theme.dart` يضبط `appBarTheme.iconTheme` على `colorScheme.onPrimary` فوق خلفية `colorScheme.surface`، ما يسبب ضعف التباين في أزرار الرجوع والإعدادات؛ كما أن `cardTheme` في الوضع الداكن يستخدم `surfaceContainerLow` وحدوداً بشفافية `0.3` مما يضعف التمييز، و`inputDecorationTheme` يستخدم `AppRadius.borderRadiusMedium` (`12px`) وحشوة `16x16`.
- `missions_page.dart` يحتوي على ألوان ثابتة (`Colors.deepOrange`, `Colors.orange`, `Colors.amber`, `Colors.indigo`, `Colors.teal`, `Colors.grey`) مخالفة لقاعدة `ui_standards.md`.
- نماذج الإدخال في `donors_management_page.dart` و`missions_page.dart` و`mosques_page.dart` و`purchases_list_page.dart` و`assign_workers_page.dart` و`mission_tasks_page.dart` تستخدم `showDialog` بدلاً من صفحات مستقلة.
- `MosquesTable` (`lib/core/tables/mosques_table.dart`) يخزن `imam_name` و`imam_phone` كأعمدة مفردة على جدول `mosques` دون جدول أشخاص مستقل أو دعم تعدد الأئمة والوكلاء (يتطلب ترحيل `v23+` مع توافق استعادة `v16..v22`).
- 5 صفحات تفرض `Directionality(textDirection: TextDirection.rtl)` يدوياً (`missions_page.dart`, `purchase_form_page.dart`, `add_transporter_page.dart`, `resources_page.dart`, `add_worker_page.dart`) بالإضافة إلى نص عنوان ثابت `'إدارة سجاد المساجد'` في `lib/app.dart`.
- شريط التنقل في `dashboard_page.dart` محصور بارتفاع `60` بكسل مع تسمية إنجليزية طويلة (`Resources Management`).
- `SettingsCubit.updateSettings` يبث `SettingsLoading()` ثم يستدعي `AppSettingsScope.of(context).apply(...)` الذي يعيد بناء `MaterialApp` بالكامل في `lib/app.dart` (مع الحفاظ على `navigatorKey` الحالي).
- **خط أساس العملات (مصحح):** `SqliteService` عند `_version = 22` ويحتوي بالفعل `currencies` (`v21`) و`migrateCurrencyRules` (`v22`)، و`AppSettingsController` يدعم `supportedCurrencies` ولا يفرض تحويل `SAR -> YER`. الفجوة المتبقية هي استخدام `localization.currencyRial` الثابت في واجهات (`resources_page.dart`, `purchase_form_page.dart`, `purchases_list_page.dart`) واستكمال تفصيل العملة/المجاميع حسب `currency_code` في تقارير PDF/Excel (`DEC-UIUX-001/005`).
