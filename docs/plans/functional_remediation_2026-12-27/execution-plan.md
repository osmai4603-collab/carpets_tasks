# مسودة تاريخية مستبدلة — خطة معالجة الفجوات الوظيفية

> **غير مرجعية للتنفيذ.** هذا الملف هو إصدار تاريخي v1.0.0 ويحتوي نطاقًا ومعرفات قديمة. النسخة الحالية الوحيدة هي [README.md](README.md) و[execution-plan.json](execution-plan.json) v1.2.0 مع تفاصيل [المراحل](phases/README.md). لا تستخدم مهام أو معايير هذا الملف؛ احتُفظ به لتاريخ الخطة فقط.

## بيانات الخطة

| الحقل | القيمة |
| --- | --- |
| Plan ID | `PLAN-CARPETS-FUNCTIONAL-REMEDIATION` |
| الإصدار | `1.0.0` |
| الحالة | `DRAFT` |
| مالك الخطة | Product Owner + Flutter Tech Lead (مطلوب تعيين أسماء) |
| تاريخ الإنشاء/التحديث | 2026-12-27 |
| البيان المنظم | `execution-plan.json` |
| مصادر الحقيقة | `docs/functional_audit_2026-12-27/functional_audit_report.md`, `docs/features.md`, كود `lib/`, `pubspec.yaml`, `test/` |

## 1. الملخص والنتيجة المستهدفة

- **المشكلة/الحاجة:** كشف التدقيق الوظيفي الثابت (2026-12-27) أن التطبيق غير جاهز وظيفيًا للنطاق المعلن: غياب حماية الدخول، خلل استعادة النسخ الاحتياطي، تعارض بيانات مشتريات UI/DB، فجوات CRUD وتدفقات مالية/إشعارات/تقارير، وإعدادات غير مطبقة فعليًا. المرجع: `docs/functional_audit_2026-12-27/functional_audit_report.md` (FND-001..FND-015).
- **النتيجة النهائية القابلة للتحقق:** إصدار MVP وظيفي محلي (offline-first) يغطي تدفقات المشرف الميداني المعلنة الأساسية بأمان بيانات أساسي: دخول مقفل، CRUD أساسي للكيانات المحورية، تنفيذ مهام مسجد، مشتريات متسقة مع schema، نسخ/استعادة آمنة، إعدادات فعالة، إشعارات مولدة، وتقارير/مخرجات محددة النطاق أو مستبعدة بقرار رسمي.
- **مؤشرات النجاح:**
  - إغلاق FND-001..FND-007 وFND-010 إما بالتنفيذ والتحقق أو بقرار استبعاد/تأجيل معتمد.
  - نجاح سيناريوهات SCN-001..SCN-043 الحرجة على جهاز Android فعلي/محاكي مع أدلة.
  - `flutter analyze` بدون أخطاء، واختبارات وحدة/ويدجت/تكامل للسيناريوهات الحرجة.
  - لا يوجد مسار UI يكتب قيمة شراء تخالف قيد DB.
  - استعادة النسخ الاحتياطي تتم عبر ملف يختاره المستخدم مع تأكيد ونسخة أمان.

## 2. النطاق

### داخل النطاق

- دراسة مستوى الكود الحالية (architecture, data model, DI, routing, state, UI flows, tests).
- معالجة نتائج التدقيق FND-001..FND-015.
- توحيد سلوك البيانات/النموذج/الواجهة للميزات الموجودة جزئيًا.
- إضافة تدفقات UI الناقصة للقدرات ذات طبقة domain/data موجودة حيث يثبت أنها ضمن MVP.
- إضافة اختبارات، توثيق تشغيل، وتحسين قابلية التتبع.

### خارج النطاق

- بناء backend/مزامنة سحابية/تعدد مستخدمين.
- إعادة كتابة كاملة للبنية بدون حاجة مثبتة.
- دعم iOS/ويب/سطح مكتب ما لم يطلب.
- تحسينات تصميمية غير مرتبطة بوظيفة/قابلية استخدام حرجة.

### القيود والافتراضات

| ID | النوع | الوصف | المصدر/السبب | الأثر إذا لم يصح |
| --- | --- | --- | --- | --- |
| C-001 | Constraint | التطبيق Flutter محلي offline-first ويستخدم SQLite/SharedPreferences. | `pubspec.yaml`, `lib/main.dart`, `lib/core/database/sqlite_service.dart` | أي حل يعتمد شبكة/خادم سيكون خارج الواقع الحالي. |
| C-002 | Constraint | لا يوجد دليل تشغيل/اختبار حالي؛ الخطة تعتمد أولاً على دليل ثابت. | Audit EV-001..EV-030 | بعض السلوكيات قد تختلف وقت التشغيل ويجب حجز موجة تحقق. |
| C-003 | Constraint | تغييرات schema يجب أن تراعي DB version 13 والترحيل. | `sqlite_service.dart` (`_version = 13`) | خطر فقدان بيانات المستخدم المحلي. |
| C-004 | Constraint | لا تعدل ملفات مولدة/غير مرتبطة بدون حاجة. | سياسة العمل الآمن | تقليل الانحدار. |
| A-001 | Assumption | المالك المستهدف MVP هو مشرف ميداني واحد على جهاز واحد. | README/features/UI | قرارات الصلاحيات/RBAC قد تتغير. |
| A-002 | Assumption | الأولوية للأمان الوظيفي وسلامة البيانات قبل الميزات التجميلية. | FND-001/002/003 | قد يؤجل ميزات تقارير/مشاركة متقدمة. |
| A-003 | Assumption | الطبقات domain/data الموجودة قابلة لإعادة الاستخدام جزئيًا. | `lib/features/*/domain`, `data` | قد تتطلب إعادة تصميم إذا وُجد خلل عقدي وقت التنفيذ. |

## 3. سجل المصادر

| Source ID | النوع | الاسم/المسار/الإصدار | الأجزاء المراجعة | السلطة | حدود الفحص |
| --- | --- | --- | --- | --- | --- |
| SRC-001 | Audit report | `docs/functional_audit_2026-12-27/functional_audit_report.md` | الأقسام 1-18، FND/FR/SCN/EV/DEC | Derived/Authoritative for gaps | مبني على مراجعة ثابتة فقط. |
| SRC-002 | Product spec | `docs/features.md` | ميزات 00-13 والنطاق/الشاشات | Authoritative for intended scope | قد يحتوي تعارضات (عملة/حالات/لغة). |
| SRC-003 | Code | `lib/main.dart`, `lib/app.dart`, `lib/init_dependencies.dart` | bootstrapping, DI, app shell | Authoritative for actual behavior | لم يُشغل. |
| SRC-004 | Code | `lib/core/database/sqlite_service.dart`, `lib/core/tables/*`, `lib/core/enums/*` | schema, constraints, enums | Authoritative for data model | لم تُختبر migrations فعليًا. |
| SRC-005 | Code | `lib/features/*/presentation/pages/*`, `cubit/*` | UI flows, state usage | Authoritative for user-visible flow | فحص ثابت لعينة كاملة للصفحات النشطة. |
| SRC-006 | Code | `lib/features/*/domain/*`, `lib/features/*/data/*` | usecases/repos/datasources | Authoritative for available contracts | لم تُختبر. |
| SRC-007 | Tests | `test/` | الاختبارين الموجودين | Authoritative for current verification | غير مُشغلين. |
| SRC-008 | Config | `pubspec.yaml` | dependencies/platform | Authoritative for available libs | لا يثبت التكامل. |

## 4. الوضع الحالي والفجوات (دراسة على مستوى الكود)

