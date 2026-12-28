# P5 — Verification & Hardening

## بيانات المرحلة

- **Plan ID:** `PLAN-CARPETS-FUNCTIONAL-REMEDIATION` v1.6.3
- **Phase ID:** `P5`
- **الهدف:** إثبات السلوك بالأدلة.
- **بوابة الإغلاق/DoD:** QA/Tech lead review
- **معيار الدخول:** Implementation tasks complete
- **معيار الخروج:** AC-027, AC-028, AC-105, AC-106, AC-110 pass
- **المتطلبات ضمن النطاق:** REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-008, REQ-009, REQ-010, REQ-011, REQ-015, REQ-016, REQ-017, REQ-021, REQ-024
- **خارج النطاق:** Performance/load

## المهام

### P5-01 — Security/data safety tests and manual scenarios

| الحقل | القيمة |
| --- | --- |
| المعرف | `P5-01` |
| الحالة | `IN_PROGRESS` |
| المالك | `QA Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-009` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** إصلاحات P0 بلا أدلة تحقق.
- **الهدف:** اختبار القفل والنسخ/الاستعادة.
- **النطاق المشمول:** Security/data safety tests and manual scenarios
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** اختبارات القفل والنسخ/الاستعادة، وقائمة تحقق موثقة للسيناريوهات داخل MVP.
- **المتطلبات:** REQ-001, REQ-002, REQ-004, REQ-016, REQ-017, REQ-021
  - `REQ-001` (SECURITY/MUST/IN_SCOPE): توفير حماية دخول بكلمة مرور/PIN مع إعداد وتغيير محلي.
  - `REQ-002` (FUNCTIONAL/MUST/IN_SCOPE): تطبيق قفل تلقائي بعد مدة خمول قابلة للضبط.
  - `REQ-004` (DATA/MUST/IN_SCOPE): تمكين نسخ احتياطي واستعادة آمنة لقاعدة البيانات.
  - `REQ-016` (FUNCTIONAL/MUST/IN_SCOPE): جعل النسخ الاحتياطي قابلاً للتصدير/المشاركة.
  - `REQ-017` (FUNCTIONAL/SHOULD/IN_SCOPE): تطبيق إعدادات الثيم/اللغة/العملة المدعومة فعليًا.
  - `REQ-021` (QUALITY/MUST/IN_SCOPE): ENABLER: إنشاء تحقق آلي وتشغيلي للسيناريوهات الحرجة.
- **الاعتماديات:**
  - `P1-01` (TECHNICAL) — feature exists (normalized from VERIFICATION). شرط الإكمال: P1-01 done
  - `P1-02` (TECHNICAL) — feature exists (normalized from VERIFICATION). شرط الإكمال: P1-02 done
  - `P1-03` (TECHNICAL) — feature exists (normalized from VERIFICATION). شرط الإكمال: P1-03 done
  - `P1-04` (TECHNICAL) — feature exists (normalized from VERIFICATION). شرط الإكمال: P1-04 done
  - `P2-03` (TECHNICAL) — settings effective (normalized from VERIFICATION). شرط الإكمال: P2-03 done
- **شروط التوازي:** يمكن موازاة مع P5-02 إذا لم تتشارك fixtures
- **Conflict domains:** tests, auth, backup

**معايير القبول:**

- `AC-027` (REQ-021) — اختبارات آلية للمسارات الحرجة المنفذة تمر.
  - تحقق: `test` | إجراء: flutter test passes for targeted suites.
  - أدلة: E-TEST-001 | نجاح: flutter test passes for targeted suites.
- `AC-028` (REQ-001, REQ-002, REQ-004, REQ-016) — سيناريوهات SCN-001..006 و039..042 موثقة، وSCN-043 مؤجل رسميًا بموجب DEC-009 دون اعتباره نجاحًا.
  - تحقق: `manual` | إجراء: Manual checklist with pass/fail evidence.
  - أدلة: E-MANUAL-001 | نجاح: Manual checklist with pass/fail evidence.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- اجتازت المجموعة الآلية 32 اختبارًا بالتشغيل التسلسلي؛ AC-027 متحقق. على SM-N960U/Android 10 اجتازت سيناريوهات القفل والتنقل ومطابقة مؤشرات SQLite، وحُفظت واستُعيدت نسخة اختبار بأمان؛ اجتاز قفل الخمول بعد خمس دقائق، وثبتت إعدادات اللغة والثيم بعد إعادة التشغيل. أُصلحت النصوص الثابتة في إعدادات التطبيق وDashboard والحملات والموارد. تبقى SCN-043 بانتظار قرار Product Owner؛ توقيع QA Engineer ومراجعة Tech Lead بوابتان مستقلتان مطلوبتان، لذا AC-028 وP5-01 غير مكتملتين. التفاصيل في `evidence/p5-01-test-report.md` و`evidence/p5-01-manual-checklist.md`.

