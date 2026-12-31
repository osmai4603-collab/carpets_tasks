# التقييم المرجعي لواجهة وتجربة المستخدم وتحليل الأسباب الجذرية (UI/UX Baseline Assessment & RCA)

- **الخطة:** `PLAN-CARPETS-UIUX-REMEDIATION` (`docs/plans/ui_ux_remediation_2026-12-31/`)
- **الحزمة:** `WP-UIUX-BASE-001` (`WAVE-001`)
- **التاريخ:** `2027-01-01`
- **الدور النشط:** Independent Software Architecture Auditor / Design System & Tokens Auditor / Usability Heuristics Auditor
- **المهارات المطبقة:** `architecture-auditor`, `design-system-tokens-auditor`, `usability-heuristics-auditor`
- **الحالة المرجعية:** خط أساس موثق بالأدلة قبل بدء تعديلات الكود في `lib/` أو مخطط SQLite.

---

## 1. الملخص التنفيذي

يعمل تطبيق `carpets_tasks` بمعمارية **Offline-First** تعتمد على **Clean Architecture + BLoC/Cubit + SQLite** (إصدار المخطط `_version = 22`). أظهر الفحص المرجعي الموثق بالأدلة أن معظم عيوب الواجهة وتجربة المستخدم تعود إلى أسباب جذرية متكررة على مستوى التطبيق كله وليست مجرد أعراض في شاشات منفردة:

1. **تعطل نظام التوجيه المركزي (`AppRouter`)** وتفرق التنقل عبر `Navigator.push`.
2. **عيوب تباين ورموز تصميم في `AppTheme`** (أيقونات `AppBar` بلون `onPrimary` فوق خلفية `surface`، وحدود بطاقات بشفافية `0.3`)، بالإضافة إلى **444** استخداماً مرشحاً لـ `Colors.` داخل `lib/features/`.
3. **استخدام `showDialog` لبعض تدفقات النماذج** بدلاً من صفحات نماذج مستقلة (`DEC-UIUX-003`).
4. **فرض `Directionality(textDirection: TextDirection.rtl)` يدوياً في 5 صفحات** مع عنوان ثابت بالعربية في `lib/app.dart`.
5. **شريط تنقل سفلي محصور بارتفاع `60px`** في `dashboard_page.dart`.
6. **تعدد العملات موجود فعلياً في قاعدة البيانات (`v21/v22`)** لكن توجد **4** استخدامات متبقية لـ `localization.currencyRial` في واجهات المشتريات والموارد.
7. **غياب جدول `mosque_personnel`**؛ حيث لا يزال `MosquesTable` يخزن `imam_name` و`imam_phone` كأعمدة مفردة على `mosques` (يتطلب ترحيل `v23+` مع توافق استعادة `v16..v22`).
8. **إعادة بناء `MaterialApp` بالكامل عند تغيير الإعدادات** عبر `AppSettingsScope.of(context).apply(state.settings)` داخل `AnimatedBuilder` في `lib/app.dart`.

---

## 2. جرد خط الأساس (`BASE-###`)