| Baseline/Gap ID | الملاحظة أو الفجوة | الدليل | الأثر | المتطلبات المتأثرة |
| --- | --- | --- | --- | --- |
| BL-001 | نقطة الدخول تهيئ Widgets/Prefs/DI/SQLite ثم تفتح `CarpetsApp` مباشرة بدون بوابة مصادقة. | `lib/main.dart`, `lib/app.dart` | لا حماية دخول. | REQ-001, REQ-002 |
| BL-002 | `MaterialApp` يثبت `themeMode: ThemeMode.light` و`locale: AppLocale.defaultLocale` وعنوان ثابت. | `lib/app.dart` | إعدادات الثيم/اللغة لا تنعكس. | REQ-017 |
| BL-003 | DI يسجل HR/Campaigns/Execution/Finances/Control فقط؛ وحدات أخرى معلقة. | `lib/init_dependencies.dart` | ميزات غير مسجلة لن تعمل حتى لو أضيفت. | REQ-010, REQ-012, REQ-020 |
| BL-004 | AppRouter معلق بالكامل؛ التنقل يتم بـMaterialPageRoute مباشر. | `lib/core/routing/app_router.dart`, صفحات dashboard/execution | صعوبة توحيد التنقل/حراسة المسارات. | REQ-003, REQ-019 |
| BL-005 | يوجد Dashboardان: `control/presentation/pages/dashboard_page.dart` و`execution/presentation/pages/dashboard_page.dart`; التطبيق يستخدم execution dashboard. | `lib/app.dart`, كلا الملفين | ازدواجية/ارتباك مصدر UI. | REQ-003, REQ-019 |
| BL-006 | MissionsPage تعرض/تبحث/تفلتر فقط؛ لا create/edit/delete/status change UI. لكن domain/data فيها usecases كاملة. | `lib/features/campaigns/presentation/pages/missions_page.dart`, `domain/usecases/*`, `domain/repositories/campaigns_repository.dart` | فجوة UI رغم وجود طبقة بيانات. | REQ-006, REQ-007 |
| BL-007 | Mosques page تدعم إضافة/عرض فقط؛ Resources page تعرض عمال/ناقلين وتضيف عامل فقط؛ تبويب متبرعين placeholder. | `lib/features/human_resources/presentation/pages/mosques_page.dart`, `resources_page.dart` | CRUD ناقص. | REQ-008, REQ-009, REQ-012 |
| BL-008 | Task details تدعم تغيير الحالة وتحديث الكميات المسلمة. Assign workers يعين عامل بقيم `assignedArea/earnedAmount = null`. | `execution/presentation/pages/task_details_page.dart`, `assign_workers_page.dart`, `execution_local_datasource_impl.dart` | تنفيذ جزئي؛ لا تسعير/إزالة/تحرير تخصيص. | REQ-010, REQ-011 |
| BL-009 | Media gallery تضيف وسائط عبر مسار/تعليق يدوي وتشتق حالة "معتمد/ملاحظة" من طول النص. | `execution/presentation/pages/media_gallery_page.dart` | توثيق ميداني غير فعلي ومضلل. | REQ-013 |
| BL-010 | Purchase form مواد عربية (`سجاد/عازل/غراء/أخرى`) وتخزن النص؛ DB CHECK يقبل `carpet, insulation, glue` فقط. | `lib/features/finances/presentation/pages/purchase_form_page.dart`, `lib/core/database/sqlite_service.dart` purchases CHECK | خطر فشل حفظ/تعارض بيانات. | REQ-014, REQ-015 |
| BL-011 | Settings تحفظ SharedPreferences فقط (currency/theme/notifications/autoLock). Restore يمرر مسار ثابت `local_backup.db`. Backup ينسخ DB إلى Documents. | `control/presentation/pages/settings_page.dart`, `settings_*`, `backup_*` | إعدادات غير فعالة + استعادة معطلة UX/أمان. | REQ-001, REQ-016, REQ-017, REQ-018 |
| BL-012 | Notifications datasource يقرأ/mark read/delete فقط؛ لا إنشاء/جدولة. UI زر sync يعيد التحميل. | `control/data/datasources/notifications_local_data_source_impl.dart`, `control/presentation/pages/notifications_page.dart` | لا إشعارات تلقائية. | REQ-019 |
| BL-013 | Statistics datasource يحسب delayed_tasks من `inProgress` ويجمع budget/expenses. Dashboard UI يحتوي قيم ثابتة/تسميات مضللة. | `control/data/datasources/statistics_local_data_source_impl.dart`, execution dashboard/missions page | مؤشرات مضللة. | REQ-003 |
| BL-014 | توجد usecases/domain/data للتكاليف/التبرعات/mission_donors/transactions لكن لا UI/تدفق واضح. | `campaigns/domain/usecases/*`, `finances/domain/usecases/*`, schema tables | فجوة ربط وظائف مالية. | REQ-012, REQ-020 |
| BL-015 | الاختبارات ملفان فقط وغير مشغلين. | `test/features/campaigns/...missions_page_test.dart`, `test/features/control/...dashboard_cubit_test.dart` | لا شبكة أمان. | REQ-021 |
| BL-016 | README قالب Flutter افتراضي. | `README.md` | ضعف تشغيل/تسليم. | REQ-022 |

## 5. سجل المتطلبات

| Requirement ID | النص الأصلي/المقتطف | الصياغة الذرية | النوع | الأولوية | النطاق/الحالة | المصدر | المهام | معايير القبول |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| REQ-001 | "كلمة المرور معرفة مسبقًا + تغيير كلمة المرور" (ميزة 00) | توفير حماية دخول بكلمة مرور/PIN مع إمكانية تعيين/تغيير كلمة مرور محليًا. | FUNCTIONAL/SECURITY | Must | IN_SCOPE | SRC-001 FND-001, SRC-002 | P1-01,P1-02,P5-01 | AC-001,AC-002 |
| REQ-002 | "تفعيل قفل تلقائي للتطبيق بعد فترة خمول" | قفل التطبيق تلقائيًا بعد مدة خمول قابلة للضبط. | FUNCTIONAL | Must | IN_SCOPE | SRC-001, SRC-002 | P1-02,P2-03,P5-01 | AC-003 |
| REQ-003 | لوحة تحكم تعرض مؤشرات وإحصائيات | عرض مؤشرات Dashboard من بيانات حقيقية مع تعريف واضح للحالات. | FUNCTIONAL | Must | IN_SCOPE | SRC-001 FND-009/014, SRC-002 | P3-01,P5-02 | AC-010,AC-011 |
| REQ-004 | تصدير/استيراد ملف قاعدة البيانات | تمكين نسخ احتياطي واستعادة آمنة لقاعدة البيانات. | DATA/OPS | Must | IN_SCOPE | SRC-001 FND-002/006, SRC-002 | P1-03,P1-04,P5-01 | AC-004,AC-005,AC-006 |
| REQ-005 | تسجيل مشتريات للمهمة | حفظ/تعديل/حذف/عرض المشتريات للمهمة بدون تعارض schema. | FUNCTIONAL/DATA | Must | IN_SCOPE | SRC-001 FND-003, SRC-002 | P2-01,P2-02,P5-02 | AC-007,AC-008 |
| REQ-006 | CRUD المهام الرئيسية (حملات التفريش) | تمكين إنشاء/تعديل/حذف/عرض/تغيير حالة الحملات من UI. | FUNCTIONAL | Must | IN_SCOPE | SRC-001 FND-004, SRC-002 | P3-02,P3-03,P5-02 | AC-012,AC-013 |
| REQ-007 | ربط حملة بفاعل خير/ميزانية/حالة | دعم حقول وواجهة ربط الحملة ببياناتها المالية/الجهة/الحالة. | FUNCTIONAL | Should | IN_SCOPE (MVP subset) | SRC-001, SRC-002, SRC-006 | P3-02,P3-04 | AC-014 |
| REQ-008 | إدارة المساجد CRUD | تمكين عرض/إضافة/تعديل/حذف المساجد. | FUNCTIONAL | Must | IN_SCOPE | SRC-001, SRC-002 | P3-05,P5-02 | AC-015 |
| REQ-009 | إدارة العمال والناقلين CRUD | تمكين إدارة العمال والناقلين من الواجهة. | FUNCTIONAL | Must | IN_SCOPE | SRC-001, SRC-002 | P3-06,P5-02 | AC-016 |
| REQ-010 | تعيين عمال للمهمة وتسجيل الأجر/السلف | تمكين تعيين/إزالة العامل وتسجيل المساحة/الأجر والدفعات المرتبطة. | FUNCTIONAL | Should | IN_SCOPE (MVP subset) | SRC-001 FND-004/010, SRC-002 | P3-07,P4-02,P5-02 | AC-017,AC-018 |
| REQ-011 | متابعة مهام المساجد وتحديث حالتها وكمياتها | الإبقاء على تدفق حالة المهمة والكميات مع تحقق واتساق. | FUNCTIONAL | Must | IN_SCOPE | SRC-001, SRC-005 | P3-08,P5-02 | AC-019 |
| REQ-012 | إدارة التبرعات/التكاليف/المعاملات المالية | ربط التبرعات وتقدير التكاليف والمعاملات بواجهات قابلة للاستخدام أو استبعاد MVP موثق. | FUNCTIONAL | Should | IN_SCOPE_DECISION_REQUIRED | SRC-001 FND-010, SRC-002, SRC-006 | P0-02,P4-01,P4-02,P4-03 | AC-020,AC-021 |
| REQ-013 | توثيق صور/فيديو قبل وبعد | توفير التقاط/اختيار وسائط وحفظها وعرضها بشكل فعلي. | FUNCTIONAL | Should | IN_SCOPE (MVP subset) | SRC-001 FND-008, SRC-002 | P4-04,P5-03 | AC-022 |
| REQ-014 | توحيد نموذج مادة الشراء | توحيد قيمة material type بين UI/domain/DB. | DATA | Must | IN_SCOPE | SRC-001 FND-003 | P2-01 | AC-007 |
| REQ-015 | سلامة قيود البيانات المحلية | الحفاظ على قيود SQLite والترحيل الآمن عند تغييرات schema. | DATA | Must | IN_SCOPE | SRC-004 | P2-01,P1-04,P6-01 | AC-008,AC-009 |
| REQ-016 | النسخ الاحتياطي يجب أن يكون قابلاً للنقل | تمكين مشاركة/حفظ ملف النسخة الاحتياطية خارج مسار التطبيق. | FUNCTIONAL/OPS | Must | IN_SCOPE | SRC-001 FND-006 | P1-03,P5-01 | AC-005 |
| REQ-017 | إعدادات اللغة/الثيم/العملة يجب أن تنعكس | تطبيق الإعدادات المدعومة فعليًا أو تقييدها بوضوح. | FUNCTIONAL | Should | IN_SCOPE | SRC-001 FND-005/013, SRC-005 | P2-03,P3-01 | AC-023 |
| REQ-018 | إعدادات الإشعارات/القفل يجب أن يكون لها أثر | ربط toggles بسلوك فعلي أو إخفاؤها مع قرار. | FUNCTIONAL | Must | IN_SCOPE | SRC-001 FND-005 | P1-02,P4-05 | AC-003,AC-024 |
| REQ-019 | إشعارات تأخر/عدم سداد/متابعة | توليد إشعارات داخل التطبيق وفق قواعد محددة. | FUNCTIONAL | Should | IN_SCOPE (MVP rules) | SRC-001 FND-007, SRC-002 | P4-05,P5-03 | AC-025 |
| REQ-020 | تقارير PDF/Excel/مشاركة | توفير تقارير/مشاركة محددة النطاق أو تأجيل رسمي. | FUNCTIONAL | Could | DECISION_REQUIRED | SRC-001 FND-010, SRC-002 | P0-02,P4-06 | AC-026 |
| REQ-021 | ENABLER: تحقق آلي/تشغيلي للسيناريوهات الحرجة | إنشاء اختبارات وتنفيذ تحقق build/analyze/manual scenarios. | QUALITY | Must | IN_SCOPE | SRC-001 FND-011, SRC-007 | P5-01,P5-02,P5-03,P6-01 | AC-027,AC-028 |
| REQ-022 | ENABLER: توثيق تشغيل وتسليم | تحديث README/Runbook للحالة الفعلية وعمليات backup/restore. | DOCS | Should | IN_SCOPE | SRC-001 FND-012 | P6-02 | AC-029 |
| REQ-023 | ENABLER: قرارات منتج مفتوحة | حسم العملة، تعريف التأخير، حالات الحملة، نطاق التقارير/route planning. | PROCESS | Must | IN_SCOPE | SRC-001 DEC-001..006 | P0-02 | AC-030 |

