# P0 — Code-Level Baseline & Product Decisions

## بيانات المرحلة

- **Plan ID:** `PLAN-CARPETS-FUNCTIONAL-REMEDIATION` v1.3.0
- **Phase ID:** `P0`
- **الهدف:** تثبيت baseline الكود وقرارات MVP.
- **بوابة الإغلاق/DoD:** Product+Tech review
- **معيار الدخول:** تقرير التدقيق متاح
- **معيار الخروج:** Baseline موثق; Decision log مكتمل
- **المتطلبات ضمن النطاق:** REQ-023, REQ-024 (يشمل قرار نطاق route ordering وترحيل التنفيذ إلى P3-09)
- **خارج النطاق:** أي تنفيذ كود سلوكي
- **حالة P0:** `DONE` — AC-100/101/030/111 اجتازت المراجعة؛ الخطة ككل ما زالت `READY_WITH_OPEN_ITEMS` حتى إعادة تقييم PG0..PG8.

### مراجعة الإغلاق

- المراجعة التقنية ثابتة على source revision `8fca5c482cbb599d94377099b8ad9d9d220933b8` ومثبتة في `E-PLAN-001`.
- قرارات Product Owner DEC-001..007 والأسئلة Q-001..Q-003 موثقة في [سجل القرارات](../decisions.md)؛ دليل النطاق REQ-024 في `E-PLAN-002`.
- إغلاق P0 لا يعني اعتماد baseline للخطة أو اجتياز البوابات PG0..PG8، ولا يقدم دليل تشغيل أو ترحيل.

## المهام

### P0-01 — Code baseline inventory and architecture map

| الحقل | القيمة |
| --- | --- |
| المعرف | `P0-01` |
| الحالة | `DONE` |
| المالك | `Tech Lead` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-000` |
| التوازي | `SEQUENTIAL_REQUIRED` |

- **المشكلة:** الفجوات موزعة على طبقات متعددة مع مسارات ميتة وازدواجية.
- **الهدف:** إنتاج خريطة كود/مسؤولية مبنية على الأدلة.
- **النطاق المشمول:** Code baseline inventory and architecture map
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** `code-baseline.md` بخريطة modules/DI/schema/routing وجدول يربط FND بمالكي الملفات.
- **المتطلبات:** REQ-023
  - `REQ-023` (ENABLER/MUST/IN_SCOPE): ENABLER: حسم القرارات المفتوحة وتأثيرها على النطاق.
- **الاعتماديات:** لا يوجد.
- **Conflict domains:** docs
- **دليل الإكمال:** `E-PLAN-001` (`CURRENT/PASS`).

**معايير القبول:**

- `AC-100` (REQ-023) — توثيق baseline يحدد حالة الوحدات/الشاشات/المسارات الميتة.
  - تحقق: `review` | إجراء: وثيقة code-baseline.md موجودة وتغطي features وDI وschema وrouting.
  - أدلة: E-PLAN-001 | نجاح: وثيقة code-baseline.md موجودة وتغطي features وDI وschema وrouting.
- `AC-101` (REQ-023) — ربط كل FND بملف/مكون مسؤول.
  - تحقق: `review` | إجراء: جدول يربط FND-001..015 بمالك كود.
  - أدلة: E-PLAN-001 | نجاح: جدول يربط FND-001..015 بمالك كود.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: `E-PLAN-001` proves the reviewed static baseline document; runtime and migration verification are outside P0.

### P0-02 — Product decisions and MVP scope freeze

| الحقل | القيمة |
| --- | --- |
| المعرف | `P0-02` |
| الحالة | `DONE` |
| المالك | `Product Owner` (Tech Lead مستشار تقني) |
| الحجم | `S` |
| موجة التنفيذ | `WAVE-001` |
| التوازي | `SEQUENTIAL_REQUIRED` |

- **المشكلة:** قرارات مفتوحة تحجب نطاق P4 وبعض P1/P2/P3.
- **الهدف:** تثبيت قرارات DEC-001..007 وQ-001..Q-003 وتحديث تتبع النطاق المعتمد في manifest والفهرس.
- **النطاق المشمول:** Product decisions and MVP scope freeze
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** سجل قرارات محلي معتمد، ومصفوفة نطاق/تتبع محدثة في manifest والفهرس.
- **المتطلبات:** REQ-023, REQ-024
  - `REQ-023` (ENABLER/MUST/IN_SCOPE): ENABLER: حسم القرارات المفتوحة وتأثيرها على النطاق.
- **الاعتماديات:**
  - `P0-01` (TECHNICAL) — القرارات تحتاج baseline (normalized from DISCOVERY). شرط الإكمال: AC-100 وAC-101 مجتازان ومثبتان في `E-PLAN-001`.
- **Conflict domains:** product-decision
- **دليل الإكمال:** `E-PLAN-002` (`CURRENT/PASS`).

**معايير القبول:**

- `AC-030` (REQ-023) — سجل قرارات معتمد للقرارات المفتوحة.
  - تحقق: `review` | إجراء: DEC-001..006 لها حالة/مالك/تاريخ/أثر.
  - أدلة: E-PLAN-002 | نجاح: DEC-001..006 لها حالة/مالك/تاريخ/أثر.
- `AC-111` (REQ-024) — يثبت قرار Product Owner المعتمد إدراج الترتيب اليدوي وترقيم الزيارات في MVP واستبعاد الخرائط/GPS.
  - تحقق: `review` | إجراء: راجع DEC-007/Q-003 ومصفوفة تتبع REQ-024 في manifest.
  - أدلة: E-PLAN-002 | النجاح: DEC-007 APPROVED وQ-003 RESOLVED، مع تحديث scope/status/milestone دون فقد المتطلب.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: `E-PLAN-001` و`E-PLAN-002` توثيق ومراجعة ثابتة؛ لا يمثلان نتيجة اختبار أو ترحيل runtime.
