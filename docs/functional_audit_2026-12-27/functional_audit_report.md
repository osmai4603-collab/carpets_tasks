# Functional Audit Report

> Audit date: 2026-12-27  
> Skill version: 1.2.0  
> System / product: `carpets_tasks` (تطبيق Flutter لإدارة حملات تفريش المساجد)  
> Scope: مراجعة وظيفية ثابتة (Static Functional Audit) للكود والوثائق المتاحة داخل المستودع: `lib/`, `pubspec.yaml`, `README.md`, `docs/features.md`, `docs/screens*`, `docs/phases_plans*`, `test/`  
> Exclusions: التنفيذ الفعلي للتطبيق على جهاز/محاكي، تشغيل الاختبارات، قياس الأداء، أمن الإنتاج، التوافق مع أجهزة/إصدارات Android متعددة، مراجعة CI/CD، مراجعة المتاجر/الخصوصية القانونية  
> Active role: Full Functional Auditor  
> Audit mode: Full (desk review مبني على أدلة ثابتة)  
> Primary Project Type Profile(s): `mobile-client` v1.0.0 (project-type-profiles/profiles/mobile-client.profile.md)  
> Component profile(s): none  
> Profile selection confidence/rationale: High — المشروع Flutter (`pubspec.yaml`, `lib/main.dart`, بنية `presentation/pages`) مع تبعيات موبايل (`image_picker`, `flutter_local_notifications`, `shared_preferences`, `path_provider`) وREADME/Docs تصف تطبيق أندرويد لإدارة عمليات ميدانية.  
> Architecture/deployment topology: Standalone offline-first mobile client (local SQLite) — facet منفصل عن نوع المشروع  
> Domain extension(s): none  
> Mode: Audit-only

## 1. Executive Functional Assessment

- **Business purpose and intended outcomes:** وفق `docs/features.md` و`README` الضمني/اسم الحزمة، يهدف النظام إلى إدارة حملات تفريش المساجد (مسح، تقدير تكاليف، شراء، تنفيذ، توثيق، تسوية مالية، تقارير، إشعارات، نسخ احتياطي) بشكل ميداني على أندرويد وباللغة العربية.
- **User groups / principal actors:** مشرف/مدير عمليات ميداني (مستنتج من الواجهة والوثائق)، فاعلو خير/متبرعون، مفرشون/عمال، ناقلون، أئمة/مساجد كمراجع بيانات. لا توجد نمذجة صلاحيات/أدوار مستخدمين داخل التطبيق.
- **Overall functional condition:** يوجد أساس تقني وبنية بيانات محلية واسعة (SQLite + طبقات domain/data/presentation) لعدة كيانات، لكن المنتج **غير جاهز وظيفيًا** مقابل النطاق المعلن في `docs/features.md`. العديد من القدرات الأساسية المعلنة مفقودة أو جزئية أو غير موصولة بواجهة/تدفق مستخدم، وهناك تعارضات تنفيذية واضحة.
- **Capability status counts (12 قدرات تقييمية):**
  - Verified Complete: 0
  - Implemented — Not Verified: 1
  - Partially Implemented: 7
  - Not Implemented: 3
  - Not Assessed: 1
  - Blocked: 0
  - Not Applicable: 0
- **Critical / High / Medium / Low / Informational findings:** Critical: 2, High: 6, Medium: 6, Low: 3, Informational: 3.
- **Principal blockers and risks:** غياب القفل/كلمة المرور رغم كونه مطلبًا معلنًا؛ عدم اكتمال تدفقات CRUD الأساسية (المهام/التبرعات/التكاليف/المعاملات المالية/التقارير/التخطيط)؛ تعارض نوع مادة الشراء بين UI وقيد قاعدة البيانات؛ استعادة النسخة الاحتياطية تستخدم اسم ملف ثابت دون اختيار ملف؛ إعدادات ظاهرها قابل للتغيير لكنها لا تُطبّق فعليًا على سلوك التطبيق؛ عدم وجود دليل تنفيذ/اختبار تشغيلي.
- **Evidence, scope, and environment limitations:** المراجعة مبنية على فحص المصدر فقط (E2) مع قراءة الوثائق (E1). لم يتم تشغيل `flutter test`/`flutter analyze`/التطبيق (لا يوجد دليل E3/E4/E5). سلوك SQLite الفعلي، الصلاحيات، الكاميرا، المشاركة، الإشعارات المحلية، والنسخ الاحتياطي على جهاز حقيقي **غير مُتحقق**.

## 2. Project Type Profile and Scope Fit

- **Audit unit:** منتج Flutter واحد (مستودع/تطبيق واحد) — `carpets_tasks`.
- **Primary profile and version, or `Custom / no matching profile`:** `mobile-client` v1.0.0.
- **Component profiles and versions:** لا يوجد.
- **Selection rationale and confidence:** High. الأدلة: `pubspec.yaml` (Flutter SDK، flutter_bloc، sqlite3، shared_preferences، image_picker، flutter_local_notifications، share_plus/printing/pdf موجودة كتبعيات)، `lib/main.dart` يهيئ Widgets/Prefs/DI/SQLite ثم يشغل `CarpetsApp`، شاشات Flutter تحت `lib/features/*/presentation/pages`.
- **Architecture/deployment topology (separate from project type):** تطبيق موبايل أحادي offline-first مع قاعدة بيانات SQLite محلية وملفات محلية؛ لا يوجد backend/مزامنة في النطاق المفحوص.
- **User-authorized scope and precedence decisions:** نطاق المستخدم = تحليل وظيفي للمشروع باستخدام مهارة functional-auditor وإخراج النتائج في مجلد مستقل داخل `docs`. لم يحدد المستخدم استبعاد ميزات؛ لذلك تمت مقارنة الحالة الحالية بالمصادر المعلنة في المستودع (خصوصًا `docs/features.md`) مع التمييز بين "معلن" و"غير مثبت كمطلوب معتمد".

| Profile dimension / surface | Profile source | Applicability state | Scope/evidence rationale | Evidence IDs / limitations |
| --- | --- | --- | --- | --- |
| Navigation and lifecycle | mobile-client | Applicable | توجد شاشة رئيسية وتوجيه MaterialApp/BottomNavigation؛ لا يوجد lock/resume/deeplink واضح. | EV-001, EV-004, EV-005, EV-024 |
| Forms and local state | mobile-client | Applicable | توجد نماذج إضافة مسجد/عامل/مشتريات وتحرير حالة مهمة/كميات. | EV-014, EV-015, EV-018, EV-020, EV-021 |
| Permissions and device features | mobile-client | Not Assessed | توجد تبعيات image_picker/local_notifications لكن لم يُفحص Manifest/أذونات Android أو سلوك الرفض/الإلغاء وقت التشغيل. | EV-002, EV-017, EV-040 |
| Connectivity | mobile-client | Not Applicable | التطبيق محلي offline-first بدون مزامنة/استدعاءات شبكة وظيفية واضحة؛ لا دليل على متطلب online. | EV-002, EV-006, EV-040 |
| Notifications | mobile-client | Applicable | يوجد جدول/كيانات/واجهة عرض إشعارات وتبعيات local notifications، لكن لا يوجد توليد/جدولة واضح. | EV-006, EV-016, EV-026 |
| Local data/cache/sync | mobile-client | Applicable | SQLite هو مصدر البيانات الرئيسي؛ النسخ الاحتياطي/الاستعادة موجودان جزئيًا. | EV-006, EV-007, EV-022, EV-023 |
| App release/version behavior | mobile-client | Not Assessed | لا توجد أدلة ترحيل بيانات إصدار مستخدم/upgrade path وظيفي مفحوصة beyond DB user_version. | EV-006 |

- **Profile prompts excluded by scope or project evidence:** السلوك على أجهزة/إصدارات Android متعددة، deep links، push remote، مزامنة online/offline، background execution الفعلي.
- **Uninspected client/server/data/other components and impact:** لم يُفحص AndroidManifest/Info.plist/صلاحيات؛ لم تُشغل واجهات المستخدم؛ لم تُختبر SQLite فعليًا. الأثر: لا يمكن تأكيد السلوك التشغيلي، الإشعارات، اختيار الصور، المشاركة، أو النسخ الاحتياطي على جهاز.
- **Confirmation that profiles did not create requirements or alter core statuses/gates:** تم استخدام mobile-client لتوجيه أسئلة التغطية فقط؛ لم تُضاف متطلبات (مثل المزامنة أو offline sync المتقدم) كمتطلبات إلزامية.

## 3. Functional System Map

