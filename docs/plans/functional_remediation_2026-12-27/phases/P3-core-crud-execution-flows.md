# P3 — Core CRUD & Execution Flows

## بيانات المرحلة

- **Plan ID:** `PLAN-CARPETS-FUNCTIONAL-REMEDIATION` v1.4.9
- **Phase ID:** `P3`
- **الهدف:** إكمال التدفقات الأساسية الناقصة.
- **بوابة الإغلاق/DoD:** Product+QA review
- **معيار الدخول:** P0-02 decisions DEC-003/DEC-004
- **معيار الخروج:** AC-010..AC-019 وAC-103 وAC-104 وAC-109 وAC-113 وAC-114 pass، بما فيها ترحيل route order.
- **حالة الاعتماد:** `APPROVED` — اعتماد تحقق آلي ومراجعة السجل في 2026-12-28 بعد نجاح مجموعة P3 المركزة 44/44.
- **حدود الاعتماد:** لا تغطي مجموعة P3 الآلية التحقق اليدوي على Android؛ اجتازت P5-02 اختبارات AC-105 الآلية، بينما يبقى تحقق الجهاز ضمن P5-01/P5-03.
- **المتطلبات ضمن النطاق:** REQ-003, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010, REQ-011, REQ-024
- **خارج النطاق:** Advanced reporting

## المهام

### P3-01 — Dashboard KPI correctness and duplicate screen consolidation

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-01` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-004` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** dashboard مكرر ويعرض قيم ثابتة/تعريف تأخير خاطئ؛ العملة غير موحدة.
- **الهدف:** توحيد dashboard وتصحيح KPIs مع تعريف "قيد التنفيذ" بدل "متأخر" مؤقتًا وتوحيد العملة YER.
- **النطاق المشمول:** Dashboard KPI correctness and duplicate screen consolidation
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** Dashboard موحد ومؤشرات معرفة من البيانات مع اختبارات الإحصاءات والتنقل.
- **المتطلبات:** REQ-003, REQ-017
  - `REQ-003` (FUNCTIONAL/MUST/IN_SCOPE): عرض مؤشرات Dashboard من بيانات حقيقية بتعريفات حالة واضحة.
  - `REQ-017` (FUNCTIONAL/SHOULD/IN_SCOPE): تطبيق إعدادات الثيم/اللغة/العملة المدعومة فعليًا.
- **الاعتماديات:**
  - `P0-01` (TECHNICAL) — معرفة الشاشة المعتمدة. شرط الإكمال: P0-01 done
  - `P0-02` (APPROVAL) — تعريف التأخير. شرط الإكمال: DEC-004 resolved
- **شروط التوازي:** لا يعدل app shell نفسه أثناء P2-03
- **Conflict domains:** dashboard, statistics

**معايير القبول:**

- `AC-010` (REQ-003) — لا توجد قيم KPI ثابتة مضللة في الواجهة الرئيسية.
  - تحقق: `test` | إجراء: Dashboard cards reflect repository data.
  - أدلة: E-CODE-007, E-TEST-009 | نجاح: بطاقات لوحة التحكم تعرض بيانات الإحصاءات المحمّلة من المستودع.
- `AC-011` (REQ-003) — تعريف delayed/pending/inProgress مطابق للقرار.
  - تحقق: `test` | إجراء: Statistics query and labels match approved definition.
  - أدلة: E-CODE-007, E-TEST-009 | نجاح: حالات المهام المحفوظة وتسمياتها تطابق DEC-004.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: `E-CODE-009` و`E-TEST-013`؛ اجتازت اختبارات الكميات والحالات وحدود التجاوز والتحقق بالبيانات ضمن مجموعة P3 المركزة 44/44.
- Evidence: implementation evidence is recorded in `execution-plan.json`; 12 focused tests passed. No Android device-level verification was performed.