## 6. القرارات والأسئلة المفتوحة

| ID | النوع | الوصف | البدائل/الأثر | المالك | الحالة | الأثر على الخطة |
| --- | --- | --- | --- | --- | --- | --- |
| DEC-001 | Decision | العملة الافتراضية وسياسة العرض (SAR مقابل YER أو لكل مهمة). | الإبقاء على SAR، التحويل لـYER، أو حقل عملة لكل مهمة. | Product Owner | OPEN | يؤثر على REQ-017/REQ-005/REQ-012 وواجهات العرض. |
| DEC-002 | Decision | نطاق اللغة: عربي فقط أم دعم إنجليزي فعلي. | عربي فقط (تبسيط) أو i18n كامل. | Product Owner | OPEN | يؤثر على REQ-017 وAppLocalizations. |
| DEC-003 | Decision | نموذج حالات المهمة الرئيسية المعتمد (7 enum الحالي مقابل 8 في docs). | مواءمة docs مع الكود أو العكس + migration. | Product Owner + Tech Lead | OPEN | يؤثر على REQ-006/REQ-011 ولوحة المؤشرات. |
| DEC-004 | Decision | تعريف "متأخر" في Dashboard. | حالة صريحة delayed + تاريخ مستهدف، أو اعتبار inProgress ليس متأخر. | Product Owner | OPEN | يؤثر على REQ-003 وstatistics datasource. |
| DEC-005 | Decision | نطاق MVP للتقارير/route planning/مشاركة واتساب/علامة مائية. | تنفيذ MVP جزئي، تأجيل رسمي، أو استبعاد. | Product Owner | OPEN | يؤثر على REQ-013/REQ-020 والجدول. |
| DEC-006 | Decision | سياسة استعادة النسخ: استبدال مباشر بعد تأكيد أم معاينة + نسخة أمان تلقائية. | استبدال مباشر/مع نسخة أمان. | Product Owner + Tech Lead | OPEN (recommend backup-before-restore) | يؤثر على REQ-004/AC-006. |
| Q-001 | Open Question | هل يوجد مصدر رسمي لكلمة المرور الافتراضية/آلية إعدادها أول مرة؟ | إعداد أول تشغيل أو ثابت build-time. | Product Owner | OPEN | يحجب AC-001 النهائي. |
| Q-002 | Open Question | هل `share_plus`/file picker مسموح بهما لإكمال backup/restore UX؟ | إضافة dependencies بسيطة. | Tech Lead | OPEN | يؤثر على تنفيذ REQ-016. |

## 7. حصر المتطلبات ومنع السقوط

| requirement_id | الحالة | السبب/القرار | المرجع |
| --- | --- | --- | --- |
| REQ-001 | IN_SCOPE | P0 أمني/وظيفي | FND-001 |
| REQ-002 | IN_SCOPE | P0 أمني/وظيفي | FND-001 |
| REQ-003 | IN_SCOPE | مؤشرات مضللة | FND-009/014 |
| REQ-004 | IN_SCOPE | سلامة بيانات | FND-002/006 |
| REQ-005 | IN_SCOPE | تعارض يمنع حفظ شراء | FND-003 |
| REQ-006 | IN_SCOPE | CRUD ناقص للحملات | FND-004 |
| REQ-007 | IN_SCOPE (MVP subset) | يحتاج قرار نطاق مالي/ربط donors | FND-004/010 |
| REQ-008 | IN_SCOPE | CRUD ناقص | FND-004 |
| REQ-009 | IN_SCOPE | CRUD ناقص | FND-004 |
| REQ-010 | IN_SCOPE (MVP subset) | جزء تنفيذي أساسي، الجزء المالي العميق يحتاج قرار | FND-004/010 |
| REQ-011 | IN_SCOPE | تدفق قائم لكنه غير محقق | BL-008 |
| REQ-012 | IN_SCOPE_DECISION_REQUIRED | طبقة data موجودة وUI مفقودة | FND-010, DEC-005 |
| REQ-013 | IN_SCOPE (MVP subset) | توثيق ميداني مطلوب لكن watermark/share متقدم قد يؤجل | FND-008, DEC-005 |
| REQ-014 | IN_SCOPE | تعارض schema/UI | FND-003 |
| REQ-015 | IN_SCOPE | سلامة بيانات محلية | BL-004/C-003 |
| REQ-016 | IN_SCOPE | backup غير قابل للنقل | FND-006 |
| REQ-017 | IN_SCOPE | إعدادات شكلية حالياً | FND-005/013 |
| REQ-018 | IN_SCOPE | toggles بلا أثر | FND-005 |
| REQ-019 | IN_SCOPE (MVP rules) | يحتاج قواعد توليد بسيطة | FND-007 |
| REQ-020 | DECISION_REQUIRED | لا UI/تنفيذ، يعتمد نطاق MVP | FND-010, DEC-005 |
| REQ-021 | IN_SCOPE | ENABLER تحقق | FND-011 |
| REQ-022 | IN_SCOPE | ENABLER توثيق | FND-012 |
| REQ-023 | IN_SCOPE | ENABLER قرارات | DEC-001..006 |

## 8. مصفوفة التتبع

