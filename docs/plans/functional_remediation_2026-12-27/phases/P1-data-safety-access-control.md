# P1 — Data Safety & Access Control

## بيانات المرحلة

- **Plan ID:** `PLAN-CARPETS-FUNCTIONAL-REMEDIATION` v1.3.0
- **Phase ID:** `P1`
- **الهدف:** معالجة مخاطر P0 الخاصة بالدخول والنسخ الاحتياطي.
- **بوابة الإغلاق/DoD:** Security/data-safety review
- **معيار الدخول:** P0-02 decisions for Q-001/DEC-006
- **معيار الخروج:** AC-001..AC-006 pass
- **المتطلبات ضمن النطاق:** REQ-001, REQ-002, REQ-004, REQ-015, REQ-016, REQ-018
- **خارج النطاق:** Cloud backup

## المهام

### P1-01 — App lock data model and first-run password setup

| الحقل | القيمة |
| --- | --- |
| المعرف | `P1-01` |
| الحالة | `NOT_STARTED` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-002` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** لا توجد حماية دخول فعلية ولا إعداد أول تشغيل لكلمة المرور.
- **الهدف:** إضافة إعداد كلمة مرور عند أول تشغيل، تحقق عند الدخول، تغيير كلمة المرور، وإجراء reset موثق.
- **النطاق المشمول:** شاشة/تدفق إعداد أول تشغيل؛ حفظ verifier بخوارزمية KDF قياسية مع salt عشوائي فريد ونسخة/معاملات قابلة للترقية؛ مقارنة آمنة دون تخزين plaintext؛ تغيير كلمة المرور؛ إجراء reset محلي موثق ومراجع أمنيًا.
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** خدمة مصادقة محلية وتدفقات إعداد أول تشغيل/تغيير كلمة المرور؛ توثيق معاملات KDF وإجراء reset.
- **المتطلبات:** REQ-001
  - `REQ-001` (SECURITY/MUST/IN_SCOPE): توفير حماية دخول بكلمة مرور/PIN مع إعداد وتغيير محلي.
- **الاعتماديات:**
  - `P0-01` (TECHNICAL) — مكان الوحدة واضح. شرط الإكمال: P0-01 done
  - `P0-02` (APPROVAL) — سياسة الإعداد الأول. شرط الإكمال: Q-001 resolved
- **شروط التوازي:** Coordinate shared files per wave merge order; Run module verification before integration
- **Conflict domains:** auth, settings, local-storage

**معايير القبول:**

- `AC-001` (REQ-001) — عند أول تشغيل بدون كلمة مرور يطلب التطبيق إعدادها قبل الدخول، ولا يخزن كلمة المرور أو verifier قابلًا للعكس كنص صريح.
  - تحقق: `test` | إجراء: First-run setup gate blocks dashboard until password set.
  - أدلة: E-CODE-001 | نجاح: First-run setup gate blocks dashboard until password is set.
- `AC-002` (REQ-001) — تغيير كلمة المرور يتحقق من الحالية ويرفض الحالية الخاطئة ويحفظ verifier جديدًا مع salt جديد؛ reset يتبع إجراءً محليًا موثقًا.
  - تحقق: `test` | إجراء: Change password flow passes with correct old password and rejects wrong one.
  - أدلة: E-CODE-001 | نجاح: Change password flow passes with correct old password and rejects wrong one.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: RISK-001
- Evidence: implementation evidence is pending; planned evidence is not a test result.

### P1-02 — Lock screen and app lifecycle auto-lock

- **شروط التوازي:** يملك P1-02 دمج `settings_page.dart`؛ لا يعدل P1-04 هذا الملف، ويقدم widget مستقلة ليدمجها Tech Lead بعد المهمتين.

| الحقل | القيمة |
| --- | --- |
| المعرف | `P1-02` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-003` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** لا يوجد قفل عند التشغيل/الخمول.
- **الهدف:** فرض شاشة قفل ودورة حياة.
- **النطاق المشمول:** Lock screen and app lifecycle auto-lock
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** شاشة قفل ودمج lifecycle auto-lock مع اختبارات التشغيل/الاستئناف/المهلة.
- **المتطلبات:** REQ-001, REQ-002, REQ-018
  - `REQ-001` (SECURITY/MUST/IN_SCOPE): توفير حماية دخول بكلمة مرور/PIN مع إعداد وتغيير محلي.
  - `REQ-002` (FUNCTIONAL/MUST/IN_SCOPE): تطبيق قفل تلقائي بعد مدة خمول قابلة للضبط.
  - `REQ-018` (FUNCTIONAL/MUST/IN_SCOPE): جعل إعدادات الإشعارات/القفل ذات أثر فعلي أو تقييدها بقرار.
- **الاعتماديات:**
  - `P1-01` (TECHNICAL) — يعتمد خدمة auth. شرط الإكمال: P1-01 done
- **شروط التوازي:** يملك P1-02 دمج `settings_page.dart`؛ لا يعدل P1-04 هذا الملف، ويقدم widget مستقلة ليدمجها Tech Lead بعد المهمتين.
- **Conflict domains:** auth, app-shell

**معايير القبول:**

- `AC-003` (REQ-001, REQ-002, REQ-018) — القفل يظهر عند الفتح وبعد مهلة الخمول.
  - تحقق: `test` | إجراء: Manual/widget evidence shows lock on launch and after idle timeout.
  - أدلة: E-CODE-002 | نجاح: Manual/widget evidence shows lock on launch and after idle timeout.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: RISK-001