- **Capabilities (`CAP-*`):** CAP-001 وصول/حماية، CAP-002 لوحة معلومات، CAP-003 الحملات/المهام الرئيسية، CAP-004 المساجد/مهام المساجد، CAP-005 الموارد البشرية (عمال/ناقلون) وسجل المساجد، CAP-006 التنفيذ الميداني وتعيين العمال، CAP-007 التوثيق الإعلامي، CAP-008 المشتريات والملخص المالي، CAP-009 التكاليف والتبرعات والمعاملات المالية، CAP-010 الإشعارات، CAP-011 الإعدادات والنسخ الاحتياطي، CAP-012 التقارير/المشاركة/التصدير.
- **Actors and roles (`ACT-*`):** ACT-001 مشرف ميداني/مستخدم التطبيق (وحيد ضمنيًا)، ACT-002 فاعل خير (كيان بيانات)، ACT-003 عامل/مفرش، ACT-004 ناقل، ACT-005 إمام/جهة مسجد (بيانات اتصال).
- **Requirements (`FR-*`):** مستخرجة من `docs/features.md` والكود المرصود (انظر سجل التتبع).
- **Use cases (`UC-*`):** UC-001 فتح التطبيق، UC-002 عرض لوحة/تنقل، UC-003 إدارة الحملات، UC-004 إدارة المساجد ومهامها، UC-005 تعيين عمال وتحديث إنجاز، UC-006 تسجيل مشتريات، UC-007 عرض إشعارات، UC-008 تغيير إعدادات/نسخ احتياطي، UC-009 إصدار تقارير/مشاركة.
- **Workflows (`WF-*`):** WF-001 حملة تفريش (معلن: جمع بيانات→...→تسوية)، WF-002 مهمة مسجد (pending/inProgress/completed)، WF-003 شراء مواد، WF-004 نسخ/استعادة DB.
- **Rules and invariants (`BR-*`):** BR-001 حالات المهمة الرئيسية السبع في enum/DB، BR-002 حالات مهمة المسجد الثلاث، BR-003 قيود SQL CHECK/NOT NULL/FK، BR-004 التطابق بين نوع مادة الشراء في UI وDB، BR-005 استعادة النسخة يجب أن تستهدف ملفًا صحيحًا يختاره المستخدم.
- **Entities and states (`ENT-*`, `ST-*`):** Mission(ST: pendingApproval/approved/purchasing/executing/settling/completed/canceled)، MissionTask(ST: pending/inProgress/completed)، Mosque، Worker، Transporter، Donor، Purchase، CostEstimate، MissionDonor، WorkerTransaction، TransporterTransaction، Media، Notification، AppSettings.
- **Integrations (`INT-*`):** INT-001 SQLite محلي، INT-002 SharedPreferences، INT-003 نظام الملفات/مشاركة ملفات (معلن/مكتبة موجودة)، INT-004 image picker/camera/gallery (مكتبة موجودة)، INT-005 local notifications (مكتبة موجودة)، INT-006 url_launcher للاتصال الهاتفي.
- **Outputs and reports:** تقارير PDF/Excel/مشاركة واتساب (معلنة)؛ فعليًا لا توجد شاشات/توليد تقارير. المخرجات الحالية: قوائم UI، نسخ DB إلى مسار documents، SnackBars.

## 4. Capability Coverage and Verification Gates

| Capability ID | Business outcome / source | Criticality | Applicable requirements / scenarios | Implementation evidence | Verification evidence | Status | Gaps / open decisions |
| --- | --- | --- | --- | --- | --- | --- | --- |
| CAP-001 وصول/حماية التطبيق | FR-001/FR-002 (`docs/features.md` ميزة 00: كلمة مرور + قفل تلقائي) | High | SCN-001..003 | مفاتيح prefs/أيقونات/نصوص قفل فقط؛ لا شاشة قفل ولا منطق تطبيق. | لا يوجد تنفيذ/اختبار. | Not Implemented | لا يوجد auth gate؛ إعداد auto-lock لا يفرض قفلًا. |
| CAP-002 لوحة معلومات وتنقل | FR-003..FR-005 | High | SCN-004..006 | Dashboard page + bottom nav + tabs + navigation لمهام/مساجد/موارد/إشعارات. | اختبار widget محدود جدًا (`test/features/control/presentation/cubit/dashboard_cubit_test.dart` موجود لكن غير مُشغل). | Partially Implemented | يوجد dashboard مكرر (control/execution)، AppRouter معطل، بيانات إحصائية مختلطة/ثابتة جزئيًا. |
| CAP-003 إدارة الحملات/المهام الرئيسية | FR-006..FR-010 | Critical | SCN-007..011 | MissionsPage تعرض/تفلتر/تبحث محليًا؛ CRUD usecases/repo/SQLite موجود. | `missions_page_test.dart` موجود غير مُشغل. | Partially Implemented | لا إنشاء/تعديل/حذف حملة من UI، لا ربط فاعل خير، لا تغيير حالة، لا تفاصيل مهمة رئيسية/ميزانية فعلية. |
| CAP-004 إدارة المساجد ومهام المساجد | FR-011..FR-015 | Critical | SCN-012..016 | MosquesPage تعرض/تبحث/تضيف مسجد؛ MissionTasksPage تعرض مهام وتفتح التفاصيل. | لا دليل تشغيل. | Partially Implemented | لا تعديل/حذف مسجد، لا إنشاء مهمة مسجد/ربطها بمهمة رئيسية من UI، بيانات route planning/GPS غير مستخدمة. |
| CAP-005 الموارد البشرية وسجل الجهات | FR-016..FR-019 | High | SCN-017..020 | Workers/Transporters/Mosques repos + pages. إضافة عامل متاحة؛ عرض ناقلين/عمال. | لا دليل تشغيل. | Partially Implemented | لا إضافة/تعديل ناقل من UI، لا حذف/تعديل عامل، تبويب المتبرعين placeholder، لا كشوف حساب. |
| CAP-006 التنفيذ وتعيين العمال | FR-020..FR-023 | Critical | SCN-021..025 | Task details تعرض التقدم وتسمح تحديث الحالة/الكميات المسلمة؛ AssignWorkers يعين عامل. | لا دليل تشغيل. | Partially Implemented | تعيين عامل يرسل assignedArea/earnedAmount فارغين؛ لا إزالة/تحرير تعيين من UI؛ لا حساب أجر تلقائي؛ لا دفعات/سلف. |
| CAP-007 التوثيق الإعلامي | FR-024..FR-027 | Medium | SCN-026..028 | Media gallery تعرض/تحذف وتضيف كيان وسائط؛ image_picker dependency موجودة. | لا دليل تشغيل. | Partially Implemented | إضافة وسائط تعتمد مسار/تعليق يدوي وليس التقاط كاميرا/معرض فعلي واضح؛ حالات "معتمد/ملاحظة" Mock بالاعتماد على النص؛ لا علامة مائية/مشاركة. |
| CAP-008 المشتريات والملخص المالي | FR-028..FR-031 | High | SCN-029..032 | Purchases list/form + summary cubit + SQLite table. | لا دليل تشغيل. | Partially Implemented | تعارض نوع المادة UI/DB؛ لا ربط بمطلوب/متبقي فعلي لكل مادة؛ العملة/الوحدات غير متسقة؛ ملخص يعتمد حقول قد لا تُضبط. |
| CAP-009 التكاليف/التبرعات/المعاملات المالية | FR-032..FR-035 | High | SCN-033..035 | جداول وusecases وrepos لـ cost_estimates, donors, mission_donors, worker/transporter transactions. | لا دليل تشغيل. | Not Implemented (UI/flow) | لا شاشات/تنقل لهذه القدرات رغم وجود طبقة بيانات. |
| CAP-010 الإشعارات | FR-036..FR-038 | Medium | SCN-036..038 | Notifications page + cubit + local datasource CRUD + جدول notifications. | لا دليل تشغيل. | Partially Implemented | لا منطق إنشاء/جدولة إشعارات (overdue/unpaid/stalled)؛ زر sync يعيد التحميل فقط؛ لا deep-link لسجل مرتبط. |
| CAP-011 الإعدادات والنسخ الاحتياطي | FR-039..FR-043 | High | SCN-039..043 | Settings page + cubit + SharedPreferences + backup/restore datasource. | لا دليل تشغيل. | Partially Implemented | النسخ الاحتياطي ينسخ الملف محليًا فقط؛ الاستعادة مسار ثابت `local_backup.db`؛ تغيير الثيم/العملة/اللغة لا يغير app فعليًا؛ Auto-lock غير مطبق. |
| CAP-012 التقارير/المشاركة/التصدير | FR-044..FR-047 | Medium | SCN-044..046 | تبعيات pdf/printing/share_plus موجودة؛ نصوص i18n للتقارير/المشاركة. | لا دليل تشغيل. | Not Implemented | لا صفحات تقارير/عارض PDF/تصدير Excel/مشاركة واتساب فعلية في التدفقات. |

