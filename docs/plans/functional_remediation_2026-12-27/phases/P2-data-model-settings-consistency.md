# P2 — Data Model & Settings Consistency

## بيانات المرحلة

- **Plan ID:** `PLAN-CARPETS-FUNCTIONAL-REMEDIATION` v1.4.1
- **Phase ID:** `P2`
- **الهدف:** توحيد العقود وتفعيل الإعدادات.
- **بوابة الإغلاق/DoD:** Tech review
- **معيار الدخول:** P0-01 baseline
- **معيار الخروج:** AC-007..AC-009,AC-023,AC-024,AC-108,AC-115 pass
- **المتطلبات ضمن النطاق:** REQ-002, REQ-005, REQ-014, REQ-015, REQ-017, REQ-018
- **خارج النطاق:** Full redesign

## المهام

### P2-01 — Purchase material type contract alignment and migration

| الحقل | القيمة |
| --- | --- |
| المعرف | `P2-01` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-002` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** UI وDB غير متوافقين لنوع مادة الشراء.
- **الهدف:** توحيد العقد وترحيل البيانات.
- **النطاق المشمول:** Purchase material type contract alignment and migration
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** mapping موحد لنوع المادة؛ اختبار ترحيل v13 ومقارنة حفظ السجلات ونتيجة rollback.
- **المتطلبات:** REQ-005, REQ-014, REQ-015
  - `REQ-005` (FUNCTIONAL/MUST/IN_SCOPE): حفظ/تعديل/حذف/عرض مشتريات المهمة باتساق مع schema.
  - `REQ-014` (DATA/MUST/IN_SCOPE): توحيد عقد نوع مادة الشراء بين UI/domain/DB.
  - `REQ-015` (DATA/MUST/IN_SCOPE): الحفاظ على سلامة قيود SQLite والترحيل الآمن.
- **الاعتماديات:**
  - `P0-01` (TECHNICAL) — فهم schema/data. شرط الإكمال: P0-01 done
- **شروط التوازي:** لا يشارك P1-04 في تعديل schema migration في نفس الوقت
- **Conflict domains:** purchases, sqlite-schema, migrations

**معايير القبول:**

- `AC-007` (REQ-005, REQ-014) — حفظ شراء لكل مادة معروضة ينجح ويعاد عرضه بشكل صحيح.
  - تحقق: `test` | إجراء: All UI material options persist and reload.
  - أدلة: E-CODE-005 | نجاح: All UI material options persist and reload.
- `AC-008` (REQ-005, REQ-015) — إضافة/تعديل/حذف شراء ينعكس على القائمة والملخص.
  - تحقق: `test` | إجراء: CRUD updates list and summary without restart.
  - أدلة: E-CODE-005 | نجاح: CRUD updates list and summary without restart.
- `AC-112` (REQ-015) — ترحيل قاعدة v13 ببيانات مشتريات ممثلة يحافظ على السجلات؛ القيمة غير المعروفة توقف الترحيل دون فقد.
  - تحقق: `integration` | إجراء: قارن عدد السجلات والقيم قبل/بعد migration واختبر rollback لقيمة غير معروفة.
  - أدلة: E-CODE-005 | النجاح: لا حذف/إسقاط صامت، والفشل يعيد القاعدة السابقة أو يوقف العملية بأمان.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: RISK-002
- Evidence: E-CODE-005, E-TEST-004, E-TEST-005; AC-007/008/112 passed per [verification-log.md](../verification-log.md).

### P2-02 — Purchases UX consistency and summary recalculation

| الحقل | القيمة |
| --- | --- |
| المعرف | `P2-02` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `S` |
| موجة التنفيذ | `WAVE-003` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** ملخص المشتريات قد لا ينعكس بشكل متسق.
- **الهدف:** جعل شاشة المشتريات تعرض بيانات صحيحة بعد CRUD مع عملة YER الموحدة.
- **النطاق المشمول:** Purchases UX consistency and summary recalculation
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** قائمة/نموذج مشتريات وملخص يعكسان CRUD والعملة المعتمدة، مع اختبارات مركزة.
- **المتطلبات:** REQ-005, REQ-017
  - `REQ-005` (FUNCTIONAL/MUST/IN_SCOPE): حفظ/تعديل/حذف/عرض مشتريات المهمة باتساق مع schema.
  - `REQ-017` (FUNCTIONAL/SHOULD/IN_SCOPE): تطبيق إعدادات الثيم/اللغة/العملة المدعومة فعليًا.
- **الاعتماديات:**
  - `P2-01` (TECHNICAL) — يعتمد العقد الجديد. شرط الإكمال: P2-01 done
  - `P0-02` (APPROVAL) — سياسة العملة. شرط الإكمال: DEC-001 resolved
- **شروط التوازي:** Coordinate shared files per wave merge order; Run module verification before integration
- **Conflict domains:** purchases-ui

**معايير القبول:**

- `AC-102` (REQ-005) — الملخص المالي للمشتريات يعرض قيمًا متسقة بعد العمليات.
  - تحقق: `test` | إجراء: Summary totals match CRUD actions.
  - أدلة: E-CODE-005 | نجاح: Summary totals match CRUD actions.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: E-CODE-005; AC-102 passed in focused purchase CRUD, total, model, and migration tests.

### P2-03 — Settings model/application wiring

| الحقل | القيمة |
| --- | --- |
| المعرف | `P2-03` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-004` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** الإعدادات محفوظة ولا تُطبق.
- **الهدف:** تطبيق الإعدادات المدعومة فعليًا (theme + تبديل اللغة عربي/إنجليزي + عملة YER + إشعارات/قفل)، مع مدة قفل 5 أو 15 دقيقة (الافتراضي 5).
- **النطاق المشمول:** Settings model/application wiring
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** ربط theme/locale/settings بالتطبيق مع اختبارات التغيير الحي وإعادة التشغيل.
- **المتطلبات:** REQ-002, REQ-017, REQ-018
  - `REQ-002` (FUNCTIONAL/MUST/IN_SCOPE): تطبيق قفل تلقائي بعد مدة خمول قابلة للضبط.
  - `REQ-017` (FUNCTIONAL/SHOULD/IN_SCOPE): تطبيق إعدادات الثيم/اللغة/العملة المدعومة فعليًا.
  - `REQ-018` (FUNCTIONAL/MUST/IN_SCOPE): جعل إعدادات الإشعارات/القفل ذات أثر فعلي أو تقييدها بقرار.
