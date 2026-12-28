# Decision Log — PLAN-CARPETS-FUNCTIONAL-REMEDIATION

> سجل القرار المحلي للقرارات والأسئلة المعتمدة. القرارات DEC-001..009 والأسئلة Q-001..003 مسجلة بحالة القرار ومالكه وتاريخه وأثره. تخطيط المسار اليدوي وترقيم الزيارات ضمن MVP؛ تكامل الخرائط وGPS خارج النطاق الحالي.

تُستخدم مراجع `decisions.md#DEC-###` و`decisions.md#Q-###` في manifest كمرجع محلي دائم لسجل القرار. لا يبدأ تنفيذ ميزة نطاقها مفتوح قبل تسجيل إجابة Product Owner وتحديث التتبع والبوابات.

| Decision ID | Status | Owner | Date | Decision | Impact |
| --- | --- | --- | --- | --- | --- |
| DEC-001 | APPROVED | Product Owner | 2026-12-27 | العملة الافتراضية: ريال يمني **YER** (حسب docs). توحيد الإعداد الافتراضي والواجهات والعرض على YER. | REQ-005, REQ-017, purchases/dashboard UI. |
| DEC-002 | APPROVED | Product Owner | 2026-12-27 | اللغة: دعم **عربي + إنجليزي بشكل فعلي** (تفعيل تبديل اللغة واختبار الشاشات). | REQ-017, P2-03, app localization. |
| DEC-003 | APPROVED | Product Owner + Tech Lead | 2026-12-27 | حالات سير العمل المعتمدة: **8 حالات كما في docs**؛ وتظل `canceled` مدعومة كحالة توافق للحملات المحفوظة سابقًا. | REQ-006, REQ-011, P3-02. |
| DEC-004 | APPROVED | Product Owner | 2026-12-27 | KPI المتأخر: استخدام **"قيد التنفيذ" بدل "متأخر" مؤقتًا** (بدون حقل تاريخ مستهدف). | REQ-003, P3-01, statistics. |
| DEC-005 | APPROVED | Product Owner | 2026-12-27 | نطاق MVP: **MVP أساسي**. يشمل: قفل دخول + CRUD أساسي (حملات/مساجد/عمال/ناقلين/مهام/مشتريات) + نسخ/استعادة آمنة + إعدادات فعالة. مؤجل: التقارير/PDF/Excel/واتساب، التبرعات/تقدير التكلفة/المعاملات المالية، توثيق الوسائط المتقدم/العلامة المائية، توليد الإشعارات التلقائي. لا يحسم هذا القرار تخطيط المسار اليدوي؛ راجع DEC-007. | REQ-007/012/013/019/020, P4 deferred. |
| DEC-006 | APPROVED | Product Owner + Tech Lead | 2026-12-27 | سياسة الاستعادة: **اختيار ملف + تأكيد + نسخة أمان تلقائية قبل الاستبدال**. | REQ-004, REQ-015, P1-04. |
| DEC-007 | APPROVED | Product Owner | 2026-12-27 | إدراج ترتيب المساجد/الزيارات يدويًا وترقيمها تلقائيًا ضمن MVP؛ تكامل الخرائط وGPS يبقيان خارج النطاق الحالي. | REQ-024, P3-09, Q-003. |
| DEC-008 | APPROVED | Product Owner | 2026-12-28 | مدة القفل التلقائي قابلة للاختيار بين **5 و15 دقيقة**؛ الافتراضي **5 دقائق**. | REQ-002, P1-02, P2-03, AC-115. |
| DEC-009 | APPROVED | Product Owner | 2026-12-28 | تأجيل SCN-043 رسميًا إلى ما بعد الإصدار الحالي؛ لا يُعامل السيناريو على أنه منفذ أو ناجح. يتطلب إدخاله لاحقًا تعريف السلوك ومعيار القبول وتحديث التتبع قبل التنفيذ. | P5-01, AC-028, E-MANUAL-001. |
| Q-001 | RESOLVED | Product Owner | 2026-12-27 | كلمة المرور: **إعداد عند أول تشغيل + إجراء reset موثق** (يوثق في runbook/README ضمن P6-02). | REQ-001, P1-01/P1-02. |
| Q-002 | RESOLVED | Tech Lead | 2026-12-27 | الحزم: **السماح بـ `file_picker` و`share_plus`**. | REQ-016, P1-03/P1-04. |
| Q-003 | RESOLVED | Product Owner | 2026-12-27 | يشمل MVP ترتيب المساجد/الزيارات يدويًا وترقيمها تلقائيًا؛ لا يشمل تكامل الخرائط أو GPS. | REQ-024, DEC-007, P3-09. |

## P0 scope and traceability review

| Requirement | Scope/status | Approved MVP boundary | Implementation/verification milestone |
| --- | --- | --- | --- |
| REQ-024 | `IN_SCOPE` / `CAPTURED` in the canonical manifest | Manual ordering and automatic visit numbering are included; maps/GPS are excluded. | `P3-09` / `WAVE-007`; regression verification in `P5-02` |

Product approval is represented by the Product Owner decision records above, including the dated `APPROVED` entry for DEC-007 and `RESOLVED` entry for Q-003. This record does not claim that map/GPS work has been implemented.