**Gate summary (مختصر):** لا توجد قدرة حصلت على `Verified Complete` لأن البوابة 9 (دليل تحقق مناسب) غير متحققة لمعظم المطالبات، والعديد من البوابات 1/2/4/7/10 تفشل أو غير مقيمة.

## 5. Evidence Register

| Evidence ID | Claim supported | Class (E0–E5) | Exact source / environment | Observation | Claim boundary / limitation | Linked IDs |
| --- | --- | --- | --- | --- | --- | --- |
| EV-001 | نقطة دخول التطبيق | E2 | `lib/main.dart` | يهيئ Widgets/Prefs/DI/SQLite ثم يشغل `CarpetsApp`. | لا يثبت السلوك وقت التشغيل. | CAP-001,CAP-002 |
| EV-002 | تبعيات وقدرات معلنة تقنيًا | E2 | `pubspec.yaml` | يتضمن sqlite3, shared_preferences, image_picker, pdf/printing, share_plus, flutter_local_notifications, url_launcher. | وجود تبعية لا يعني اكتمال ميزة. | CAP-007,CAP-010,CAP-011,CAP-012 |
| EV-003 | النطاق/المتطلبات المعلنة | E1 | `docs/features.md` | يعدد ميزات 00-13 (قفل، CRUD، مهام، تقارير، إشعارات، نسخ احتياطي...). | وثيقة نية؛ ليست إثبات تنفيذ. | جميع CAP |
| EV-004 | واجهة التطبيق الافتراضية | E2 | `lib/app.dart` | MaterialApp title ثابت، themeMode light، locale عربي ثابت، home = `DashboardPage` من execution. | لا يثبت تجربة مستخدم نهائية. | CAP-001,CAP-002,CAP-011 |
| EV-005 | التنقل الحالي | E2 | `lib/features/execution/presentation/pages/dashboard_page.dart` | Bottom navigation بصفحات Dashboard/Missions/Mosques/Resources/Notifications. | لا يغطي كل الميزات المعلنة. | CAP-002 |
| EV-006 | نموذج البيانات المحلي | E2 | `lib/core/database/sqlite_service.dart`, `lib/core/tables/*` | جداول donors/workers/transporters/missions/tasks/purchases/media/notifications/settings-related... مع قيود/FK. | يثبت schema فقط. | CAP-003..CAP-011 |
| EV-007 | تهيئة DI | E2 | `lib/init_dependencies.dart` | يسجل HR/Campaigns/Execution/Finances/Control فقط؛ وحدات أخرى معلّقة. | الوحدات المعلقة غير مفعلة. | CAP-009,CAP-012 |
| EV-008 | حالات مهمة رئيسية | E2 | `lib/core/enums/mission_status_enum.dart` | 7 حالات من pendingApproval إلى canceled. | لا يثبت تدفق انتقالات في UI. | CAP-003 |
| EV-009 | واجهة الحملات | E2 | `lib/features/campaigns/presentation/pages/missions_page.dart` | عرض/بحث/فلترة محلية وقائمة؛ أزرار FAB/فتح التفاصيل للتنفيذ. لا نموذج إنشاء/تعديل. | لا يثبت تحميل بيانات فعلي. | CAP-003 |
| EV-010 | عقود حملات | E2 | `lib/features/campaigns/domain/repositories/campaigns_repository.dart` | يدعم CRUD missions/cost estimates/donors/mission donors. | لا يثبت استخدام UI. | CAP-003,CAP-009 |
| EV-011 | تنفيذ مهام المساجد | E2 | `lib/features/execution/presentation/pages/mission_tasks_page.dart` | يعرض مهام، فلترة حسب الحالة، يفتح TaskDetails. | لا إنشاء مهمة. | CAP-004,CAP-006 |
| EV-012 | تفاصيل المهمة/تحديث الحالة والكميات | E2 | `lib/features/execution/presentation/pages/task_details_page.dart` | يستدعي `updateMissionTaskStatus` و`updateMissionTaskDeliveredQuantities`. | لا يثبت تحقق قواعد الأعمال وقت التشغيل. | CAP-006 |
| EV-013 | تعيين العمال | E2 | `lib/features/execution/presentation/pages/assign_workers_page.dart` | يعين عامل بمساحة/مبلغ مكتسب `null`. | لا يثبت منع التكرار/الحساب. | CAP-006 |
| EV-014 | إدارة المساجد | E2 | `lib/features/human_resources/presentation/pages/mosques_page.dart` | بحث + إضافة مسجد عبر Dialog؛ لا تعديل/حذف. | لا يثبت حفظ فعلي. | CAP-004,CAP-005 |
| EV-015 | الموارد (عمال/ناقلون) | E2 | `lib/features/human_resources/presentation/pages/resources_page.dart` | تبويب عمال/ناقلين/متبرعين؛ المتبرعون placeholder؛ إضافة عامل فقط. | لا يثبت اكتمال CRUD. | CAP-005,CAP-009 |
| EV-016 | الإشعارات | E2 | `lib/features/control/presentation/pages/notifications_page.dart` | قائمة/فلترة/mark read/delete/refresh. | لا يوجد مصدر توليد. | CAP-010 |
| EV-017 | معرض الوسائط | E2 | `lib/features/execution/presentation/pages/media_gallery_page.dart` | إضافة وسائط عبر حوار يدوي (مسار/تعليق)؛ حذف؛ تسميات حالة Mock بناءً على النص. | ليس تدفق كاميرا/علامة مائية فعلي. | CAP-007 |
| EV-018 | المشتريات | E2 | `lib/features/finances/presentation/pages/purchases_list_page.dart`, `purchase_form_page.dart` | عرض/إضافة/تعديل مشتريات وملخص مالي. | لا يثبت حسابات صحيحة. | CAP-008 |
| EV-019 | تعارض مادة الشراء | E2 | `lib/features/finances/presentation/pages/purchase_form_page.dart`, `lib/core/database/sqlite_service.dart` | UI مواد عربية (`سجاد/عازل/غراء/أخرى`) بينما DB CHECK يسمح `carpet, insulation, glue` فقط. | تعارض مستنتج من المصدر؛ لم يُشغل. | CAP-008, BR-004 |
| EV-020 | الإعدادات | E2 | `lib/features/control/presentation/pages/settings_page.dart`, `settings_cubit.dart`, `settings_local_data_source_impl.dart` | تحفظ إعدادات SharedPreferences وتعرض تبديل theme/notifications/autoLock وعملات/لغة ثابتة نصيًا. | لا يثبت تطبيق الإعداد على النظام. | CAP-001,CAP-011 |
| EV-021 | تطبيق الثيم/اللغة | E2 | `lib/app.dart` | `themeMode: ThemeMode.light` و`locale: AppLocale.defaultLocale` ثابتان. | يتعارض مع توقع تغيير الإعداد. | CAP-011 |
| EV-022 | النسخ الاحتياطي | E2 | `lib/features/control/data/datasources/backup_local_data_source_impl.dart` | ينسخ `carpets_tasks.db` إلى `carpets_backup_<timestamp>.db` في Documents. | لا مشاركة/اختيار مسار مستخدم. | CAP-011 |
| EV-023 | الاستعادة | E2 | `backup_local_data_source_impl.dart`, `settings_page.dart` | الاستعادة تنسخ من `filePath`؛ زر الاستعادة يمرر `'local_backup.db'` ثابت. | خطر وظيفي واضح من المصدر. | CAP-011 |
| EV-024 | القفل/كلمة المرور | E2 | `core/constants/app_prefs.dart`, `app_route_keys.dart`, `app_router.dart` (معلق)، `app_*.arb` | توجد مفاتيح/نصوص/route key لقفل/Pin؛ لا شاشة/منطق فعلي. | لا يثبت وجود ميزة. | CAP-001 |
| EV-025 | الإحصاءات | E2 | `lib/features/control/data/datasources/statistics_local_data_source_impl.dart` | يحسب counts/budget/expenses عبر SQL؛ يربط inProgress بـ delayed_tasks. | قد يضلل المستخدم؛ غير مُختبر. | CAP-002 |
| EV-026 | غياب توليد إشعارات | E2/E0 | بحث مصدر + `notifications_local_data_source_impl.dart` | datasource يقرأ/يحدث/يحذف فقط؛ لا إنشاء إشعارات. | لم يُفحص كامل الشجرة بحثًا عن insert خارج هذا الملف لكن لا يوجد استخدام واضح. | CAP-010 |
| EV-027 | الراوتر المعطل | E2 | `lib/core/routing/app_router.dart` | الملف كله تعليقات. | لا تنقل مركزي فعّال. | CAP-002 |
| EV-028 | الاختبارات الموجودة | E2 | `test/features/campaigns/presentation/pages/missions_page_test.dart`, `test/features/control/presentation/cubit/dashboard_cubit_test.dart` | يوجد ملفا اختبار فقط. | لم تُشغل؛ تغطية ضئيلة جدًا. | جميع CAP |
| EV-029 | آثار تقارير/مشاركة/علامة مائية | E2 | بحث مصدر + arb + pubspec | توجد مفاتيح i18n وتبعيات pdf/share/printing، ولا صفحات/استخدام وظيفي واضح. | غير منفذ وظيفيًا. | CAP-007,CAP-012 |
| EV-030 | README | E1 | `README.md` | قالب Flutter افتراضي، لا يصف وظائف المنتج. | ضعف مصدر النية. | CAP-ALL |