| Requirement ID | المصدر | المخرج/الأثر | المرحلة/المهمة | AC IDs | حالة التغطية |
| --- | --- | --- | --- | --- | --- |
| REQ-001 | FND-001, features 00 | Auth gate + password setup/change | P1 / P1-01,P1-02 | AC-001,AC-002 | PLANNED |
| REQ-002 | FND-001 | Auto-lock lifecycle | P1,P2 / P1-02,P2-03 | AC-003 | PLANNED |
| REQ-003 | FND-009,014 | KPI corrections | P3 / P3-01 | AC-010,AC-011 | PLANNED |
| REQ-004 | FND-002,006 | Safe backup/restore | P1 / P1-03,P1-04 | AC-004,AC-005,AC-006 | PLANNED |
| REQ-005 | FND-003 | Purchase save/edit/list stable | P2 / P2-01,P2-02 | AC-007,AC-008 | PLANNED |
| REQ-006 | FND-004 | Mission CRUD UI | P3 / P3-02,P3-03 | AC-012,AC-013 | PLANNED |
| REQ-007 | FND-004/010 | Mission fields/donor linkage subset | P3,P4 / P3-02,P3-04,P4-01 | AC-014 | PLANNED |
| REQ-008 | FND-004 | Mosques CRUD | P3 / P3-05 | AC-015 | VERIFIED |
| REQ-009 | FND-004 | Workers/transporters CRUD | P3 / P3-06 | AC-016 | PLANNED |
| REQ-010 | FND-004/010 | Assignment + payment basics | P3,P4 / P3-07,P4-02 | AC-017,AC-018 | PLANNED |
| REQ-011 | BL-008 | Task status/quantities verified | P3,P5 / P3-08,P5-02 | AC-019 | PLANNED |
| REQ-012 | FND-010 | Finance/supporting flows or approved defer | P0,P4 / P0-02,P4-01,P4-02,P4-03 | AC-020,AC-021 | PARTIAL (decision) |
| REQ-013 | FND-008 | Media capture/gallery MVP | P4 / P4-04 | AC-022 | PLANNED |
| REQ-014 | FND-003 | Material type mapping | P2 / P2-01 | AC-007 | PLANNED |
| REQ-015 | BL-006/C-003 | Migration-safe constraints | P2,P1,P6 / P2-01,P1-04,P6-01 | AC-008,AC-009 | PLANNED |
| REQ-016 | FND-006 | Share/export backup | P1 / P1-03 | AC-005 | PLANNED |
| REQ-017 | FND-005/013 | Effective settings | P2,P3 / P2-03,P3-01 | AC-023 | PLANNED |
| REQ-018 | FND-005 | Effective toggles | P1,P4 / P1-02,P4-05 | AC-003,AC-024 | PLANNED |
| REQ-019 | FND-007 | Notification generation | P4 / P4-05 | AC-025 | PLANNED |
| REQ-020 | FND-010 | Reports scope/implementation | P0,P4 / P0-02,P4-06 | AC-026 | PARTIAL (decision) |
| REQ-021 | FND-011 | Tests/verification evidence | P5,P6 / P5-01..P5-03,P6-01 | AC-027,AC-028 | PLANNED |
| REQ-022 | FND-012 | README/runbook | P6 / P6-02 | AC-029 | PLANNED |
| REQ-023 | DEC-001..006 | Product decisions log | P0 / P0-02 | AC-030 | PLANNED |

## 9. هيكل المراحل

| Phase ID | الاسم | الهدف | المخرجات | البوابة/DoD | المتطلبات |
| --- | --- | --- | --- | --- | --- |
| P0 | Code-Level Baseline & Product Decisions | تثبيت فهم الكود الحالي وتجميد قرارات MVP المفتوحة قبل التنفيذ. | Code baseline report, ADRs/decision log, confirmed MVP scope. | PG0-PG3 pass for scoped MVP; decisions for DEC-001..006 recorded. | REQ-012,REQ-020,REQ-023 + all |
| P1 | Data Safety & Access Control | معالجة P0: قفل الدخول واستعادة/نسخ احتياطي آمن. | Auth gate, backup/restore UX آمن, backup-before-restore. | AC-001..AC-006 verified. | REQ-001,REQ-002,REQ-004,REQ-016,REQ-018,REQ-015 |
| P2 | Data Model & Settings Consistency | توحيد تعارضات schema/UI وتفعيل الإعدادات المدعومة. | Purchase material mapping+migration, settings applied to app behavior. | AC-007..AC-009,AC-023,AC-024 verified. | REQ-005,REQ-014,REQ-015,REQ-017,REQ-018,REQ-002 |
| P3 | Core CRUD & Execution Flows | إكمال تدفقات UI الناقصة للكيانات الأساسية. | Mission/mosque/worker/transporter CRUD, task flow fixes, KPI fixes. | AC-010..AC-019 verified. | REQ-003,REQ-006,REQ-007,REQ-008,REQ-009,REQ-010,REQ-011 |
| P4 | Supporting Finance/Media/Notifications/Reports | ربط القدرات الداعمة أو تنفيذ MVP subset حسب القرار. | Donors/cost estimates/transactions/media capture/notifications/reports subset. | AC-020..AC-026 verified or formally deferred. | REQ-007,REQ-010,REQ-012,REQ-013,REQ-019,REQ-020 |
| P5 | Verification & Hardening | اختبار آلي وتشغيلي على جهاز/محاكي وسيناريوهات حرجة. | Test suite, analyze/test runs, manual scenario evidence. | AC-027,AC-028 verified. | REQ-021 (+all implemented) |
| P6 | Documentation & Release Readiness | توثيق التشغيل والتسليم وتقرير الإغلاق. | README/runbook, migration notes, release checklist. | AC-029 verified; readiness report complete. | REQ-022,REQ-015,REQ-021 |

## 10. بطاقات المهام

### P0 - Code-Level Baseline & Product Decisions

#### P0-01 — Code baseline inventory and architecture map

| الحقل | القيمة |
| --- | --- |
| المعرف | `P0-01` |
| المرحلة | `P0` |
| الأولوية | Must |
| الحالة | DONE |
| المالك | Tech Lead / Flutter Engineer |
| المدة/الحجم | M (0.5-1 day) |
| المتطلبات | REQ-023 (enabler context for all) |

- **المشكلة/الفجوة:** توجد ازدواجية وتنقل معلق وطبقات domain/data غير مربوطة بالكامل؛ التنفيذ بدون خريطة سيكسر تدفقات قائمة.
- **الهدف:** إنتاج خريطة كود معتمدة (modules, routes, DI, schema, screens, state owners, dead code).
- **النطاق المشمول:** `lib/main.dart`, `app.dart`, `init_dependencies.dart`, `core/routing/*`, `core/database/*`, all feature `*/{data,domain,presentation}` inventories, `test/`.
- **النطاق المستبعد:** أي تعديل سلوكي.
- **الملفات/المكونات المحتملة:** `docs/plans/functional_remediation_2026-12-27/code-baseline.md` (جديد).
- **التبعيات:** لا يوجد.
- **المدخلات:** SRC-001..SRC-008.
- **المخرجات:** جدول ملكية الملفات/الشاشات/المستودعات/الجداول، قائمة dead/duplicate paths، قائمة مخاطر migration.
- **خطوات التنفيذ المقترحة:**
  1. حصر الشاشات الفعلية مقابل المعلنة (`docs/features.md`, `docs/screens*`).
  2. رسم خريطة DI->Cubit/UseCase->Repository->Datasource->Table.
  3. توثيق المسارات الميتة (router المعلق، dashboard المكرر، وحدات معلقة).
  4. تحديد مناطق عالية الخطورة (backup/restore, SQLite migrations, purchases schema).
- **معايير القبول:**
  - AC-030A: وثيقة baseline تذكر كل feature module وحالته (active/partial/dead) مع مسارات ملفات.
  - AC-030B: كل FND-001..015 مربوط بملف/مكون كود مسؤول.
- **التحقق والأدلة:** مراجعة peer tech lead؛ artifact `code-baseline.md`.
- **المخاطر:** فقدان تفاصيل runtime؛ تخفيف بتسجيل Unknowns.
- **نقطة الاستعادة:** لا تغيير كود.

#### P0-02 — Product decisions and MVP scope freeze

| الحقل | القيمة |
| --- | --- |
| المعرف | `P0-02` |
| المرحلة | `P0` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Product Owner + Tech Lead |
| المدة/الحجم | S-M |
| المتطلبات | REQ-012,REQ-020,REQ-023 |

- **المشكلة/الفجوة:** قرارات مفتوحة تمنع إغلاق تصميم functional flows (عملة، حالات، delayed، تقارير، restore policy).
- **الهدف:** إصدار سجل قرارات MVP ملزم للتنفيذ.
- **النطاق المشمول:** DEC-001..DEC-006, Q-001..Q-002.
- **النطاق المستبعد:** تنفيذ كود.
- **الملفات/المكونات المحتملة:** `docs/plans/functional_remediation_2026-12-27/decisions.md`.
- **التبعيات:** P0-01.
- **المخرجات:** Decision log مع status APPROVED/DEFERRED.
- **معايير القبول:**
  - AC-030: كل DEC-001..006 له حالة ومالك وتاريخ وأثر.