### P3-02 — Mission create/edit form and status workflow

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-02` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `L` |
| موجة التنفيذ | `WAVE-005` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** لا يوجد CRUD UI للحملات وحالات المهمة الحالية 7 بينما القرار يعتمد 8 حالات.
- **الهدف:** إكمال CRUD حملة أساسي وتطبيق نموذج 8 حالات كما في docs مع ترحيل/توافق بيانات.
- **النطاق المشمول:** Mission create/edit/delete form and status workflow; تحديث MissionStatus enum/DB CHECK/UI labels/migration لدعم الحالات الثماني وحفظ `canceled` للتوافق.
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** CRUD للحملات ونموذج الحالات الثماني مع ترحيل يحفظ `canceled` واختبارات انتقال الحالات.
- **المتطلبات:** REQ-006, REQ-007
  - `REQ-006` (FUNCTIONAL/MUST/IN_SCOPE): تمكين CRUD وتغيير حالة الحملات من واجهة المستخدم.
  - `REQ-007` (FUNCTIONAL/SHOULD/IN_SCOPE): دعم حقول الحملة الأساسية (الاسم/الوصف/الميزانية/الحالة) ضمن MVP؛ ربط المتبرعين مؤجل.
- **الاعتماديات:**
  - `P0-02` (APPROVAL) — حالات الحملة. شرط الإكمال: DEC-003 resolved
  - `P3-01` (TECHNICAL) — توحيد مدخل الحملات. شرط الإكمال: P3-01 done
- **شروط التوازي:** Coordinate shared files per wave merge order; Run module verification before integration
- **Conflict domains:** missions-ui, campaigns-domain

**معايير القبول:**

- `AC-012` (REQ-006) — إنشاء حملة جديدة يظهر في القائمة ويُحفظ.
  - تحقق: `test` | إجراء: Create mission flow persists and lists item.
  - أدلة: E-CODE-008, E-TEST-010, E-TEST-011 | نجاح: Create mission flow persists and lists item.
- `AC-013` (REQ-006, REQ-007) — تعديل/حذف/تغيير حالة حملة يعمل.
  - تحقق: `test` | إجراء: Edit/delete/status update reflected in UI.
  - أدلة: E-CODE-008, E-TEST-010, E-TEST-011 | نجاح: Edit/delete/status update reflected in UI.
- `AC-109` (REQ-006) — نموذج حالات الحملة يدعم 8 الحالات المعتمدة ويعرضها/ينتقل بينها وفق القرار.
  - تحقق: `test` | إجراء: Verify status enum/DB/UI/migration for 8 states.
  - أدلة: E-CODE-008, E-TEST-010 | نجاح: All 8 approved statuses are available and persisted; legacy `canceled` records remain readable and writable.

**التحقق:** AC-012, AC-013, AC-109 اجتازت الاختبارات المركزة؛ تفاصيل التشغيل في [verification-log.md](../verification-log.md#p3-02--2026-12-28).

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: `E-CODE-008`, `E-TEST-010`; implementation and focused tests passed.

### P3-03 — Mission task creation flow

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-03` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `L` |
| موجة التنفيذ | `WAVE-006` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** لا يمكن إنشاء مهمة مسجد ضمن حملة من UI.
- **الهدف:** إضافة إنشاء/تعديل مهمة مسجد مرتبط بالحملة والمسجد.
- **النطاق المشمول:** Mission task creation flow
- **النطاق المستبعد:** ترتيب الزيارات، ويغطيه P3-09 منفصلًا؛ خرائط/GPS.
- **المخرجات:** تدفق إنشاء/تعديل مهمة مسجد مرتبطة بحملة ومسجد، وتحديث الحالة والكميات مع التحقق.
- **المتطلبات:** REQ-006, REQ-011
  - `REQ-006` (FUNCTIONAL/MUST/IN_SCOPE): تمكين CRUD وتغيير حالة الحملات من واجهة المستخدم.
  - `REQ-011` (FUNCTIONAL/MUST/IN_SCOPE): دعم تحديث حالة مهمة المسجد والكميات المسلمة مع تحقق.
- **الاعتماديات:**
  - `P3-02` (TECHNICAL) — سياق الحملة. شرط الإكمال: P3-02 done
  - `P3-05` (TECHNICAL) — اختيار مسجد. شرط الإكمال: P3-05 done
- **شروط التوازي:** Coordinate shared files per wave merge order; Run module verification before integration
- **Conflict domains:** execution-ui, execution-data

**معايير القبول:**

- `AC-019` (REQ-006, REQ-011) — إنشاء مهمة مسجد وتحديث حالتها/كمياتها يعمل ضمن التحقق.
  - تحقق: `test` | إجراء: إنشاء/تعديل مهمة، تحديث الحالة والكميات، ورفض القيم غير الصالحة مع الحفاظ على البيانات.
  - أدلة: E-CODE-009, E-TEST-013 | نجاح: 9 اختبارات مركزة ناجحة؛ تدفق التخزين الفعلي في SQLite يحفظ القيم الصالحة ويرفض القيم الحدية.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: `E-CODE-009`, `E-TEST-013`; implementation, focused tests, and analysis passed. Android device verification was not performed.