## 6. Requirements and Bidirectional Traceability

| Requirement ID | Capability ID | Rule / use case / scenario | Implementation reference | Test reference | Evidence ID | Mapping status | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| FR-001 كلمة مرور/قفل دخول | CAP-001 | UC-001 / SCN-001 | `core/constants/app_prefs.dart` (مفاتيح فقط) | لا يوجد | EV-024 | No implementation found | معلن في features.md؛ غير منفذ. |
| FR-002 قفل تلقائي | CAP-001 | SCN-002 | `settings_page.dart` toggle + `app_settings_entity.dart` | لا يوجد | EV-020 | No implementation found | إعداد محفوظ فقط. |
| FR-003 لوحة تحكم رئيسية | CAP-002 | UC-002 / SCN-004 | `execution/presentation/pages/dashboard_page.dart` | dashboard_cubit_test (غير مشغل) | EV-005,EV-028 | Mapped — not verified | موجودة جزئيًا. |
| FR-004 تنقل للأقسام | CAP-002 | SCN-005 | bottom navigation + MaterialPageRoute | لا يوجد | EV-005 | Mapped — not verified | لا يصل لكل الميزات المعلنة. |
| FR-005 إحصاءات تنفيذية | CAP-002 | SCN-006 | `statistics_local_data_source_impl.dart`, dashboard overview cards | dashboard_cubit_test (غير مشغل) | EV-025 | Partially mapped | حسابات موجودة لكن بها افتراضات/خلط (inProgress=delayed) وبعض بطاقات ثابتة. |
| FR-006 عرض الحملات | CAP-003 | UC-003 / SCN-007 | `campaigns/presentation/pages/missions_page.dart` | missions_page_test (غير مشغل) | EV-009,EV-028 | Mapped — not verified | عرض/فلترة/بحث محلي. |
| FR-007 إنشاء/تعديل/حذف حملة | CAP-003 | SCN-008 | usecases + repo + datasource موجودة | لا يوجد | EV-010 | Partially mapped | طبقة بيانات موجودة، UI مفقودة. |
| FR-008 ربط حملة بفاعل خير/ميزانية/عملة | CAP-003 | SCN-009 | schema mission_donors/missions fields | لا يوجد | EV-006,EV-010 | Partially mapped | لا تدفق UI. |
| FR-009 تغيير حالة الحملة حسب workflow | CAP-003 | WF-001 | enum/status field فقط | لا يوجد | EV-008 | No implementation found | لا شاشة/أمر انتقال. |
| FR-010 تفاصيل حملة/ملخص شامل | CAP-003 | SCN-010 | MissionTasksPage header فقط | لا يوجد | EV-011 | Partially mapped | ليس ملخص حملة شامل. |
| FR-011 إدارة المساجد CRUD | CAP-004/CAP-005 | SCN-012 | `mosques_page.dart` add/list + HR repo | لا يوجد | EV-014 | Partially mapped | تعديل/حذف غير موجودين. |
| FR-012 ربط مسجد بمهمة حملة/احتياجات/أولوية | CAP-004 | SCN-013 | DB mission_tasks fields + entities | لا يوجد | EV-006 | Partially mapped | لا نموذج إنشاء مهمة مسجد. |
| FR-013 متابعة مهام المساجد حسب الحالة | CAP-004/CAP-006 | SCN-014 | MissionTasksPage filters/status chips | لا يوجد | EV-011 | Mapped — not verified |  |
| FR-014 تحديث حالة مهمة مسجد | CAP-006 | SCN-021 | TaskDetails + UpdateMissionTaskStatusUseCase | لا يوجد | EV-012 | Mapped — not verified |  |
| FR-015 تحديث كميات مسلمة | CAP-006 | SCN-022 | TaskDetails dialog + UpdateMissionTaskDeliveredQuantitiesUseCase | لا يوجد | EV-012 | Mapped — not verified |  |
| FR-016 إدارة العمال CRUD | CAP-005 | SCN-017 | Workers tab + AddWorkerPage + usecases | لا يوجد | EV-015 | Partially mapped | لا تعديل/حذف. |
| FR-017 إدارة الناقلين CRUD | CAP-005 | SCN-018 | Transporters tab + usecases | لا يوجد | EV-015 | Partially mapped | لا إضافة/تعديل/حذف UI. |
| FR-018 إدارة المتبرعين | CAP-005/CAP-009 | SCN-019 | campaigns repo/datasource/models | لا يوجد | EV-010 | No implementation found | UI placeholder فقط. |
| FR-019 كشوف حساب عمال/ناقلين | CAP-005/CAP-009 | SCN-020 | DB tables + finance usecases | لا يوجد | EV-006,EV-007 | No implementation found | لا UI. |
| FR-020 تعيين عمال للمهمة | CAP-006 | SCN-023 | AssignWorkersPage + AssignWorkerToTaskUseCase | لا يوجد | EV-013 | Mapped — not verified | يمرر قيمًا null للمساحة/الأجر. |
| FR-021 حساب أجور/سلف | CAP-006/CAP-009 | SCN-024 | transaction tables/usecases | لا يوجد | EV-006 | No implementation found | لا ربط وظيفي. |
| FR-022 توثيق صور/فيديو | CAP-007 | SCN-026 | MediaGalleryPage + media usecases | لا يوجد | EV-017 | Partially mapped | إدخال يدوي للمسار/تعليق؛ ليس التقاط وسائط متكامل. |
| FR-023 علامة مائية/مشاركة وسائط | CAP-007/CAP-012 | SCN-027 | i18n watermark/share keys + deps | لا يوجد | EV-029 | No implementation found |  |
| FR-024 تسجيل مشتريات | CAP-008 | SCN-029 | PurchaseFormPage + PurchasesCubit/usecases | لا يوجد | EV-018 | Mapped — not verified |  |
| FR-025 مطابقة مواد المشتريات مع نموذج البيانات | CAP-008 | BR-004 / SCN-030 | UI purchase form + SQLite CHECK | لا يوجد | EV-019 | Conflicting sources | تعارض تنفيذ واضح. |
| FR-026 ملخص مالي للمهمة | CAP-008 | SCN-031 | FinancialSummaryCubit + getMissionFinancialSummary | لا يوجد | EV-018 | Mapped — not verified | يعتمد بيانات قد تكون ناقصة. |
| FR-027 تقدير التكاليف | CAP-009 | SCN-033 | CostEstimate entities/usecases/repo/table | لا يوجد | EV-006,EV-010 | No implementation found | لا UI. |
| FR-028 إدارة التبرعات وربطها بالمهمة | CAP-009 | SCN-034 | donors/mission_donors schema/usecases | لا يوجد | EV-006,EV-010 | No implementation found | لا UI. |
| FR-029 الإشعارات داخل التطبيق | CAP-010 | SCN-036 | NotificationsPage/Cubit/Repo | لا يوجد | EV-016 | Mapped — not verified | عرض/قراءة/حذف فقط. |
| FR-030 توليد إشعارات تأخر/عدم سداد | CAP-010 | SCN-037 | لا يوجد | لا يوجد | EV-026 | No implementation found |  |
| FR-031 النسخ الاحتياطي | CAP-011 | SCN-039 | BackupDatabaseUseCase + datasource copies DB file | لا يوجد | EV-022 | Mapped — not verified | نسخ محلي فقط. |
| FR-032 استعادة النسخة الاحتياطية | CAP-011 | SCN-040 | RestoreDatabaseUseCase + hardcoded path in UI | لا يوجد | EV-023 | Partially mapped | مسار ثابت يجعل السيناريو غير قابل للاستخدام العام. |
| FR-033 إعدادات اللغة/الثيم/العملة | CAP-011 | SCN-041 | Settings page + prefs storage | لا يوجد | EV-020,EV-021 | Partially mapped | تُحفظ ولا تُطبّق على MaterialApp. |
| FR-034 إعدادات الإشعارات/القفل | CAP-001/CAP-011 | SCN-042 | Settings toggles | لا يوجد | EV-020,EV-024 | Partially mapped | حفظ فقط، بدون enforcement. |
| FR-035 تقارير PDF/Excel/واتساب | CAP-012 | SCN-044 | deps + i18n strings only | لا يوجد | EV-029 | No implementation found |  |
| FR-036 Route planning | CAP-004 | SCN-015 | route fields? schema not present; docs mention map/ordering | لا يوجد | EV-003 | No implementation found | معلن في docs/features.md فقط. |