- **التحقق:** توقيع Product Owner.
- **المخاطر:** تأخر القرار يوقف P4 جزئيًا؛ يمكن بدء P1/P2/P3 المستقل.

### P1 - Data Safety & Access Control

#### P1-01 — App lock data model and first-run password setup

| الحقل | القيمة |
| --- | --- |
| المعرف | `P1-01` |
| المرحلة | `P1` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-001 |

- **المشكلة/الفجوة:** توجد مفاتيح prefs فقط (`app_password`, `is_app_locked`, `auto_lock_duration`) بلا تدفق إعداد/تحقق.
- **الهدف:** تصميم/تنفيذ مخزن كلمة مرور محلي آمن نسبياً للإعداد offline (hash + salt أو على الأقل عدم تخزين cleartext)، مع تدفق إعداد أول تشغيل.
- **النطاق المشمول:** `core/constants/app_prefs.dart`, `core/utils/prefs_service.dart` أو خدمة auth محلية جديدة، شاشة إعداد/تغيير كلمة المرور.
- **النطاق المستبعد:** مصادقة سحابية/مستخدمين متعددين.
- **الملفات/المكونات المحتملة:** `lib/features/control` أو module صغير `lib/features/auth/` (قرار تصميم)، `lib/core/utils/*`.
- **التبعيات:** P0-01, P0-02 (Q-001).
- **المخرجات:** خدمة AuthLocal + UI setup/change password.
- **معايير القبول:**
  - AC-001: عند عدم وجود كلمة مرور، يُطلب إعدادها قبل الدخول للـDashboard.
  - AC-002: تغيير كلمة المرور يتطلب التحقق من الحالية ويحفظ الجديدة.
- **التحقق:** Widget/integration test + manual.
- **المخاطر:** تخزين cleartext؛ يجب منع ذلك.
- **نقطة الاستعادة:** feature flag/local fallback.

#### P1-02 — Lock screen and app lifecycle auto-lock

| الحقل | القيمة |
| --- | --- |
| المعرف | `P1-02` |
| المرحلة | `P1` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-001,REQ-002,REQ-018 |

- **المشكلة/الفجوة:** لا يوجد lock screen/enforcement.
- **الهدف:** إضافة شاشة قفل وفرضها عند الإقلاع وبعد الخمول حسب الإعداد.
- **النطاق المشمول:** `app.dart`/shell, lifecycle observer, settings auto-lock toggle, route guard.
- **النطاق المستبعد:** Biometric.
- **الملفات/المكونات المحتملة:** `lib/app.dart`, `lib/features/control/presentation/pages/settings_page.dart`, صفحة lock جديدة.
- **التبعيات:** P1-01.
- **المخرجات:** Lock gate يعمل.
- **معايير القبول:**
  - AC-001: فتح التطبيق يعرض شاشة القفل عند تفعيل الحماية.
  - AC-003: بعد مهلة الخمول المحددة يعود القفل.
- **التحقق:** manual device test + widget test.
- **المخاطر:** حجب المستخدم بسبب نسيان كلمة المرور؛ يتطلب قرار reset آمن (موثق).

#### P1-03 — Backup export/share UX

| الحقل | القيمة |
| --- | --- |
| المعرف | `P1-03` |
| المرحلة | `P1` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-004,REQ-016 |

- **المشكلة/الفجوة:** backup ينسخ DB إلى Documents ويعرض مسار فقط.
- **الهدف:** إنشاء نسخة احتياطية ثم تمكين حفظ/مشاركة الملف.
- **النطاق المشمول:** `backup_local_data_source_impl.dart`, `settings_page.dart`, usecase/repo contract إذا لزم.
- **النطاق المستبعد:** نسخ سحابي.
- **الملفات/المكونات المحتملة:** `lib/features/control/data/datasources/backup_local_data_source_impl.dart`, `lib/features/control/presentation/pages/settings_page.dart`, `pubspec.yaml` (إذا أضيف file picker/share).
- **التبعيات:** P0-02 (Q-002).
- **المخرجات:** زر نسخ احتياطي ينتج ملفًا ويمكن مشاركته.
- **معايير القبول:**
  - AC-004: النسخ الاحتياطي ينشئ ملف DB صالح باسم زمني.
  - AC-005: يمكن للمستخدم مشاركة/حفظ الملف الناتج.
- **التحقق:** manual Android test + integration test مع filesystem mock.
- **المخاطر:** صلاحيات التخزين على Android.

#### P1-04 — Safe restore flow with file picker and safety backup

| الحقل | القيمة |
| --- | --- |
| المعرف | `P1-04` |
| المرحلة | `P1` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-004,REQ-015 |

- **المشكلة/الفجوة:** restore يستخدم مسار ثابت `local_backup.db` بدون اختيار ملف/تأكيد.
- **الهدف:** استعادة من ملف يختاره المستخدم مع تحقق وتأكيد ونسخة أمان قبل الاستبدال.
- **النطاق المشمول:** `settings_page.dart`, `settings_cubit.dart`, `backup_local_data_source_impl.dart`.
- **النطاق المستبعد:** دمج بيانات ذكي.
- **التبعيات:** P1-03, P0-02 (DEC-006).
- **المخرجات:** restore flow آمن.
- **معايير القبول:**
  - AC-006: المستخدم يختار ملف `.db` صالح وتتم الاستعادة بعد تأكيد صريح.
  - AC-009: قبل الاستبدال تُنشأ نسخة أمان تلقائية أو يُمنع الاستبدال عند الفشل.
  - AC-006B: ملف غير صالح/غير موجود لا يفسد القاعدة الحالية ويعرض خطأ مفهوم.
- **التحقق:** manual + integration test.
- **المخاطر:** إفساد DB؛ تخفيف بنسخة أمان وtransactional file swap.

### P2 - Data Model & Settings Consistency

#### P2-01 — Purchase material type contract alignment and migration

| الحقل | القيمة |
| --- | --- |
| المعرف | `P2-01` |
| المرحلة | `P2` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-005,REQ-014,REQ-015 |

- **المشكلة/الفجوة:** UI ترسل قيم عربية بينما DB CHECK يقبل `carpet, insulation, glue`.
- **الهدف:** توحيد العقد عبر enum/map واحد.
- **النطاق المشمول:** `purchase_form_page.dart`, `purchases_list_page.dart`, `finances` models/entities/usecases، `sqlite_service.dart` migration إذا تغيّر القيد.
- **النطاق المستبعد:** إعادة تصميم وحدة المشتريات كاملة.
- **الملفات/المكونات المحتملة:** `lib/core/enums/` (enum جديد إن لزم), `lib/features/finances/*`, `lib/core/database/sqlite_service.dart`.
- **التبعيات:** P0-01.
- **المخرجات:** mapping ثابت (code <-> label) + migration strategy.
- **معايير القبول:**
  - AC-007: حفظ شراء لكل مادة معروضة ينجح.
  - AC-008: البيانات القديمة/الجديدة readable بعد الترحيل.
- **التحقق:** unit test mapping + integration DB test.
- **المخاطر:** بيانات موجودة بقيم عربية؛ يلزم migration/normalization.

#### P2-02 — Purchases UX consistency and summary recalculation

| الحقل | القيمة |
| --- | --- |
| المعرف | `P2-02` |
| المرحلة | `P2` |
| الأولوية | Should |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | S-M |
| المتطلبات | REQ-005 |

- **المشكلة/الفجوة:** الملخص يعتمد بيانات قد تكون ناقصة، والعملة/الوحدات غير متسقة.
- **الهدف:** جعل شاشة المشتريات تعرض بيانات صحيحة بعد CRUD.
- **النطاق المشمول:** `purchases_list_page.dart`, `purchase_form_page.dart`, `financial_summary_cubit.dart`.
- **التبعيات:** P2-01, P0-02 (DEC-001).
- **المخرجات:** تحديث ملخص بعد add/update/delete، عرض وحدة/عملة متسقة.
- **معايير القبول:**
  - AC-008: إضافة/تعديل/حذف شراء ينعكس على القائمة والملخص بدون إعادة تشغيل.
- **التحقق:** widget test.

#### P2-03 — Settings model/application wiring

| الحقل | القيمة |
| --- | --- |
| المعرف | `P2-03` |
| المرحلة | `P2` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-017,REQ-018,REQ-002 |

- **المشكلة/الفجوة:** الإعدادات تحفظ لكن `MaterialApp` ثابت.
- **الهدف:** تطبيق الإعدادات المدعومة فعليًا (theme، وإما اللغة أو قفلها بقرار، العملة، إشعارات، auto-lock).
- **النطاق المشمول:** `app.dart`, `settings_cubit`, `settings_page`, `main.dart/bootstrap`.
- **التبعيات:** P0-02 (DEC-001,DEC-002), P1-02.
- **المخرجات:** Settings تؤثر فعليًا.
- **معايير القبول:**
  - AC-023: تغيير theme ينعكس فورًا/بعد إعادة الفتح حسب التصميم.
  - AC-024: toggles الإشعارات/القفل لها سلوك فعلي أو تُخفى.
