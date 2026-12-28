# P6 — Documentation & Release Readiness

## بيانات المرحلة

- **Plan ID:** `PLAN-CARPETS-FUNCTIONAL-REMEDIATION` v1.6.3
- **Phase ID:** `P6`
- **الهدف:** توثيق التشغيل والإغلاق.
- **بوابة الإغلاق/DoD:** Tech lead review
- **معيار الدخول:** P5 evidence available
- **معيار الخروج:** AC-029 pass
- **المتطلبات ضمن النطاق:** REQ-015, REQ-021, REQ-022
- **خارج النطاق:** Store release ops

## المهام

### P6-01 — Static analysis and release checklist

| الحقل | القيمة |
| --- | --- |
| المعرف | `P6-01` |
| الحالة | `BLOCKED` |
| المالك | `Tech Lead` |
| الحجم | `S` |
| موجة التنفيذ | `WAVE-011` |
| التوازي | `SEQUENTIAL_REQUIRED` |

- **المشكلة:** لا يوجد دليل build/analyze نهائي.
- **الهدف:** تشغيل analyze/test وتوثيق readiness.
- **النطاق المشمول:** Static analysis and release checklist
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** سجل analyze/test بالإصدارات وexit codes وقائمة تحقق إصدار مع القيود المتبقية.
- **المتطلبات:** REQ-015, REQ-021
  - `REQ-015` (DATA/MUST/IN_SCOPE): الحفاظ على سلامة قيود SQLite والترحيل الآمن.
  - `REQ-021` (QUALITY/MUST/IN_SCOPE): ENABLER: إنشاء تحقق آلي وتشغيلي للسيناريوهات الحرجة.
- **الاعتماديات:**
  - `P5-01` (TECHNICAL) — tests exist (normalized from VERIFICATION). شرط الإكمال: P5-01 done
  - `P5-02` (TECHNICAL) — tests exist (normalized from VERIFICATION). شرط الإكمال: P5-02 done
  - `P5-03` (TECHNICAL) — device checks done (normalized from VERIFICATION). شرط الإكمال: P5-03 done
- **Conflict domains:** repo

**معايير القبول:**

- `AC-107` (REQ-015, REQ-021) — flutter analyze وflutter test يمران أو العوائق موثقة بدقة.
  - تحقق: `command` | إجراء: Command output attached.
  - أدلة: E-TEST-003 | نجاح: Command output attached.

- **نتيجة التنفيذ:** `flutter analyze` نظيف (exit code 0)، و`flutter test` نجح (87 اختبارًا، exit code 0)، كما نجحت مجموعة P5-01 المركزة (32 اختبارًا، exit code 0). اجتاز AC-107؛ التفاصيل في [سجل التحقق](../evidence/verification-log.md).
- **حالة المهمة:** `BLOCKED` حتى إغلاق P5-01 وP5-03 وفق الاعتماديات المحددة؛ قرار الجاهزية الحالي NO-GO في [قائمة الإصدار](../evidence/release-checklist.md).

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: E-TEST-003 — تشغيل حالي موثق في [سجل التحقق](../evidence/verification-log.md)؛ الأدلة تكفي لتقييم AC-107 ولا ترفع عوائق P5.

### P6-02 — README/runbook and migration notes

| الحقل | القيمة |
| --- | --- |
| المعرف | `P6-02` |
| الحالة | `BLOCKED` |
| المالك | `Tech Lead` |
| الحجم | `S` |
| موجة التنفيذ | `WAVE-012` |
| التوازي | `SEQUENTIAL_REQUIRED` |

- **المشكلة:** README افتراضي ولا يشرح التشغيل/النسخ الاحتياطي.
- **الهدف:** تحديث التوثيق.
- **النطاق المشمول:** README/runbook and migration notes
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** README وrunbook وملاحظات migration/backup/restore يمكن لمطور جديد اتباعها.
- **المتطلبات:** REQ-022
  - `REQ-022` (DOCUMENTATION/SHOULD/IN_SCOPE): ENABLER: تحديث توثيق التشغيل والتسليم.
- **الاعتماديات:**
  - `P6-01` (TECHNICAL) — النتائج النهائية معروفة (normalized from DOCS). شرط الإكمال: P6-01 done
- **Conflict domains:** docs

**معايير القبول:**

- `AC-029` (REQ-022) — README/runbook يشرح التشغيل والبناء والنسخ/الاستعادة والقيود.
  - تحقق: `review` | إجراء: README updated and reviewed.
  - أدلة: E-DOC-001 | نجاح: README updated and reviewed.

- **نتيجة التنفيذ:** أُحدّث [README](../../../../README.md)، وأُضيف [دليل التشغيل](../../../../docs/runbook.md)، ووُثقت الترحيلات والاستعادة في [ملاحظات migration](../evidence/migration-notes.md). راجع [E-DOC-001](../evidence/p6-02-documentation-review.md) للتحقق الثابت من التوثيق مقابل التنفيذ.
- **حالة المهمة:** `BLOCKED` — التوثيق جاهز للمراجعة، لكن P6-01 ما زالت محجوبة، كما أن مراجعة cold-start مستقلة من مطور جديد لم تُجرَ؛ لذلك لم يُعتمد AC-029 رسميًا.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- Evidence: E-DOC-001 — توثيق ومراجعة ثابتة؛ لا تمثل تحقق جهاز أو مراجعة cold-start مستقلة، ولا ترفع اعتماد P6-01.