### P3-05 — Mosques CRUD completion

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-05` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-002` |
| التوازي | `PARALLEL_CANDIDATE` |

- **المشكلة:** المساجد إضافة/عرض فقط.
- **الهدف:** إكمال تعديل/حذف المساجد.
- **النطاق المشمول:** Mosques CRUD completion
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** CRUD للمساجد وسياسة حذف السجلات المرتبطة واختبارات التحقق.
- **المتطلبات:** REQ-008
  - `REQ-008` (FUNCTIONAL/MUST/IN_SCOPE): تمكين CRUD للمساجد.
- **الاعتماديات:**
  - `P0-01` (TECHNICAL) — baseline. شرط الإكمال: P0-01 done
- **شروط التوازي:** No shared file ownership conflict at execution time
- **Conflict domains:** mosques-ui

**معايير القبول:**

- `AC-015` (REQ-008) — إضافة/تعديل/حذف مسجد ينعكس على القائمة والبحث.
  - تحقق: `test` | إجراء: Mosque CRUD widget test passes.
  - أدلة: E-CODE-011 | نجاح: Mosque CRUD widget test passes.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: Mosque CRUD widget/cubit tests and SQLite persistence tests pass; deleting a mosque with linked mission tasks is rejected and both records are retained. Android device verification was not performed.

### P3-06 — Workers and transporters CRUD completion

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-06` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-002` |
| التوازي | `PARALLEL_CANDIDATE` |

- **المشكلة:** العمال/الناقلون CRUD ناقص.
- **الهدف:** إكمال CRUD للعمال والناقلين.
- **النطاق المشمول:** Workers and transporters CRUD completion
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** تدفقات CRUD للعمال والناقلين واختبارات كل كيان.
- **المتطلبات:** REQ-009
  - `REQ-009` (FUNCTIONAL/MUST/IN_SCOPE): تمكين CRUD للعمال والناقلين.
- **الاعتماديات:**
  - `P0-01` (TECHNICAL) — baseline. شرط الإكمال: P0-01 done
- **شروط التوازي:** No shared file ownership conflict at execution time
- **Conflict domains:** resources-ui

**معايير القبول:**

- `AC-016` (REQ-009) — إضافة/تعديل/حذف عامل وناقل يعمل.
  - تحقق: `test` | إجراء: Workers/transporters CRUD tests pass.
  - أدلة: E-CODE-012 | نجاح: Workers/transporters CRUD tests pass.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: `E-CODE-012`, `E-TEST-008`; worker/transporter form, Cubit CRUD, and resources-page tests passed.

### P3-09 — Manual mosque route ordering and visit numbering

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-09` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-007` |
| التوازي | `SEQUENTIAL_REQUIRED` |

- **المشكلة:** الميزة 08 تعلن ترتيب زيارات المساجد وترقيمها، لكن لا يوجد تدفق محفوظ أو واجهة ترتيب.
- **الهدف:** تمكين المستخدم من ترتيب زيارات المساجد يدويًا داخل الحملة مع حفظ الترتيب وإعادة ترقيمه تلقائيًا.
- **النطاق المشمول:** إعادة ترتيب زيارات الحملة يدويًا؛ حفظ ترتيب فريد لكل حملة؛ الترحيل من قاعدة v15 الحالية مع الحفاظ على بيانات v13 القديمة.
- **النطاق المستبعد:** تكامل الخرائط وGPS وتحسين المسار تلقائيًا.
- **المخرجات:** widget لترتيب الزيارات، عقد reorder محلي، migration للترتيب، واختبارات widget/integration.
- **المتطلبات:** REQ-024, REQ-015.
- **الاعتماديات:** P0-02 (DEC-007 approved)، P3-03 (وجود مهام المساجد)، P3-05 (اختيار المساجد).
- **المسارات المملوكة:** `mission_tasks_page.dart`, `route_order_section.dart`, execution data/domain، `sqlite_service.dart`، واختبارات execution.
- **شروط التوازي:** مهمة تسلسلية بعد P3-03 وP3-05؛ لا تدمج مع تغييرات schema أخرى قبل اعتماد migration.

**معايير القبول:**

- `AC-113` (REQ-024) — إعادة ترتيب زيارات الحملة تحفظ الترتيب بعد إعادة تحميل الشاشة وإعادة فتح التطبيق، ولا تؤثر في حملة أخرى.
  - تحقق: `integration` | إجراء: أعد ترتيب ثلاث زيارات في حملتين وتحقق من الترتيب المعزول بعد reload.
  - دليل: E-ROUTE-001.