- **التحقق:** widget tests + manual.

### P3 - Core CRUD & Execution Flows

#### P3-01 — Dashboard KPI correctness and duplicate screen consolidation

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-01` |
| المرحلة | `P3` |
| الأولوية | Must |
| الحالة | DONE |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-003,REQ-017 |

- **المشكلة/الفجوة:** dashboard مكرر، قيم ثابتة، delayed_tasks محسوبة من inProgress.
- **الهدف:** شاشة Dashboard واحدة مع مؤشرات معرفة.
- **النطاق المشمول:** `execution/presentation/pages/dashboard_page.dart`, `control/presentation/pages/dashboard_page.dart`, `statistics_local_data_source_impl.dart`, `missions_page.dart` header cards.
- **التبعيات:** P0-01, P0-02 (DEC-004).
- **المخرجات:** KPI موحدة ومصدر واحد.
- **معايير القبول:**
  - AC-010: لا توجد قيم ثابتة مضللة في بطاقات النظرة العامة.
  - AC-011: تعريف delayed/pending/inProgress مطابق للقرار ويظهر بشكل صحيح.
- **التحقق:** اختبارات SQLite للإحصاءات، widget test لبطاقات KPIs، واختبار إحالة مدخل dashboard القديم إلى shell المعتمد؛ 12 اختبارًا مركزًا نجح.
- **الأدلة:** `E-CODE-007`, `E-TEST-009`; معايير `AC-010` و`AC-011` محققة.

#### P3-02 — Mission create/edit form and status workflow

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-02` |
| المرحلة | `P3` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | L |
| المتطلبات | REQ-006,REQ-007 |

- **المشكلة/الفجوة:** لا UI لإنشاء/تعديل/حذف/تغيير حالة حملة.
- **الهدف:** إكمال CRUD حملة أساسي.
- **النطاق المشمول:** `missions_page.dart`, حوار نموذج حملة جديد/تعديل، الحذف المنطقي، `MissionsCubit`, usecases موجودة، حالات سير العمل الثماني مع الحفاظ على `canceled` للتوافق.
- **التبعيات:** P0-02 (DEC-003), P3-01.
- **المخرجات:** نموذج حملة + تغيير حالة.
- **معايير القبول:**
  - AC-012: إنشاء حملة جديدة يظهر في القائمة ويُحفظ محليًا.
  - AC-013: تعديل/حذف/تغيير حالة حملة يعمل ويُحدث UI.
  - AC-109: الحالات الثماني تظهر وتُحفظ؛ تبقى السجلات القديمة بحالة `canceled` محفوظة.
- **التحقق:** widget/migration/SQLite integration tests؛ 8 اختبارات مركزة ناجحة.

#### P3-03 — Mission task creation flow

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-03` |
| المرحلة | `P3` |
| الأولوية | Must |
| الحالة | DONE |
| المالك | Flutter Engineer |
| المدة/الحجم | L |
| المتطلبات | REQ-006,REQ-011 |

- **المشكلة/الفجوة:** يمكن فتح مهام المهمة لكن لا إنشاء مهمة مسجد ضمن حملة.
- **الهدف:** تمكين إضافة/تعديل مهمة مسجد مرتبطة بالحملة والمسجد.
- **النطاق المشمول:** `mission_tasks_page.dart`, execution usecases/data source/repo, mosques selector.
- **التبعيات:** P3-02, P3-05.
- **المخرجات:** تدفق إنشاء/تعديل مهمة مرتبطة بحملة ومسجد، وتحديث الحالة والكميات مع التحقق.
- **معايير القبول:**
  - AC-019: إنشاء المهمة وتعديلها وتحديث حالتها وكمياتها يعمل، وترفض القيم الحدية غير الصالحة دون تغيير البيانات.
- **التحقق:** 9 اختبارات مركزة ناجحة؛ التفاصيل في [verification-log.md](verification-log.md#p3-03--2026-12-28).

#### P3-04 — Mission-donor linkage MVP

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-04` |
| المرحلة | `P3` |
| الأولوية | Should |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-007,REQ-012 |

- **المشكلة/الفجوة:** schema/usecases موجودة بدون UI.
- **الهدف:** ربط donors بالحملة بمساهمة بسيطة.
- **النطاق المشمول:** campaigns donors/mission_donors pages/dialogs.
- **التبعيات:** P0-02, P3-02.
- **المخرجات:** UI minimal لربط donor.
- **معايير القبول:**
  - AC-014: يمكن ربط فاعل خير بمهمة وعرض المبلغ.
- **التحقق:** widget test.

#### P3-05 — Mosques CRUD completion

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-05` |
| المرحلة | `P3` |
| الأولوية | Must |
| الحالة | DONE |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-008 |

- **المشكلة/الفجوة:** إضافة/عرض فقط.
- **الهدف:** إكمال تعديل/حذف مسجد مع تحقق.
- **النطاق المشمول:** `mosques_page.dart`, `MosquesCubit`, usecases/repo.
- **التبعيات:** P0-01.
- **المخرجات:** CRUD كامل للمساجد.
- **معايير القبول:**
  - AC-015: إضافة/تعديل/حذف مسجد ينعكس على القائمة والبحث.
- **التحقق:** اجتازت اختبارات الواجهة وCubit وقاعدة SQLite الإضافة/التعديل/الحذف/البحث؛ يرفض التخزين حذف مسجد له مهام مرتبطة ويحافظ على المهمة والمسجد.

#### P3-06 — Workers and transporters CRUD completion

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-06` |
| المرحلة | `P3` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-009 |

- **المشكلة/الفجوة:** لا تعديل/حذف عامل، لا إضافة/تعديل ناقل من UI.
- **الهدف:** إكمال CRUD للعمال والناقلين.
- **النطاق المشمول:** `resources_page.dart`, `add_worker_page.dart` (تعميم لنموذج worker/transporter أو صفحة ناقل), cubits/usecases.
- **التبعيات:** P0-01.
- **المخرجات:** CRUD للعمال/الناقلين.
- **معايير القبول:**
  - AC-016: المستخدم يستطيع إضافة/تعديل/حذف عامل وناقل.
- **التحقق:** widget tests.

#### P3-07 — Task worker assignment management

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-07` |
| المرحلة | `P3` |
| الأولوية | Should |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-010 |

- **المشكلة/الفجوة:** التعيين يرسل null للمساحة/الأجر ولا يوجد إزالة/تعديل.
- **الهدف:** جعل التعيين قابلًا للإدارة.
- **النطاق المشمول:** `assign_workers_page.dart`, `task_details_page.dart`, `task_workers_cubit`, execution datasource.
- **التبعيات:** P3-06, P3-03.
- **المخرجات:** assign/edit/remove worker assignment.
- **معايير القبول:**
  - AC-017: يمكن تعيين عامل بمساحة/أجر (أو تركهما اختياريًا حسب القرار) وعرضه.
  - AC-017B: لا يمكن تكرار نفس العامل لنفس المهمة بدون رسالة واضحة.
- **التحقق:** integration test.

#### P3-08 — Task status/quantity validation hardening

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-08` |
| المرحلة | `P3` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | S-M |
| المتطلبات | REQ-011,REQ-015 |

- **المشكلة/الفجوة:** تحديث الحالة/الكميات موجود لكن بلا تحقق واضح للحدود.
- **الهدف:** منع كميات سالبة/تجاوز غير منطقي حسب القرار وتحسين رسائل الأخطاء.
- **النطاق المشمول:** `task_details_page.dart`, execution cubit/usecase, validators.
- **التبعيات:** P3-03.
- **المخرجات:** قواعد تحقق وtests.
- **معايير القبول:**
  - AC-019: تغيير الحالة وتحديث الكميات يعمل ويحترم قواعد التحقق.
- **التحقق:** unit/widget tests.

### P4 - Supporting Finance/Media/Notifications/Reports

#### P4-01 — Donors management and mission linkage UI

| الحقل | القيمة |
| --- | --- |
| المعرف | `P4-01` |
| المرحلة | `P4` |
| الأولوية | Should |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-012,REQ-007 |

- **المشكلة/الفجوة:** donors/mission_donors طبقة بيانات موجودة، UI placeholder.
- **الهدف:** إدارة متبرعين وربطهم بالحملات.
- **النطاق المشمول:** resources/campaigns UI + donors usecases.
- **التبعيات:** P0-02, P3-02.
- **المخرجات:** شاشة/حوار donors + linkage.
- **معايير القبول:**
  - AC-020: إنشاء/تعديل/حذف متبرع وربطه بمهمة يعمل.