- **Orphan requirements:** معظم متطلبات docs/features.md (القفل، route planning، التقارير، watermark، حسابات، multi-currency...) بلا تنفيذ UI كامل.
- **Implemented behavior without an approved source:** Dashboard يعرض بطاقات/قيم ثابتة جزئيًا (15,400م² إلخ في MissionsPage header)؛ mock media status labels. (EV-009, EV-017)
- **Requirements without implementation:** FR-001,002,009,018,019,021,023,027,028,030,035,036.
- **Implementation without test evidence:** تقريبًا كل السلوك المنفذ.
- **Tests not linked to a requirement/scenario:** الاختبارين الموجودين غير مربطين رسميًا بسيناريو قبول، ولم يُشغلا.

## 7. Sampling and Assessment Limits

- **Population identified:** 5 وحدات ميزات نشطة في DI + 12 قدرة وظيفية + 14 صفحة Flutter + جداول SQLite الأساسية + 2 اختبار.
- **Sampling method:** Risk-based judgmental / exhaustive on high-level inventory, sampled deep paths.
- **Tier A — mandatory deep review:** دخول/إعدادات/نسخ احتياطي، الحملات، مهام المساجد/التنفيذ، المشتريات، الإشعارات، نموذج البيانات.
- **Tier B — representative review:** HR (workers/mosques/transporters) patterns، localization/routing/theme، usecases/repositories.
- **Tier C — lightweight review:** باقي صفحات التفاصيل/الثوابت/الأيقونات.
- **Selected items and rationale:** اختيرت المسارات ذات الأثر الأعلى (حفظ/استعادة البيانات، تدفقات التنفيذ، تعارض schema/UI، غياب auth).
- **Unexamined / inaccessible items:** تشغيل فعلي، Android/iOS configs، صلاحيات runtime، جميع ملفات tests بالتنفيذ، جميع الصفحات غير المفتوحة نصيًا بالكامل، منطق إنشاء الإشعارات خارج الملفات المفحوصة إن وجد.
- **Sample expansion triggered by findings:** تم توسيع الفحص من صفحات UI إلى schema وdatasource عند ملاحظة تعارض المشتريات ومسار الاستعادة.
- **Effect on confidence and readiness:** الثقة عالية في وجود الفجوات الهيكلية/التعارضات المرصودة статيكياً، ومنخفضة إلى متوسطة في أحكام السلوك وقت التشغيل. النتيجة النهائية: **Not Functionally Ready** للنطاق المعلن.

## 8. Findings

### FND-001 — لا توجد حماية دخول/قفل تلقائي رغم وجود مفاتيح ونصوص إعداد

- **Classification:** Functional gap
- **Severity:** Critical
- **Confidence:** High
- **Remediation priority:** P0 — Immediate
- **Affected capability / requirement / actor / workflow:** CAP-001, FR-001, FR-002, ACT-001, UC-001
- **Expected behavior and authoritative source:** حسب `docs/features.md` ميزة 00 يجب وجود كلمة مرور معرفة مسبقًا + قفل تلقائي بعد خمول + تغيير كلمة المرور. المصدر: EV-003 (E1). مؤشرات داخلية إضافية: EV-024.
- **Actual behavior and evidence IDs:** التطبيق يبدأ مباشرة إلى Dashboard (`EV-001`, `EV-004`). توجد فقط مفاتيح prefs ومسارات/نصوص قفل بدون شاشة/منطق (`EV-024`). إعداد auto-lock محفوظ لكن لا يوجد enforcement (`EV-020`).
- **Business/user impact:** أي شخص يصل للجهاز يمكنه فتح بيانات الحملات والمالية والمستندات دون عائق.
- **Recommendation:** تنفيذ شاشة قفل/Pin فعلية، تخزين/تحقق كلمة المرور، تفعيل مهلة خمول مرتبطة بالإعداد، وربطها بدورة حياة التطبيق.
- **Acceptance criteria / verification scenario:** SCN-001: فتح التطبيق يعرض شاشة قفل. SCN-002: إدخال كلمة خاطئة يرفض، الصحيحة يسمح بالدخول. SCN-003: بعد مدة الخمول المحددة تعود شاشة القفل.
- **Decision owner or dependency:** مالك المنتج/الأمن الوظيفي.

### FND-002 — استعادة النسخة الاحتياطية تعتمد مسارًا ثابتًا وغير قابل للاختيار

- **Classification:** Confirmed defect (static) / functional gap
- **Severity:** Critical
- **Confidence:** High
- **Remediation priority:** P0 — Immediate
- **Affected capability / requirement / actor / workflow:** CAP-011, FR-032, WF-004, ACT-001
- **Expected behavior and authoritative source:** ميزة 13 تتطلب استيراد/استعادة قاعدة البيانات (`EV-003`).
- **Actual behavior and evidence IDs:** زر الاستعادة يمرر دائمًا `'local_backup.db'` (`EV-023`, settings page). الدالة تنسخ من `filePath` إلى DB ثم تعيد الفتح (`EV-022/023` datasource). لا يوجد منتقي ملفات.
- **Business/user impact:** المستخدم قد يعتقد أنه استعاد نسخة احتياطية بينما العملية تستهدف ملفًا ثابتًا غالبًا غير موجود/غير مقصود؛ خطر فقدان ثقة أو فقدان بيانات عند سوء الاستخدام.
- **Recommendation:** استخدام file picker، عرض تأكيد واضح قبل الاستبدال، التحقق من سلامة الملف، وأخذ نسخة أمان تلقائية قبل الاستعادة.
- **Acceptance criteria / verification scenario:** SCN-040: المستخدم يختار ملف `.db` صالح وتتم الاستعادة بعد تأكيد. ملف غير صالح يعرض خطأ ولا يفسد القاعدة الحالية.
- **Decision owner or dependency:** مالك المنتج؛ قرار UX لاختيار الملف.

### FND-003 — تعارض نوع مادة الشراء بين واجهة المستخدم وقيد قاعدة البيانات

- **Classification:** Confirmed defect (static)
- **Severity:** High
- **Confidence:** High
- **Remediation priority:** P1 — Before next release
- **Affected capability / requirement / actor / workflow:** CAP-008, FR-024, FR-025, BR-004, WF-003
- **Expected behavior and authoritative source:** تسجيل عملية شراء يجب أن يُحفظ بنجاح لنوع المادة الذي يختاره المستخدم (`EV-003` ميزة 07).
- **Actual behavior and evidence IDs:** UI تقدم `سجاد/عازل/غراء/أخرى` وتخزن النص العربي كما هو (`EV-018`). جدول purchases يقبل فقط `carpet, insulation, glue` عبر CHECK (`EV-019`).
- **Business/user impact:** حفظ المشتريات سيُفشل أو يتصرف بشكل غير متسق لمعظم القيم المختارة من الواجهة؛ هذا يكسر قدرة محاسبية أساسية.
- **Recommendation:** توحيد نموذج القيم (enum/map) بين UI وDB والترحيل الآمن للبيانات.
- **Acceptance criteria / verification scenario:** SCN-030: حفظ شراء لكل خيار متاح ينجح ويُعاد عرضه بنفس المعنى.
- **Decision owner or dependency:** مالك المنتج لتسمية المواد المعتمدة.

### FND-004 — قدرات CRUD حرجة معلنة غير مكتملة من واجهة المستخدم

- **Classification:** Functional gap
- **Severity:** High
- **Confidence:** High
- **Remediation priority:** P1 — Before next release
- **Affected capability / requirement / actor / workflow:** CAP-003,CAP-005,CAP-009, FR-007,FR-016,FR-017,FR-018,FR-028
- **Expected behavior and authoritative source:** `docs/features.md` يعلن CRUD للمهام/العمال/الناقلين/المتبرعين وربط المتبرعين بالمهام (`EV-003`).
- **Actual behavior and evidence IDs:** حملات: عرض فقط (`EV-009`) رغم وجود usecases (`EV-010`). عمال: إضافة وعرض فقط (`EV-015`). ناقلون: عرض فقط (`EV-015`). متبرعون: تبويب placeholder (`EV-015`) رغم وجود طبقة domain/data (`EV-010`).
- **Business/user impact:** لا يمكن للمستخدم إدارة البيانات الأساسية عبر التطبيق، ما يمنع اكتمال دورة العمل الميدانية.
- **Recommendation:** إكمال نماذج إنشاء/تعديل/حذف وربطها بالتنقل والصلاحيات المناسبة، ثم اختبار سيناريوهات CRUD end-to-end.
- **Acceptance criteria / verification scenario:** SCN-008/017/018/019/034.
- **Decision owner or dependency:** مالك المنتج.