- Evidence: E-CODE-002; AC-003 passed in focused auth/lifecycle widget tests. Device-level lifecycle validation remains pending; RISK-001 is not independently closed. The five-minute fallback for an unset duration should be reconciled with the product setting in P2-03.

### P1-03 — Backup export/share UX

| الحقل | القيمة |
| --- | --- |
| المعرف | `P1-03` |
| الحالة | `NOT_STARTED` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-002` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** النسخ الاحتياطي محلي غير قابل للنقل بسهولة.
- **الهدف:** إنشاء نسخة ومشاركتها/حفظها.
- **النطاق المشمول:** Backup export/share UX
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** نسخة SQLite صالحة باسم زمني وتدفق حفظ/مشاركة يمكن اختباره على Android.
- **المتطلبات:** REQ-004, REQ-016
  - `REQ-004` (DATA/MUST/IN_SCOPE): تمكين نسخ احتياطي واستعادة آمنة لقاعدة البيانات.
  - `REQ-016` (FUNCTIONAL/MUST/IN_SCOPE): جعل النسخ الاحتياطي قابلاً للتصدير/المشاركة.
- **الاعتماديات:**
  - `P0-02` (APPROVAL) — اختيار share/file picker. شرط الإكمال: Q-002 resolved
- **شروط التوازي:** لا يعدل نفس ملفات auth/settings state الخاصة بـP1-01 بالتزامن
- **Conflict domains:** backup, filesystem, settings-ui

**معايير القبول:**

- `AC-004` (REQ-004) — النسخ الاحتياطي ينشئ ملف DB صالح باسم زمني.
  - تحقق: `test` | إجراء: Backup file exists and is readable SQLite DB.
  - أدلة: E-CODE-003 | نجاح: Backup file exists and is readable SQLite DB.
- `AC-005` (REQ-004, REQ-016) — يمكن للمستخدم مشاركة/حفظ ملف النسخة.
  - تحقق: `manual` | إجراء: Share/save sheet opened on device or file exported.
  - أدلة: E-DEVICE-001 | نجاح: Share/save sheet opened on device or file exported.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: RISK-001, RISK-005
- Evidence: implementation evidence is pending; planned evidence is not a test result.

### P1-04 — Safe restore flow with file picker and safety backup

- **شروط التوازي:** لا تعدل `settings_page.dart`؛ اعزل منتقي الاستعادة في widget مستقلة، ويكون Tech Lead مالك الدمج النهائي بعد P1-02.

| الحقل | القيمة |
| --- | --- |
| المعرف | `P1-04` |
| الحالة | `DONE` |
| المالك | `Flutter Engineer` |
| الحجم | `M` |
| موجة التنفيذ | `WAVE-003` |
| التوازي | `PARALLEL_CONDITIONAL` |

- **المشكلة:** الاستعادة تستخدم مسارًا ثابتًا وقد تفسد البيانات.
- **الهدف:** استعادة آمنة بملف يختاره المستخدم بعد فحص أنه SQLite صالح ومتوافق، مع تأكيد ونسخة أمان قبل استبدال ذري وإمكانية rollback.
- **النطاق المشمول:** Safe restore flow with file picker and safety backup
- **النطاق المستبعد:** Unrelated refactors
- **المخرجات:** widget منتقي استعادة وخدمة تحقق/استبدال ذري/rollback مع اختبارات فشل.
- **المتطلبات:** REQ-004, REQ-015
  - `REQ-004` (DATA/MUST/IN_SCOPE): تمكين نسخ احتياطي واستعادة آمنة لقاعدة البيانات.
  - `REQ-015` (DATA/MUST/IN_SCOPE): الحفاظ على سلامة قيود SQLite والترحيل الآمن.
- **الاعتماديات:**
  - `P1-03` (TECHNICAL) — يعتمد آلية الملفات. شرط الإكمال: P1-03 done
  - `P0-02` (APPROVAL) — سياسة الاستعادة. شرط الإكمال: DEC-006 resolved
- **شروط التوازي:** لا تعدل `settings_page.dart`؛ اعزل منتقي الاستعادة في widget مستقلة، ويكون Tech Lead مالك الدمج النهائي بعد P1-02.
- **Conflict domains:** backup, sqlite, settings-ui

**معايير القبول:**

- `AC-006` (REQ-004, REQ-015) — الملف المختار يمر بفحص SQLite/schema قبل الاستعادة؛ الاستبدال ذري، والملف الفاسد/غير المتوافق أو فشل إعادة الفتح يترك القاعدة الحالية سليمة.
  - تحقق: `integration` | إجراء: اختبر ملفًا صالحًا وفاسدًا وغير متوافق وفشلًا بعد النسخة الأمنية، وتأكد من بقاء القاعدة أو استعادتها.
  - أدلة: E-CODE-004 | نجاح: Restore from picked valid DB succeeds; invalid file shows error and keeps current DB.
- `AC-009` (REQ-004, REQ-015) — لا يبدأ الاستبدال قبل نجاح نسخة الأمان؛ كل فشل بعد ذلك يعيد النسخة النشطة أو يمنع المتابعة دون فقد صامت.
  - تحقق: `integration` | إجراء: حقن فشل النسخ/الاستبدال/إعادة الفتح وإثبات rollback مع سجل واضح.
  - أدلة: E-CODE-004 | نجاح: Safety backup file created before restore.

**المخاطر/الأدلة:**

- Risk details, calibrated factors, owner, contingency, and residual risk are maintained in the canonical `execution-plan.json` risk register; use the linked RISK IDs below.
- Risk IDs: RISK-001
- Evidence: E-CODE-004; AC-006 and AC-009 passed in focused restore/rollback tests. Device-level validation and independent risk review remain pending.