| المعرف | المجال | الملف / المرجع | الحالة الملاحظة |
| --- | --- | --- | --- |
| `BASE-001` | التوجيه والتنقل | `lib/core/routing/app_router.dart` | الملف معلّق بالكامل (Lines 1–145) ولا يُستخدم لتوجيه الشاشات. |
| `BASE-002` | الثيم والرموز التصميمية | `lib/core/theme/app_theme.dart` | `appBarTheme.iconTheme` يستخدم `colorScheme.onPrimary` فوق `backgroundColor: colorScheme.surface` (Line 42)؛ `cardTheme` يستخدم `outlineVariant.withValues(alpha: 0.3)` (Line 52)؛ `inputDecorationTheme` يستخدم `AppRadius.borderRadiusMedium` وحشوة `16x16` (Lines 60–82). |
| `BASE-003` | الألوان المباشرة | `lib/features/` | `studio_grep` رصد `444` تطابقاً لـ `Colors.` (منها ألوان ثابتة مخالفة لـ `ui_standards.md` مثل `Colors.deepOrange`, `Colors.orange`, `Colors.amber`, `Colors.indigo`, `Colors.teal`, `Colors.grey` في `missions_page.dart` Lines 53–67، و`Colors.black` / `Colors.white` / `Colors.grey` في `assign_workers_page.dart` و`dashboard_page.dart`). |
| `BASE-004` | النماذج المنبثقة | `lib/features/execution/presentation/pages/assign_workers_page.dart`, `lib/features/finances/presentation/pages/purchases_list_page.dart` | استدعاءات `showDialog(` موجودة في `assign_workers_page.dart` (Lines 591, 665, 700) و`purchases_list_page.dart` (Line 530). |
| `BASE-005` | نموذج المساجد | `lib/core/tables/mosques_table.dart` | يحتوي على عمودي `imam_name` و`imam_phone` مفردين دون جدول `mosque_personnel`. |
| `BASE-006` | الاتجاهية والتوطين | `lib/app.dart` + 5 صفحات | عنوان ثابت `'إدارة سجاد المساجد'` في `lib/app.dart` (Line 213). فرض `Directionality(` يدوياً في: `missions_page.dart:113`, `purchase_form_page.dart:176`, `add_transporter_page.dart:121`, `add_worker_page.dart:98`, `resources_page.dart:85`. |
| `BASE-007` | شريط التنقل | `lib/features/execution/presentation/pages/dashboard_page.dart` | `NavigationBar` محصور داخل `SizedBox(height: 60)` (Lines 68–70). |
| `BASE-008` | إعادة تحميل الإعدادات | `lib/app.dart`, `lib/features/control/presentation/pages/settings_page.dart`, `lib/features/control/presentation/cubit/settings_cubit.dart` | `settings_page.dart:168` يستدعي `AppSettingsScope.of(context).apply(state.settings)` الذي يستدعي `notifyListeners()` فيعيد بناء `MaterialApp` بالكامل في `lib/app.dart:206–224`. |
| `BASE-009` | العملات وSQLite | `lib/core/database/sqlite_service.dart` | `_version = 22` (Line 32)، يحتوي بالفعل على `_createCurrenciesTable(db)` (Line 304) و`migrateCurrencyRules(db)` (Line 1442) وقيود منع خلط العملات في التخصيصات (Line 412). |
| `BASE-010` | العملة الثابتة في الواجهة | `purchase_form_page.dart`, `purchases_list_page.dart`, `resources_page.dart` | استخدام `localization.currencyRial` في: `purchase_form_page.dart:383`, `purchases_list_page.dart:465`, `purchases_list_page.dart:471`, `resources_page.dart:659`. |

---

## 3. سجل المشكلات والأسباب الجذرية (`ISSUE-###`)