### P5-02 — CRUD/flow regression tests

| الحقل | القيمة |
| --- | --- |
| المعرف | `P5-02` |
| الحالة | `DONE` |
| المالك | `QA Engineer` |
| الحجم | `L` |
| موجة التنفيذ | `WAVE-009` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** لا توجد شبكة أمان للتدفقات الأساسية.
- **الهدف:** إضافة اختبارات CRUD والمشتريات والمهام.
- **النطاق المشمول:** CRUD/flow regression tests
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** suites regression مرتبطة بمعايير القبول وتقرير يوضح الحالات المؤجلة خارج النطاق.
- **المتطلبات:** REQ-003, REQ-005, REQ-006, REQ-008, REQ-009, REQ-010, REQ-011, REQ-015, REQ-021, REQ-024
  - `REQ-003` (FUNCTIONAL/MUST/IN_SCOPE): عرض مؤشرات Dashboard من بيانات حقيقية بتعريفات حالة واضحة.
  - `REQ-005` (FUNCTIONAL/MUST/IN_SCOPE): حفظ/تعديل/حذف/عرض مشتريات المهمة باتساق مع schema.
  - `REQ-006` (FUNCTIONAL/MUST/IN_SCOPE): تمكين CRUD وتغيير حالة الحملات من واجهة المستخدم.
  - `REQ-008` (FUNCTIONAL/MUST/IN_SCOPE): تمكين CRUD للمساجد.
  - `REQ-009` (FUNCTIONAL/MUST/IN_SCOPE): تمكين CRUD للعمال والناقلين.
  - `REQ-010` (FUNCTIONAL/SHOULD/IN_SCOPE): تمكين إدارة تعيين العمال للمهمة (تعيين/إزالة/بيانات مساحة وأجر أساسية) ضمن MVP؛ معاملات السلف/الدفعات المالية مؤجلة.
  - `REQ-011` (FUNCTIONAL/MUST/IN_SCOPE): دعم تحديث حالة مهمة المسجد والكميات المسلمة مع تحقق.
  - `REQ-021` (QUALITY/MUST/IN_SCOPE): ENABLER: إنشاء تحقق آلي وتشغيلي للسيناريوهات الحرجة.
- **الاعتماديات:**
  - `P2-01` (TECHNICAL) — purchases fixed (normalized from VERIFICATION). شرط الإكمال: P2-01 done
  - `P2-02` (TECHNICAL) — summary fixed (normalized from VERIFICATION). شرط الإكمال: P2-02 done
  - `P3-01` (TECHNICAL) — dashboard fixed (normalized from VERIFICATION). شرط الإكمال: P3-01 done
  - `P3-02` (TECHNICAL) — missions CRUD (normalized from VERIFICATION). شرط الإكمال: P3-02 done
  - `P3-03` (TECHNICAL) — tasks flow (normalized from VERIFICATION). شرط الإكمال: P3-03 done
  - `P3-05` (TECHNICAL) — mosques CRUD (normalized from VERIFICATION). شرط الإكمال: P3-05 done
  - `P3-06` (TECHNICAL) — resources CRUD (normalized from VERIFICATION). شرط الإكمال: P3-06 done
  - `P3-07` (TECHNICAL) — assignment (normalized from VERIFICATION). شرط الإكمال: P3-07 done
  - `P3-08` (TECHNICAL) — validation (normalized from VERIFICATION). شرط الإكمال: P3-08 done
  - `P3-09` (TECHNICAL) — route ordering and v13 migration (normalized from VERIFICATION). شرط الإكمال: P3-09 done
- **شروط التوازي:** يمكن موازاة مع P5-01
- **Conflict domains:** tests, crud-flows

**معايير القبول:**

- `AC-105` (REQ-003, REQ-005, REQ-006, REQ-008, REQ-009, REQ-010, REQ-011, REQ-015, REQ-021, REQ-024) — اختبارات CRUD/التنفيذ وترتيب المسار وترحيله تمر.
  - تحقق: `test` | إجراء: Test run log shows pass.
  - أدلة: E-TEST-002 | نجاح: Test run log shows pass.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: لا يوجد