### FND-005 — الإعدادات تُحفظ لكن لا تُطبّق على سلوك التطبيق

- **Classification:** Functional gap
- **Severity:** High
- **Confidence:** High
- **Remediation priority:** P1 — Before next release
- **Affected capability / requirement / actor / workflow:** CAP-011, FR-033, FR-034
- **Expected behavior and authoritative source:** تغيير الثيم/اللغة/العملة/الإشعارات/القفل يجب أن ينعكس على سلوك التطبيق (`EV-003` ميزة 13).
- **Actual behavior and evidence IDs:** Settings تحفظ في SharedPreferences (`EV-020`). لكن `MaterialApp` يثبت `themeMode: ThemeMode.light` وlocale عربي (`EV-021`). لا يوجد استخدام واضح لـcurrency/isAutoLockEnabled/notificationsEnabled خارج التخزين/العرض.
- **Business/user impact:** المستخدم يحصل على انطباع خاطئ بأن الإعداد تغيّر بينما السلوك الحقيقي لا يتغير.
- **Recommendation:** ربط الإعدادات بـstate management على مستوى app (theme/locale)، وإضافة منطق فعلي للقفل/الإشعارات/العملة.
- **Acceptance criteria / verification scenario:** SCN-041/042: تغيير الثيم/اللغة ينعكس بعد الحفظ/إعادة التشغيل حسب السياسة المحددة.
- **Decision owner or dependency:** قرار منتج حول اللغات/العملات المدعومة فعليًا.

### FND-006 — النسخ الاحتياطي المحلي لا يحقق متطلب "تصدير/مشاركة/اختيار ملف" المعلن

- **Classification:** Functional gap
- **Severity:** High
- **Confidence:** Medium
- **Remediation priority:** P1 — Before next release
- **Affected capability / requirement / actor / workflow:** CAP-011, FR-031
- **Expected behavior and authoritative source:** `docs/features.md` يذكر تصدير/استيراد ملف قاعدة البيانات (`EV-003`).
- **Actual behavior and evidence IDs:** النسخ ينشئ ملفًا في Documents ويعرض المسار فقط (`EV-022`). لا يوجد share picker/export UI.
- **Business/user impact:** قد لا يتمكن المستخدم الميداني من نقل النسخة الاحتياطية خارج التطبيق/الجهاز بسهولة.
- **Recommendation:** إضافة share/save-as flow، وإظهار آخر نسخ، والتحقق من نجاح النسخ.
- **Acceptance criteria / verification scenario:** SCN-039: المستخدم ينشئ نسخة ويستطيع مشاركتها/حفظها خارج مسار التطبيق.
- **Decision owner or dependency:** سياسة التخزين على Android.

### FND-007 — الإشعارات وظيفة عرض فقط بدون توليد/جدولة

- **Classification:** Functional gap
- **Severity:** High
- **Confidence:** Medium
- **Remediation priority:** P1 — Before next release
- **Affected capability / requirement / actor / workflow:** CAP-010, FR-029, FR-030
- **Expected behavior and authoritative source:** ميزة 12 تتطلب تذكيرات بالمهام غير المنجزة/المتأخرة/غير المسددين (`EV-003`).
- **Actual behavior and evidence IDs:** شاشة الإشعارات تقرأ/تعلّم/تحذف السجلات فقط (`EV-016`)، وdatasource لا ينشئ إشعارات (`EV-026`). لا دليل على scheduler/trigger.
- **Business/user impact:** لن تظهر إشعارات عملية إلا إذا أُدخلت يدويًا بآلية غير موجودة.
- **Recommendation:** تعريف قواعد توليد الإشعارات، مصدرها، توقيتها، ومنع التكرار، وربطها بـlocal notifications إن كان مطلوبًا.
- **Acceptance criteria / verification scenario:** SCN-037/038.
- **Decision owner or dependency:** مالك المنتج لتحديد قواعد التذكير.

### FND-008 — تدفق التوثيق الإعلامي ليس كاميرا/معرض/علامة مائية فعليًا

- **Classification:** Functional gap
- **Severity:** Medium
- **Confidence:** High
- **Remediation priority:** P2 — Planned
- **Affected capability / requirement / actor / workflow:** CAP-007, FR-022, FR-023
- **Expected behavior and authoritative source:** ميزة 10: صور/فيديو + علامة مائية + معرض + مشاركة واتساب (`EV-003`).
- **Actual behavior and evidence IDs:** Add dialog يطلب مسار ملف/رابط وتعليق يدويًا (`EV-017`). حالات "معتمد/ملاحظة فنية" مشتقة mock من النص (`EV-017`). لا watermark/share واضح في التدفق (`EV-029`).
- **Business/user impact:** لا يصلح للتوثيق الميداني السريع؛ البيانات المعروضة قد تكون مضللة.
- **Recommendation:** دمج image_picker/camera/gallery، حفظ مسار محلي آمن، توليد watermark فعلي، وتمكين مشاركة.
- **Acceptance criteria / verification scenario:** SCN-026/027/028.
- **Decision owner or dependency:** متطلبات أذونات Android والتخزين.

### FND-009 — بيانات لوحة/قوائم تحتوي قيمًا ثابتة أو مضللة

- **Classification:** Unverified risk / confirmed misleading behavior (static)
- **Severity:** Medium
- **Confidence:** Medium
- **Remediation priority:** P2 — Planned
- **Affected capability / requirement / actor / workflow:** CAP-002,CAP-003, FR-005, FR-006
- **Expected behavior and authoritative source:** الإحصاءات يجب أن تعكس بيانات حقيقية (`EV-003` ميزة Dashboard).
- **Actual behavior and evidence IDs:** Missions page header يعرض قيم ثابتة (15,400/8,200/7,200) (`EV-009`). Dashboard overview يعرض "5.0 (0 missions)" للعمال (`EV-015/overview code`). Statistics datasource يربط `inProgress` بـ`delayed_tasks` (`EV-025`).
- **Business/user impact:** قرارات إدارية خاطئة مبنية على مؤشرات غير دقيقة.
- **Recommendation:** إزالة القيم الثابتة، تعريف معنى delayed فعليًا، وربط المؤشرات باستعلامات موثقة.
- **Acceptance criteria / verification scenario:** SCN-006: القيم تتغير وفق بيانات DB فعلية.
- **Decision owner or dependency:** تعريف KPI.

### FND-010 — عدم وجود مسارات وظيفية للتقارير/التكاليف/التبرعات/المعاملات رغم وجود schema/usecases

- **Classification:** Functional gap
- **Severity:** High
- **Confidence:** High
- **Remediation priority:** P1 — Before next release
- **Affected capability / requirement / actor / workflow:** CAP-009,CAP-012, FR-019,FR-027,FR-028,FR-035
- **Expected behavior and authoritative source:** features 01/02/03/06/11 تتطلب تفاصيل/كشوف/تقدير تكاليف/تقارير (`EV-003`).
- **Actual behavior and evidence IDs:** توجد entities/repositories/usecases/tables (`EV-006`,`EV-010`,`EV-007`) لكن لا صفحات/تنقل فعلي؛ router معطل (`EV-027`).
- **Business/user impact:** جزء كبير من قيمة المنتج (المالية والتقارير) غير قابل للاستخدام.
- **Recommendation:** تحديد MVP flows وربط الشاشات بالـusecases الموجودة أو إخفاء الميزات غير الجاهزة.
- **Acceptance criteria / verification scenario:** SCN-020/033/034/044.
- **Decision owner or dependency:** مالك المنتج.

### FND-011 — التغطية الاختبارية شبه معدومة وغير منفذة

- **Classification:** Traceability gap / unverified risk
- **Severity:** Medium
- **Confidence:** High
- **Remediation priority:** P2 — Planned
- **Affected capability / requirement / actor / workflow:** جميع القدرات
- **Expected behavior and authoritative source:** لا يوجد معيار اختبار معلن في المستودع؛ كحد أدنى يجب توفر تحقق للسيناريوهات الحرجة (audit evidence rule).
- **Actual behavior and evidence IDs:** يوجد اختباران فقط تحت `test/features/...` (`EV-028`) ولم يتم تشغيلهما.
- **Business/user impact:** احتمالية مرتفعة لانحدارات غير مكتشفة في التدفقات الأساسية.
- **Recommendation:** إضافة اختبارات وحدة/Widget/Integration للـCRUD، شراء/نسخ احتياطي/تحديث حالة، وتشغيلها في CI.
- **Acceptance criteria / verification scenario:** سجل تنفيذ اختبارات يثبت سيناريوهات SCN الحرجة.
- **Decision owner or dependency:** فريق التطوير.