- **الاعتماديات:**
  - `P0-02` (APPROVAL) — قرارات اللغة/العملة. شرط الإكمال: DEC-001,DEC-002 resolved
  - `P1-02` (TECHNICAL) — auto-lock enforcement. شرط الإكمال: P1-02 done
- **شروط التوازي:** Coordinate shared files per wave merge order; Run module verification before integration
- **Conflict domains:** app-shell, settings

**معايير القبول:**

- `AC-023` (REQ-017) — تغيير الثيم المدعوم ينعكس على التطبيق.
  - تحقق: `test` | إجراء: Theme mode changes via settings.
  - أدلة: E-CODE-006 | نجاح: Theme mode changes via settings.
- `AC-024` (REQ-017, REQ-018, REQ-002) — toggles الإشعارات/القفل تؤثر فعليًا أو تُخفى حسب القرار.
  - تحقق: `test` | إجراء: Toggles map to effective behavior.
  - أدلة: E-CODE-006 | نجاح: Toggles map to effective behavior.
- `AC-108` (REQ-017) — تغيير اللغة بين العربية والإنجليزية ينعكس فعليًا على واجهة التطبيق.
  - تحقق: `test` | إجراء: Switch language setting and verify locale-dependent UI.
  - أدلة: E-CODE-006 | نجاح: UI switches between ar/en after setting change.
- `AC-115` (REQ-002) — يمكن اختيار مدة قفل تلقائي 5 أو 15 دقيقة؛ الافتراضي 5 دقائق، ويطبق الاختيار ويستمر بعد إعادة التشغيل.
  - تحقق: `test` | إجراء: Save each supported duration, reload settings, and verify the idle-lock timeout.
  - أدلة: E-CODE-006, E-TEST-006 | نجاح: both options persist and the selected duration controls the lock.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: RISK-004, RISK-006
- Evidence: E-CODE-006, E-TEST-006; AC-023/024/108/115 passed in focused settings and auto-lock tests. The unsupported notifications control is hidden; duration options are persisted and applied.