- اجتازت مجموعة الاختبارات الكاملة `flutter test`: **85 اختبارًا ناجحًا، 0 فاشلة، عبر 31 ملفًا**. تحقق AC-105. التغطية التفصيلية والحالات المؤجلة موثقة في [تقرير P5-02](../evidence/p5-02-test-report.md). لم يُجر تحقق Android يدوي؛ لا يتطلب AC-105 تحقق جهاز، وتبقى اختبارات الجهاز المستقلة ضمن P5-01/P5-03.

### P5-03 — Device verification for backup and settings

| الحقل | القيمة |
| --- | --- |
| المعرف | `P5-03` |
| الحالة | `BLOCKED` |
| المالك | `QA Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-010` |
| التوازي | `SEQUENTIAL_REQUIRED` |

- **المشكلة:** مسارات الملفات والإعدادات ودورة حياة القفل تحتاج تحققًا على Android.
- **الهدف:** التحقق الفعلي من النسخ/التصدير والاستعادة وتبديل اللغة والقفل على جهاز/محاكي مدعوم.
- **النطاق المشمول:** backup export/share/restore picker; language switch; lock behavior.
- **النطاق المستبعد:** التقاط الوسائط وتوليد الإشعارات وتكامل الخرائط/GPS؛ ترتيب المسار اليدوي يتحقق ضمن P5-02 آليًا، لا ضمن هذا التحقق على الجهاز.
- **المخرجات:** سجل device checklist يذكر الجهاز/إصدار النظام/بصمة البناء والخطوات والنتائج.
- **حالة التنفيذ:** قائمة [P5-03 للجهاز](../evidence/android-device-checklist.md) وسجل [تشغيل الجهاز](../evidence/device-logs/2026-12-28-p5-03.md) أُنشئا. شُغّل APK على هاتف Android، لكن لم تكتمل مسارات المشاركة/الاستعادة وتبديل اللغة end-to-end؛ يظل AC-106 وAC-110 غير متحققين، لذا المهمة `BLOCKED`.
- **المتطلبات:** REQ-001, REQ-002, REQ-016, REQ-017, REQ-021
  - `REQ-001` (SECURITY/MUST/IN_SCOPE): توفير حماية دخول بكلمة مرور/PIN مع إعداد وتغيير محلي.
  - `REQ-002` (FUNCTIONAL/MUST/IN_SCOPE): تطبيق قفل تلقائي بعد مدة خمول قابلة للضبط.
  - `REQ-016` (FUNCTIONAL/MUST/IN_SCOPE): جعل النسخ الاحتياطي قابلاً للتصدير/المشاركة.
  - `REQ-017` (FUNCTIONAL/SHOULD/IN_SCOPE): تطبيق إعدادات الثيم/اللغة/العملة المدعومة فعليًا.
  - `REQ-021` (QUALITY/MUST/IN_SCOPE): ENABLER: إنشاء تحقق آلي وتشغيلي للسيناريوهات الحرجة.
- **الاعتماديات:**
  - `P1-02` (TECHNICAL) — lock flow exists. شرط الإكمال: P1-02 done
  - `P1-03` (TECHNICAL) — backup/share flow exists. شرط الإكمال: P1-03 done
  - `P2-03` (TECHNICAL) — language setting applied. شرط الإكمال: P2-03 done
- **Conflict domains:** android-device, permissions

**معايير القبول:**

- `AC-106` (REQ-016, REQ-021) — التحقق على جهاز Android للنسخ الاحتياطي/المشاركة/الاستعادة واختيار الملف موثق.
  - تحقق: `manual` | إجراء: Run backup/share/restore picker flow on Android device/emulator.
  - أدلة: E-DEVICE-003 | نجاح: Backup file can be shared/exported and restore file picker works.
- `AC-110` (REQ-001, REQ-002, REQ-017, REQ-021) — التحقق على جهاز Android لسلوك القفل وتبديل اللغة (ar/en) موثق.
  - تحقق: `manual` | إجراء: Verify lock on launch/idle and language switching on device.
  - أدلة: E-DEVICE-003 | نجاح: Lock and language switch behave as configured.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: RISK-005
- Evidence: implementation evidence is pending; planned evidence is not a test result.