### FND-012 — README والهوية التشغيلية غير مكتملة

- **Classification:** Informational
- **Severity:** Low
- **Confidence:** High
- **Remediation priority:** P3 — Backlog
- **Affected capability / requirement / actor / workflow:** جميع القدرات
- **Expected behavior and authoritative source:** README يجب أن يصف كيفية تشغيل وبناء وفحص المنتج.
- **Actual behavior and evidence IDs:** README قالب Flutter افتراضي (`EV-030`).
- **Business/user impact:** صعوبة onboarding والتحقق.
- **Recommendation:** توثيق المتطلبات، أوامر التشغيل، البنية، وحالة الميزات.
- **Acceptance criteria / verification scenario:** README يتيح لمطور جديد تشغيل التطبيق والاختبارات.
- **Decision owner or dependency:** فريق التطوير.

### FND-013 — غياب توحيد العملة/اللغة مقابل الإعدادات والبيانات

- **Classification:** Requirement gap / functional gap
- **Severity:** Medium
- **Confidence:** Medium
- **Remediation priority:** P2 — Planned
- **Affected capability / requirement / actor / workflow:** CAP-011,CAP-008,CAP-003
- **Expected behavior and authoritative source:** features.md تنص "العملة متعددة (اليمني افتراضي)" و"العربية فقط" مع إمكانية تغيير إعدادات العملة (`EV-003`).
- **Actual behavior and evidence IDs:** الإعداد الافتراضي العملة SAR (`EV-020`)، app locale ثابت عربي (`EV-021`)، UI purchases تعرض "ر.س" ثابت (`EV-018`)، لا يوجد حقل عملة مهمة في UI.
- **Business/user impact:** تضارب مالي/عرضي للمستخدمين خارج سياق SAR.
- **Recommendation:** تعريف سياسة العملة (افتراضي، لكل مهمة، عرض فقط) وتطبيقها متسقًا.
- **Acceptance criteria / verification scenario:** SCN-041/031.
- **Decision owner or dependency:** قرار منتج.

### FND-014 — حالة "inProgress" تُحسب كمتأخر في الإحصاءات

- **Classification:** Confirmed defect (static logic)
- **Severity:** Medium
- **Confidence:** Medium
- **Remediation priority:** P2 — Planned
- **Affected capability / requirement / actor / workflow:** CAP-002, FR-005
- **Expected behavior and authoritative source:** لوحة التحكم يجب أن تعرض مؤشرات دقيقة (EV-003).
- **Actual behavior and evidence IDs:** statistics datasource يحسب `delayed_tasks` من `task_status = 'inProgress'` (`EV-025`).
- **Business/user impact:** تضخيم عدد المهام المتأخرة.
- **Recommendation:** إضافة تعريف صريح للتأخير (تاريخ مستهدف/مدة) أو تسمية المؤشر "قيد التنفيذ".
- **Acceptance criteria / verification scenario:** SCN-006.
- **Decision owner or dependency:** تعريف KPI.

### FND-015 — usecases/مكونات ميتة وعدم اتصال كامل للوظائف

- **Classification:** Informational
- **Severity:** Low
- **Confidence:** High
- **Remediation priority:** P3 — Backlog
- **Affected capability / requirement / actor / workflow:** جميع القدرات
- **Expected behavior and authoritative source:** لا مصدر إلزامي؛ أفضل ممارسة تتبع.
- **Actual behavior and evidence IDs:** router معلق (`EV-027`)، DI يسجل جزءًا فقط (`EV-007`)، طبقات domain/data موجودة لقدرات بلا UI (`EV-010`).
- **Business/user impact:** صعوبة صيانة وزيادة فجوة بين "موجود في الكود" و"قابل للاستخدام".
- **Recommendation:** تنظيف/ربط المسارات أو وضع علامات feature flags واضحة.
- **Acceptance criteria / verification scenario:** مصفوفة تتبع تُظهر لكل قدرة UI/Usecase/Data.
- **Decision owner or dependency:** فريق التطوير.

## 9. Business Rules and Validation Review

| Rule ID | Rule / invariant | Authoritative source | Enforcement location | Verification evidence | Status / open decision |
| --- | --- | --- | --- | --- | --- |
| BR-001 | حالات Mission محددة بـ7 قيم | EV-008, EV-006 | enum + DB CHECK | E2 فقط | Verified as implemented constraint; workflow completeness Not Assessed. |
| BR-002 | حالة مهمة المسجد pending/inProgress/completed | EV-006, EV-011 | DB CHECK + UI buttons | E2 فقط | Partially verified by static review. |
| BR-003 | قيود NOT NULL/CHECK/FK في الجداول | EV-006 | SQLite schema | E2 فقط | Implemented — Not Verified at runtime. |
| BR-004 | مادة الشراء يجب أن تكون متوافقة بين UI وDB | EV-003, EV-018, EV-019 | UI + DB CHECK | E2 فقط | Confirmed defect/conflict. |
| BR-005 | استعادة النسخ يجب أن تتم من ملف يحدده المستخدم | EV-003, EV-023 | UI hardcoded path | E2 فقط | Gap/defect. |
| BR-006 | الإعدادات يجب أن تؤثر على السلوك (theme/lock/currency) | EV-003, EV-020, EV-021 | SharedPreferences only | E2 فقط | Gap. |
| BR-007 | منع تكرار تعيين عامل لنفس المهمة | EV-006 (UNIQUE mission_task_id,worker_id) | DB UNIQUE | E2 فقط | Implemented — Not Verified. |
| BR-008 | المبالغ/الكميات غير سالبة | EV-006 | DB CHECKs | E2 فقط | Implemented — Not Verified. |

## 10. Workflow, State, and Transition Review

| Workflow / entity | Current state or transition | Expected rule/source | Evidence | Gap / status |
| --- | --- | --- | --- | --- |
| WF-001 Mission | Enum يحتوي 7 حالات لكن لا UI انتقال | docs/features.md ميزة 04 تتضمن 8 حالات مسماة أعماليًا | EV-003, EV-008, EV-009 | Partially Implemented / naming mismatch + missing transitions. |
| WF-002 MissionTask | pending → inProgress → completed عبر أزرار التفاصيل | حالة تفريش مسجد (ميزة 05/09) | EV-011, EV-012 | Implemented — Not Verified; لا تحقق من شروط مسبقة. |
| WF-003 Purchase | إنشاء/تعديل/حذف شراء | ميزة 07 | EV-018, EV-019 | Partially Implemented; تعارض نوع المادة. |
| WF-004 Backup/Restore | Backup ينسخ ملف؛ Restore من مسار ثابت | ميزة 13 تصدير/استيراد | EV-022, EV-023 | Partially Implemented / defective restore UX. |
| WF-005 Notifications | قراءة/حذف فقط | ميزة 12 تذكيرات | EV-016, EV-026 | Not Implemented generation. |

## 11. Roles, Permissions, and Data Scope Review

| Actor / role | Allowed action and scope | Enforcement point | Evidence | Gap / status |
| --- | --- | --- | --- | --- |
| ACT-001 مستخدم التطبيق | يجب أن يكون الدخول محميًا بكلمة مرور | لا يوجد | EV-001, EV-004, EV-024 | Not Implemented (Critical). |
| ACT-001 مستخدم التطبيق | الوصول لكل البيانات المحلية دون أدوار متعددة | ضمني من عدم وجود auth model | EV-004, EV-005, EV-006 | Not Assessed as business decision; no RBAC implemented. |
| ACT-003/004/005 | كيانات بيانات وليست حسابات مستخدمين | schema/UI | EV-006, EV-015 | Not Applicable as login actors. |

## 12. Exceptions and Recovery Scenarios

| Scenario ID | Failure / boundary condition | Expected result and source | Observed result | Evidence | Status |
| --- | --- | --- | --- | --- | --- |
| SCN-003 | خمول التطبيق | قفل تلقائي (features 00) | لا منطق قفل | EV-003, EV-020 | Not Implemented |
| SCN-030 | حفظ شراء بمادة "سجاد" | حفظ ناجح أو mapping صحيح | UI تستخدم "سجاد" بينما DB تقبل carpet فقط | EV-019 | Confirmed defect (static) |
| SCN-040 | استعادة بدون اختيار ملف | يجب اختيار ملف صالح | مسار ثابت `local_backup.db` | EV-023 | Confirmed defect (static) |
| SCN-023b | تعيين نفس العامل مرتين | رفض واضح | DB UNIQUE موجود، UI لا تعرض معالجة خاصة | EV-006, EV-013 | Implemented — Not Verified |
| SCN-026b | إضافة وسائط بمسار غير موجود | تحقق/معاينة/خطأ مفهوم | يقبل نص مسار حر | EV-017 | Unverified risk |
| SCN-031b | ملخص مالي دون ميزانية/مشتريات | عرض آمن/قيم صفر واضحة | يعتمد استعلامات؛ غير مختبر | EV-018, EV-025 | Not Assessed |