- **التحقق:** widget tests.

#### P4-02 — Worker/transporter transactions MVP

| الحقل | القيمة |
| --- | --- |
| المعرف | `P4-02` |
| المرحلة | `P4` |
| الأولوية | Should |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | L |
| المتطلبات | REQ-010,REQ-012 |

- **المشكلة/الفجوة:** توجد usecases/j tables للمعاملات بدون UI.
- **الهدف:** تسجيل دفعات/سلف أساسية وربطها بعامل/ناقل/مهمة.
- **النطاق المشمول:** finances transactions UI, cubits, existing usecases.
- **التبعيات:** P3-06, P3-02.
- **المخرجات:** سجل معاملات بسيط.
- **معايير القبول:**
  - AC-018: يمكن تسجيل معاملة عامل/ناقل وعرض رصيد/سجل أساسي.
- **التحقق:** integration tests.

#### P4-03 — Cost estimate MVP or explicit deferral

| الحقل | القيمة |
| --- | --- |
| المعرف | `P4-03` |
| المرحلة | `P4` |
| الأولوية | Could |
| الحالة | NOT_STARTED |
| المالك | Product Owner + Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-012,REQ-020 |

- **المشكلة/الفجوة:** cost estimate موجود في domain/data فقط.
- **الهدف:** تنفيذ شاشة تقدير تكلفة بسيطة أو تأجيل رسمي موثق.
- **النطاق المشمول:** campaigns cost estimate flow.
- **التبعيات:** P0-02.
- **المخرجات:** UI أو ADR deferral.
- **معايير القبول:**
  - AC-021: تقدير تكلفة يُنشأ/يُعرض لحملة أو يوجد قرار تأجيل معتمد.
- **التحقق:** demo + decision record.

#### P4-04 — Real media capture/picker flow

| الحقل | القيمة |
| --- | --- |
| المعرف | `P4-04` |
| المرحلة | `P4` |
| الأولوية | Should |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-013 |

- **المشكلة/الفجوة:** إضافة وسائط يدوية بمسار نصي، وحالة mock.
- **الهدف:** استخدام image_picker/camera/gallery وحفظ metadata صحيحة.
- **النطاق المشمول:** `media_gallery_page.dart`, media datasource/cubit/entity.
- **التبعيات:** P0-02, Android permissions check.
- **المخرجات:** التقاط/اختيار صورة/فيديو وعرضها.
- **معايير القبول:**
  - AC-022: يمكن إضافة وسائط من الكاميرا/المعرض وحذفها وعرضها.
- **التحقق:** manual device test.

#### P4-05 — Notification generation rules

| الحقل | القيمة |
| --- | --- |
| المعرف | `P4-05` |
| المرحلة | `P4` |
| الأولوية | Should |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-019,REQ-018 |

- **المشكلة/الفجوة:** لا توليد إشعارات.
- **الهدف:** توليد إشعارات داخل التطبيق بقواعد MVP (مهام متأخرة/غير مكتملة/مبالغ مستحقة حسب القرار).
- **النطاق المشمول:** notifications datasource/repo/usecases/cubit, triggers from tasks/purchases/transactions.
- **التبعيات:** P0-02 (DEC-004), P3-08, P4-02.
- **المخرجات:** notification generator service + dedupe.
- **معايير القبول:**
  - AC-025: عند تحقق قاعدة معرفة تظهر إشعار مرة واحدة ويمكن تعليمها مقروءة/حذفها.
- **التحقق:** unit tests + manual.

#### P4-06 — Reports MVP scope implementation/deferral

| الحقل | القيمة |
| --- | --- |
| المعرف | `P4-06` |
| المرحلة | `P4` |
| الأولوية | Could |
| الحالة | NOT_STARTED |
| المالك | Product Owner + Flutter Engineer |
| المدة/الحجم | L |
| المتطلبات | REQ-020 |

- **المشكلة/الفجوة:** deps موجودة ولا UI.
- **الهدف:** تنفيذ تقرير MVP واحد (PDF summary) أو تأجيل رسمي.
- **النطاق المشمول:** reports feature decision.
- **التبعيات:** P0-02 (DEC-005), P3/P4 data stability.
- **المخرجات:** PDF summary report or approved deferral.
- **معايير القبول:**
  - AC-026: تقرير MVP واحد قابل للتوليد والمشاركة أو قرار تأجيل موثق.
- **التحقق:** manual + artifact.

### P5 - Verification & Hardening

#### P5-01 — Security/data safety tests and manual scenarios

| الحقل | القيمة |
| --- | --- |
| المعرف | `P5-01` |
| المرحلة | `P5` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer / QA |
| المدة/الحجم | M |
| المتطلبات | REQ-001,REQ-002,REQ-004,REQ-021 |

- **المشكلة/الفجوة:** P0 fixes تحتاج تحقق.
- **الهدف:** إثبات سيناريوهات القفل والنسخ/الاستعادة.
- **النطاق المشمول:** auth/lock/backup/restore.
- **التبعيات:** P1-01..P1-04, P2-03.
- **المخرجات:** test files + manual checklist evidence.
- **معايير القبول:**
  - AC-027: اختبارات آلية تمر للمسارات الحرجة المنفذة.
  - AC-028: سيناريوهات SCN-001..006 و039..043 موثقة بنتيجة.
- **التحقق:** `flutter test` + manual run log.

#### P5-02 — CRUD/flow regression tests

| الحقل | القيمة |
| --- | --- |
| المعرف | `P5-02` |
| المرحلة | `P5` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Flutter Engineer / QA |
| المدة/الحجم | L |
| المتطلبات | REQ-003,REQ-005,REQ-006,REQ-008,REQ-009,REQ-010,REQ-011,REQ-021 |

- **المشكلة/الفجوة:** التدفقات الأساسية بلا تغطية.
- **الهدف:** تغطية CRUD والمشتريات والمهام.
- **النطاق المشمول:** missions/mosques/resources/tasks/purchases/dashboard.
- **التبعيات:** P2, P3.
- **المخرجات:** widget/integration tests.
- **معايير القبول:**
  - AC-027: تغطية سيناريوهات SCN-007..035 الأساسية.
- **التحقق:** test run + coverage notes.

#### P5-03 — Device verification for media/notifications/share

| الحقل | القيمة |
| --- | --- |
| المعرف | `P5-03` |
| المرحلة | `P5` |
| الأولوية | Should |
| الحالة | NOT_STARTED |
| المالك | QA / Flutter Engineer |
| المدة/الحجم | M |
| المتطلبات | REQ-013,REQ-019,REQ-016,REQ-021 |

- **المشكلة/الفجوة:** ميزات تعتمد جهاز/صلاحيات.
- **الهدف:** تحقق فعلي على Android.
- **النطاق المشمول:** camera/gallery, notifications, file share/open.
- **التبعيات:** P1-03, P4-04, P4-05.
- **المخرجات:** manual evidence log/screenshots.
- **معايير القبول:**
  - AC-028: دليل تشغيل فعلي للوسائط/الإشعارات/المشاركة.
- **التحقق:** manual device checklist.

### P6 - Documentation & Release Readiness

#### P6-01 — Static analysis and release checklist

| الحقل | القيمة |
| --- | --- |
| المعرف | `P6-01` |
| المرحلة | `P6` |
| الأولوية | Must |
| الحالة | NOT_STARTED |
| المالك | Tech Lead |
| المدة/الحجم | S |
| المتطلبات | REQ-015,REQ-021 |

- **المشكلة/الفجوة:** لا دليل build/analyze.
- **الهدف:** تشغيل analyze/test وتوثيق النتائج.
- **النطاق المشمول:** repo-wide.
- **التبعيات:** P5-01..P5-03.
- **المخرجات:** command log.
- **معايير القبول:**
  - AC-027: `flutter analyze` و`flutter test` يمران أو تُوثق العوائق البيئية بدقة.
- **التحقق:** command output.

#### P6-02 — README/runbook and migration notes

| الحقل | القيمة |
| --- | --- |
| المعرف | `P6-02` |
| المرحلة | `P6` |
| الأولوية | Should |
| الحالة | NOT_STARTED |
| المالك | Tech Lead |
| المدة/الحجم | S |
| المتطلبات | REQ-022 |

- **المشكلة/الفجوة:** README افتراضي.
- **الهدف:** توثيق التشغيل، البناء، النسخ الاحتياطي/الاستعادة، والقيود.
- **النطاق المشمول:** `README.md`, optional `docs/runbook.md`.
- **التبعيات:** P6-01.
- **المخرجات:** README محدث.
- **معايير القبول:**
  - AC-029: مطور جديد يستطيع تشغيل التطبيق وفهم التدفقات الأساسية والنسخ الاحتياطي.