- `AC-114` (REQ-024, REQ-015) — الأرقام فريدة ومتسلسلة بعد الإضافة والحذف وإعادة الترتيب؛ migration من v13 يحافظ على جميع المهام ويملك rollback.
  - تحقق: `integration` | إجراء: قارن fixture قبل/بعد migration واختبر الإضافة/الحذف وفشل الترحيل.
  - دليل: E-ROUTE-001.

**المخاطر/الأدلة:** RISK-001 في سجل المخاطر المركزي؛ نجحت اختبارات AC-113/114 الموثقة في [E-ROUTE-001](../evidence/route-order-test-report.md)، كما اجتازت AC-105 التشغيل الكامل المسجل في [E-TEST-002](../evidence/p5-02-test-report.md). لم يُجر تحقق Android يدوي.

### P3-07 — Task worker assignment management

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-07` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-008` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** تعيين العامل يمرر null ولا إدارة للتخصيص.
- **الهدف:** إدارة تعيين/إزالة/تعديل العامل.
- **النطاق المشمول:** Task worker assignment management
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** قسم تعيين عامل يدعم التعديل والإزالة ومعالجة التكرار، مع اختبارات persistence.
- **المتطلبات:** REQ-010
  - `REQ-010` (FUNCTIONAL/SHOULD/IN_SCOPE): تمكين إدارة تعيين العمال للمهمة (تعيين/إزالة/بيانات مساحة وأجر أساسية) ضمن MVP؛ معاملات السلف/الدفعات المالية مؤجلة.
- **الاعتماديات:**
  - `P3-03` (TECHNICAL) — توجد مهمة. شرط الإكمال: P3-03 done
  - `P3-06` (TECHNICAL) — توجد إدارة عمال. شرط الإكمال: P3-06 done
- **شروط التوازي:** P3-07 يملك `task_workers_section.dart` فقط ولا يعدل `task_details_page.dart`؛ يدمج Tech Lead القسم بعد P3-08.
- **Conflict domains:** execution-ui, execution-data

**معايير القبول:**

- `AC-017` (REQ-010) — يمكن تعيين عامل للمهمة مع بيانات التعيين الأساسية وعرضه.
  - تحقق: `test` | إجراء: Assignment persists and is listed.
  - أدلة: E-CODE-013 | نجاح: Assignment persists and is listed.
- `AC-103` (REQ-010) — تكرار تعيين نفس العامل يعالج برسالة واضحة.
  - تحقق: `test` | إجراء: Duplicate assignment handled.
  - أدلة: E-CODE-013 | نجاح: Duplicate assignment handled.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: `E-CODE-009` و`E-TEST-013`؛ اجتازت اختبارات الكميات والحالات وحدود التجاوز والتحقق بالبيانات.

### P3-08 — Task status/quantity validation hardening

| الحقل | القيمة |
| --- | --- |
| المعرف | `P3-08` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `S` |
| موجة التنفيذ | `WAVE-008` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** تحديث الحالة/الكميات بلا تحقق حدود واضح.
- **الهدف:** إضافة تحقق وحدود ورسائل خطأ.
- **النطاق المشمول:** Task status/quantity validation hardening
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** قواعد تحقق الكمية/الحالة ورسائل خطأ واختبارات الحدود.
- **المتطلبات:** REQ-011, REQ-015
  - `REQ-011` (FUNCTIONAL/MUST/IN_SCOPE): دعم تحديث حالة مهمة المسجد والكميات المسلمة مع تحقق.
  - `REQ-015` (DATA/MUST/IN_SCOPE): الحفاظ على سلامة قيود SQLite والترحيل الآمن.
- **الاعتماديات:**
  - `P3-03` (TECHNICAL) — يبنى على flow. شرط الإكمال: P3-03 done
- **شروط التوازي:** P3-08 يملك `task_details_page.dart`؛ لا يعدل P3-07 الملف نفسه، ويكمل Tech Lead دمج قسم التعيين بعد اختبارات المهمتين.
- **Conflict domains:** execution-ui, validation

**معايير القبول:**

- `AC-104` (REQ-011, REQ-015) — الكميات السالبة/غير الصحيحة مرفوضة ورسائل الخطأ واضحة.
  - تحقق: `test` | إجراء: Validation tests pass.
  - أدلة: E-CODE-009 | نجاح: Validation tests pass.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: implementation evidence is pending; planned evidence is not a test result.