## 13. Reports, Outputs, and Notifications

- **Outputs reviewed:** Dashboard cards، قوائم الحملات/المساجد/العمال/الإشعارات/المشتريات، ملف backup، SnackBars.
- **Source-to-output consistency:** توجد مؤشرات غير متسقة/ثابتة (FND-009, FND-014). لا توجد تقارير PDF/Excel/مشاركة واتساب رغم وجود تبعيات ونصوص.
- **Trigger / recipient / delivery evidence:** الإشعارات المحلية غير مولدة؛ لا دليل trigger/recipient/delivery.
- **Gaps and limitations:** CAP-012 Not Implemented، CAP-010 جزئي.

## 14. Functional Integration Review

| Integration ID | Source → target | Contract / mapping | Duplicate/replay behavior | Failure/recovery | Evidence / status |
| --- | --- | --- | --- | --- | --- |
| INT-001 | Flutter app → SQLite | Tables/FKs/CHECKs | UNIQUE لبعض الروابط | DB exceptions mapped to Failure | EV-006, EV-010; Implemented — Not Verified |
| INT-002 | App → SharedPreferences | JSON settings key | last write wins | لا معالجة تعارض | EV-020; Partial |
| INT-003 | App → filesystem/share | copy DB / (share_plus dep) | backup timestamp name | restore hardcoded path | EV-022,EV-023; defective |
| INT-004 | App → image picker/camera | dependency only | N/A | لا UI permissions/flow | EV-002,EV-017; Not Implemented |
| INT-005 | App → local notifications | dependency only | N/A | لا scheduling | EV-002,EV-026; Not Implemented |
| INT-006 | App → phone dialer | `url_launcher` tel: | N/A | canLaunchUrl check | EV-015; Implemented — Not Verified |

## 15. Usability and User Journey Observations

- التطبيق عربي RTL بشكل افتراضي وهذا متسق مع الهدف المعلن.
- يوجد تشتت تنقل: Dashboard موجود في control وexecution؛ Router مركزي معطل؛ بعض الأزرار تفتح صفحات عبر MaterialPageRoute مباشرة.
- شاشة الإعدادات تعرض عناصر ثابتة (اللغة العربية السعودية، SAR، بريد ملف شخصي) بدون تدفق فعلي.
- Media gallery تطلب "مسار الملف" يدويًا — غير مناسب لمستخدم ميداني.
- هذه ملاحظات قابلية استخدام؛ لا تعتبر كلها عيوب منطق أعمال، لكنها تؤثر على قابلية إنجاز السيناريوهات.

## 16. Prioritized Remediation Roadmap

| Priority | Finding ID | Required action | Decision owner | Dependencies | Verification / acceptance criteria |
| --- | --- | --- | --- | --- | --- |
| P0 | FND-001 | تنفيذ قفل الدخول/الخمول | Product owner | سياسة كلمة المرور | SCN-001..003 |
| P0 | FND-002 | إصلاح استعادة النسخ باختيار ملف وتأكيد آمن | Product/Dev | file picker UX | SCN-040 |
| P1 | FND-003 | توحيد قيم مادة الشراء UI/DB | Product/Dev | migration decision | SCN-030 |
| P1 | FND-004 | إكمال CRUD الأساسي وربط الشاشات | Product/Dev | MVP scope | SCN-008/017/018/019/034 |
| P1 | FND-005 | تطبيق الإعدادات فعليًا أو تقليلها | Product/Dev | settings policy | SCN-041/042 |
| P1 | FND-006 | تصدير/مشاركة النسخة الاحتياطية | Dev | Android storage/share | SCN-039 |
| P1 | FND-007 | تنفيذ توليد الإشعارات/جدولتها | Product/Dev | business rules | SCN-037/038 |
| P1 | FND-010 | ربط التقارير/التكاليف/المعاملات أو إخفاؤها | Product | scope decision | SCN-020/033/034/044 |
| P2 | FND-008 | توثيق وسائط فعلي بالكاميرا والمعرض | Dev | permissions | SCN-026..028 |
| P2 | FND-009 | إزالة القيم الثابتة وتصحيح KPIs | Dev/Product | KPI definitions | SCN-006 |
| P2 | FND-011 | إضافة اختبارات قابلة للتنفيذ | Dev | CI/setup | test run evidence |
| P2 | FND-013 | توحيد سياسة العملة/اللغة | Product | domain decision | SCN-031/041 |
| P2 | FND-014 | تصحيح تعريف التأخير | Product | KPI definition | SCN-006 |
| P3 | FND-012 | تحديث README | Dev | none | onboarding check |
| P3 | FND-015 | تنظيف المكونات الميتة/التوجيه | Dev | none | traceability matrix |

## 17. Open Business Decisions and Unknowns

| Decision ID | Question / conflicting sources | Impact | Required owner | Evidence needed | Interim treatment |
| --- | --- | --- | --- | --- | --- |
| DEC-001 | ما هي سياسة العملة الافتراضية؟ docs تقول يمني افتراضي، الكود الافتراضي SAR. | تأثير مالي وعرضي | Product owner | قرار معتمد | Reported as conflict (FND-013). |
| DEC-002 | هل التطبيق عربي فقط أم متعدد اللغات؟ docs تقول العربية فقط، الإعدادات تعرض لغة/تبديل theme. | نطاق التنفيذ | Product owner | قرار معتمد | Considered Arabic-first as implemented. |
| DEC-003 | ما هي حالات حملة التفريش المعتمدة؟ docs تذكر 8 حالات مسماة، enum يحتوي 7. | تتبع workflow | Product owner | قائمة حالات رسمية | Used enum as implemented source; flagged mismatch. |
| DEC-004 | هل يلزم watermark/مشاركة واتساب/تقارير PDF-Excel في MVP؟ | نطاق كبير | Product owner | خطة إصدار | Marked Not Implemented against declared docs. |
| DEC-005 | ما معنى "متأخر" في المهام؟ | KPI dashboard | Product/ops | تعريف زمني | Marked misleading logic. |
| DEC-006 | هل الاستعادة يجب أن تستبدل DB مباشرة أم بعد معاينة/نسخة أمان؟ | سلامة بيانات | Product/Dev | سياسة نسخ احتياطي | P0 recommendation. |

## 18. Functional Readiness Verdict

**Verdict:** `Not Functionally Ready`

**Rationale and exact scope boundary:**

- **Demonstrably supported capabilities (static evidence only):** CAP-003/04/05/06/08/10/11 أجزاء عرض/تحرير محدودة (قوائم، تحديث حالة مهمة، تعيين عامل، إضافة مسجد/عامل/مشتريات، قراءة/حذف إشعارات، حفظ إعدادات، نسخ ملف DB).
- **Partially supported capabilities:** CAP-002,CAP-003,CAP-004,CAP-005,CAP-006,CAP-007,CAP-008,CAP-010,CAP-011.
- **Implemented but not verified:** CAP-002 جزئيًا وأي سلوك CRUD/DB ظهر في المصدر (لا دليل تشغيل).
- **Missing capabilities:** CAP-001، CAP-009 UI/flow، CAP-012، وأجزاء كبيرة من الميزات المعلنة في docs/features.md.
- **Blocked / not assessed scope:** السلوك وقت التشغيل على Android، الأذونات، الكاميرا/المعرض، الإشعارات المحلية، مشاركة الملفات، أداء/استقرار، واختبارات غير مُشغلة.
- **Critical and high-priority blockers:** FND-001, FND-002, FND-003, FND-004, FND-005, FND-006, FND-007, FND-010.
- **Accepted residual risks and approving owner:** لا يوجد قبول مخاطر موثق.
- **Required next verification:** تشغيل التطبيق على جهاز Android، تنفيذ سيناريوهات SCN-001..046، تشغيل `flutter analyze` و`flutter test`، اختبار backup/restore فعليًا، اختبار إنشاء شراء بكل نوع مادة، واختبار توليد الإشعارات.

**Boundary statement:** هذا الحكم يخص الجاهزية الوظيفية فقط ضمن حدود المراجعة الثابتة. ليس signoff إنتاجي ولا شهادة على الأمان، الأداء، الخصوصية، التوافق، النشر، أو السلامة التشغيلية.