- **التحقق:** review.

## 11. مصفوفة الاعتماديات

| Task ID | Depends On | Type | Reason / Unblock condition |
| --- | --- | --- | --- |
| P0-01 | - | - | baseline first |
| P0-02 | P0-01 | DISCOVERY | قرارات تحتاج فهم كود/تأثير |
| P1-01 | P0-01,P0-02 | APPROVAL/TECHNICAL | سياسة إعداد كلمة المرور |
| P1-02 | P1-01 | TECHNICAL | lock يعتمد auth service |
| P1-03 | P0-02 | APPROVAL | آلية share/save |
| P1-04 | P1-03,P0-02 | TECHNICAL/APPROVAL | restore يحتاج UX + قرار safety |
| P2-01 | P0-01 | DATA | mapping/migration |
| P2-02 | P2-01,P0-02 | TECHNICAL | يعتمد العقد الجديد والعملة |
| P2-03 | P0-02,P1-02 | TECHNICAL | تطبيق settings بما فيها auto-lock |
| P3-01 | P0-01,P0-02 | TECHNICAL | تعريف KPI |
| P3-02 | P0-02,P3-01 | TECHNICAL | نموذج حملة وحالات |
| P3-03 | P3-02,P3-05 | TECHNICAL | إنشاء مهمة مسجد يحتاج حملة ومسجد |
| P3-04 | P0-02,P3-02,P4-01? | SEQUENTIAL (soft) | يفضل بعد donors UI; يمكن تصميم مبكر |
| P3-05 | P0-01 | TECHNICAL | مستقل نسبياً |
| P3-06 | P0-01 | TECHNICAL | مستقل نسبياً |
| P3-07 | P3-06,P3-03 | TECHNICAL | DONE — إدارة تعيين/تعديل/إزالة وتكرار التخصيص |
| P3-08 | P3-03 | TECHNICAL | hardening بعد flow |
| P4-01 | P0-02,P3-02 | TECHNICAL | donors مرتبط بالحملات |
| P4-02 | P3-06,P3-02 | TECHNICAL | معاملات مرتبطة بكيانات |
| P4-03 | P0-02 | APPROVAL | تنفيذ/تأجيل |
| P4-04 | P0-02 | TECHNICAL | permissions/device flow |
| P4-05 | P0-02,P3-08,P4-02 | DATA/TECHNICAL | قواعد توليد |
| P4-06 | P0-02,P3-02,P2-02 | APPROVAL/TECHNICAL | نطاق التقرير وبيانات مستقرة |
| P5-01 | P1-01,P1-02,P1-03,P1-04,P2-03 | VERIFICATION | |
| P5-02 | P2-01,P2-02,P3-01,P3-02,P3-03,P3-05,P3-06,P3-07,P3-08 | VERIFICATION | |
| P5-03 | P1-03,P4-04,P4-05 | VERIFICATION | device features |
| P6-01 | P5-01,P5-02,P5-03 | VERIFICATION | |
| P6-02 | P6-01 | DOCS | |

## 12. المسار الحرج

المسار الحرج المقترح:

`P0-01 -> P0-02 -> P1-01 -> P1-02 -> P2-03 -> P3-02 -> P3-03 -> P3-07/P3-08 -> P5-02 -> P6-01`

ملاحظات:

- P1-03/P1-04 مسار حرج أمني موازٍ جزئيًا لكنه يلتقي في P5-01.
- P2-01 مستقل نسبيًا ويمكن أن يبدأ بعد P0-01.
- P4 عناصرها تعتمد قرارات المنتج وقد لا تكون كلها blocking لـMVP إذا تم defer رسمي.

## 13. استراتيجية التوازي وموجات التنفيذ

| Wave | Tasks | Condition to start | Parallelism note |
| --- | --- | --- | --- |
| W0 | P0-01 | الآن | تسلسلي. |
| W1 | P0-02 | بعد P0-01 | تسلسلي/ورشة قرار. |
| W2 | P1-01, P1-03, P2-01, P3-05, P3-06 | بعد W1 (P2-01 يمكن بعد P0-01) | متوازٍ مشروط: ملفات مختلفة غالبًا، لكن تجنب تعارض `pubspec.yaml`/shared settings. |
| W3 | P1-02, P1-04, P2-02 | بعد P1-01/P1-03/P2-01 | P1-02 تسلسلي مع P1-01؛ P1-04 بعد P1-03. |
| W4 | P2-03, P3-01, P3-02 | بعد W3 وقرارات DEC | P3-01 يمكن موازاة جزئية مع P2-03 إذا فصلت الملفات. |
| W5 | P3-03, P3-04, P4-01, P4-04 | بعد P3-02/P3-05 | موازٍ مشروط حسب ملكية الشاشات. |
| W6 | P3-07, P3-08, P4-02, P4-03, P4-05, P4-06 | بعد W5 | P4-05/P4-06 قد يتأخران بقرار. |
| W7 | P5-01, P5-02, P5-03 | بعد تنفيذ المسارات المعنية | P5-01/P5-02 متوازيان جزئيًا؛ P5-03 جهاز فعلي. |
| W8 | P6-01, P6-02 | بعد W7 | P6-02 بعد P6-01. |

## 14. المخاطر ونقاط التحقق

| Risk ID | الوصف | الاحتمال | الأثر | المؤشر المبكر | التخفيف | المالك | بوابة |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R-001 | فقدان بيانات عند restore/migration | Medium | High | أخطاء فتح DB/فقد سجلات | نسخة أمان قبل restore، migration script، اختبار على نسخة DB | Tech Lead | P1/P2/P6 |
| R-002 | تعارض schema مع بيانات قديمة للمشتريات | Medium | High | فشل insert/check | migration map للقيم العربية->الرموز | Tech Lead | P2-01 |
| R-003 | قرارات المنتج تؤخر P4 | High | Medium | DEC مفتوحة | بدء P1-P3 أولاً، defer رسمي | Product Owner | P0 |
| R-004 | ازدواجية dashboards/routes تسبب regressions | Medium | Medium | شاشات غير مت reachable | توحيد shell واحد واختبار تنقل | Tech Lead | P3 |
| R-005 | device permissions تمنع media/notifications/share | Medium | Medium | فشل runtime على Android | manual device verification | Mobile Engineer | P5-03 |
| R-006 | لا توجد تغطية اختبارية حالية | High | High | regressions | إضافة tests لكل flow مغلق | Tech Lead | P5 |

## 15. استراتيجية التحقق

- **Level 1 (Static/code):** `flutter analyze`, review migrations/contracts, grep for hardcoded restore path/material type mismatch.
- **Level 2 (Unit/widget):** usecase/repository/cubit/widget tests للـauth, backup, purchases, missions CRUD, task updates.
- **Level 3 (Integration/device):** DB migration on sample DB, backup/restore on Android, camera/gallery picker, share flow, notifications.
- **Evidence required:** command outputs, screenshots/video for device-only flows, test logs, updated docs.

## 16. معايير قبول الخطة ومعايير الجاهزية

**قبول الخطة (planning):**

- جميع FND-001..FND-015 لها مهام/قرار.
- كل REQ له AC أو قرار.
- المسار الحرج والموجات محددة.
- لا توجد مهمة تنفيذ بدون dependency/AC.

**جاهزية التنفيذ:**

- تمرير PG0-PG4 على الأقل للحزم P0-P3.
- P4 يمكن أن يبدأ جزئيًا بعد DEC-001..006.
- P1 يبدأ فقط بعد P0-01 وقرار Q-001.

## 17. بروفايل المراجعة بعد التخطيط

- **النطاق المراجَع:** الخطة كاملة مقابل تقرير التدقيق والكود.
- **حالة اكتمال الخطة:** Draft جاهز للمراجعة الهندسية؛ غير Baseline حتى اعتماد القرارات المفتوحة.
- **فجوات حرجة:** DEC-001..006, Q-001..Q-002.
- **مخاطر متبقية:** migration/restore safety, device verification.
- **أقسام تحتاج مراجعة بشرية:** سياسة كلمة المرور/الاستعادة، تعريف التأخير، نطاق التقارير.
- **قرار الجاهزية:** READY_WITH_OPEN_ITEMS (ليس BASELINED).

## 18. سجل التغييرات

| Version | Date | Change | Reason | Impacted IDs |
| --- | --- | --- | --- | --- |
| 1.0.0 | 2026-12-27 | إنشاء خطة أولية مبنية على التدقيق الوظيفي ودراسة الكود. | طلب المستخدم. | All |