| المعرف | الأولوية | الشدة | المجال / المالك الأساسي | السبب الجذري | الدليل المرجعي | القرار / المتطلب | الأثر على Light/Dark وRTL/LTR |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `ISSUE-001` | P0 | High | `architecture-auditor` | تعطيل `AppRouter` وتفرق التنقل عبر `Navigator.push` | `BASE-001` (`app_router.dart:1-145`) | `DEC-UIUX-003` / `REQ-UIUX-003` | يمنع توحيد صفحات النماذج المستقلة والحفاظ على سياق التنقل. |
| `ISSUE-002` | P0 | High | `design-system-tokens-auditor` | تعارض ألوان `appBarTheme.iconTheme` (`onPrimary` فوق `surface`) وضعف تمييز حدود البطاقات في Dark Mode | `BASE-002` (`app_theme.dart:42,52`) | `DEC-UIUX-006` / `REQ-UIUX-002` | يضعف تباين أيقونات `AppBar` في Light/Dark ووضوح البطاقات في Dark. |
| `ISSUE-003` | P1 | High | `design-system-tokens-auditor` | استخدام ألوان مباشرة `Colors.*` في صفحات الميزات مخالفة لـ `ui_standards.md` | `BASE-003` (`missions_page.dart:53-67`, `assign_workers_page.dart:92,146,323`) | `DEC-UIUX-006` / `REQ-UIUX-002` | يكسر اتساق الوضع الداكن ويمنع إدارة الهوية عبر `ColorScheme`. |
| `ISSUE-004` | P1 | Medium | `usability-heuristics-auditor` | اعتماد `showDialog` لبعض عمليات الإدخال والتعيين بدلاً من صفحات مستقلة | `BASE-004` (`assign_workers_page.dart:591,665,700`, `purchases_list_page.dart:530`) | `DEC-UIUX-003` / `REQ-UIUX-003` | يحدّ من مساحة النموذج وإمكانية الاستخدام على الشاشات الصغيرة. |
| `ISSUE-005` | P1 | Medium | `architecture-auditor` | تخزين `imam_name` و`imam_phone` كأعمدة مفردة في `mosques` دون جدول `mosque_personnel` | `BASE-005` (`mosques_table.dart:13-14`) | `DEC-UIUX-004`, `DEC-UIUX-007` | يمنع دعم تعدد الأئمة والوكلاء لكل مسجد. |
| `ISSUE-006` | P0 | High | `usability-heuristics-auditor` | فرض `Directionality(textDirection: TextDirection.rtl)` يدوياً في 5 صفحات وعنوان ثابت بالعربية | `BASE-006` (`lib/app.dart:213`, 5 صفحات) | `DEC-UIUX-006` / `REQ-UIUX-004` | يكسر عرض الواجهة عند التبديل إلى الإنجليزية (LTR). |
| `ISSUE-007` | P1 | Medium | `usability-heuristics-auditor` | تقييد `NavigationBar` بارتفاع `60px` | `BASE-007` (`dashboard_page.dart:68-70`) | `REQ-UIUX-004` | يسبب ازدحاماً أو قصاً في تسميات التنقل الطويلة خاصة بالإنجليزية. |
| `ISSUE-008` | P1 | Medium | `architecture-auditor` | إعادة بناء `MaterialApp` بالكامل عند تحديث الإعدادات عبر `AppSettingsScope` | `BASE-008` (`lib/app.dart:206-224`, `settings_page.dart:168`) | `REQ-UIUX-005` | يؤثر على استقرار حالة الشاشات وموضع التنقل عند تغيير اللغة/الثيم. |
| `ISSUE-009` | P1 | Medium | `architecture-auditor` | استخدام `localization.currencyRial` الثابت في واجهات المشتريات والموارد رغم وجود جدول `currencies` (`v21/v22`) | `BASE-009`, `BASE-010` (`sqlite_service.dart:32,304,1442`) | `DEC-UIUX-001`, `DEC-UIUX-005` | يعرض عملة ثابتة غير مطابقة للعملة الفعلية للسجل المالي. |

---

## 4. ترتيب التنفيذ والتبعيات

1. **P2 (`WP-UIUX-DS-001`):** معالجة `ISSUE-002` و`ISSUE-003` (الثيم، تباين `AppBar`، البطاقات، وتقليص `Colors.*`).
2. **P3 (`WP-UIUX-NAV-001`):** معالجة `ISSUE-001` و`ISSUE-004` و`ISSUE-005` (تفعيل `AppRouter`، صفحات النماذج المستقلة، وترحيل `mosque_personnel` إلى `v23+`).
3. **P4 (`WP-UIUX-L10N-001`):** معالجة `ISSUE-006` و`ISSUE-007` (إزالة `Directionality` اليدوية، تعريب عنوان التطبيق، وتحسين ارتفاع/تسميات `NavigationBar`).
4. **P5 (`WP-UIUX-FUNC-001`):** معالجة `ISSUE-008` (تحسين إعادة تحميل الإعدادات دون فقدان سياق التنقل، وفحص خارطة الطريق وقائمة الحملات).
5. **P6 (`WP-UIUX-CURR-001`):** معالجة `ISSUE-009` (إزالة `currencyRial` الثابت من الواجهات وتفصيل العملة في التقارير).
6. **P7 (`WP-UIUX-AUDIT-001`):** تدقيق شامل واختبارات قبول بعد استكمال الإصلاحات.

---

## 5. حدود الفحص والملاحظات المنهجية

- تم هذا الفحص في وضع **القراءة فقط** على ملفات المشروع المصدري دون تعديل `lib/` أو قاعدة البيانات.
- عدد نتائج `Colors.` (`444`) يشمل استخدامات `colors.` من `ColorScheme` إذا لم يُميّز بحساسية حالة الأحرف في محرك البحث؛ لذا يجب في المرحلة `P2` تنفيذ جرد دقيق بحالة أحرف صارمة (`\bColors\.`) لفصل المخالفات الفعلية عن استهلاك `ColorScheme`.
- لم تُنفّذ اختبارات بصرية حية أو قياس WCAG رقمي لـ `color-contrast-auditor` ضمن هذه المرحلة (مُجدولة ضمن `P2` و`P7`).
