# مراحل خطة التنفيذ

الخطة: `PLAN-CARPETS-FUNCTIONAL-REMEDIATION` v1.3.0 — الحالة: `READY_WITH_OPEN_ITEMS`

المرجع التنفيذي الوحيد هو [`../execution-plan.json`](../execution-plan.json). الفهرس العام والملخص في [`../README.md`](../README.md). لا تعتبر هذه الملفات تصريحًا بالتنفيذ المتوازي.

## الفهرس

- [P0 — Code-Level Baseline & Product Decisions](./P0-code-level-baseline-product-decisions.md)
- [P1 — Data Safety & Access Control](./P1-data-safety-access-control.md)
- [P2 — Data Model & Settings Consistency](./P2-data-model-settings-consistency.md)
- [P3 — Core CRUD & Execution Flows](./P3-core-crud-execution-flows.md)
- [P4 — Supporting Finance/Media/Notifications/Reports](./P4-supporting-finance-media-notifications-reports.md)
- [P5 — Verification & Hardening](./P5-verification-hardening.md)
- [P6 — Documentation & Release Readiness](./P6-documentation-release-readiness.md)

## ملاحظات

- أُغلقت P0-01 وP0-02 بعد مراجعة AC-100/101/030/111؛ أدلة الإغلاق E-PLAN-001/002 في البيان. لا يرفع ذلك حالة الخطة إلى `BASELINED`.
- تم حسم DEC-001..DEC-007 وQ-001..Q-003؛ route ordering اليدوي وترقيم الزيارات ضمن MVP (راجع `../decisions.md`).
- تم تأجيل نطاق P4 (التبرعات/المعاملات/تقدير التكلفة/الوسائط المتقدمة/توليد الإشعارات/التقارير) حسب DEC-005 (MVP أساسي).
- تنفيذ REQ-024 في P3-09؛ خرائط/GPS خارج النطاق الحالي.
- الخطة ليست `BASELINED`: كل بوابات PG0..PG8 تنتظر إعادة التقييم المستقل على v1.3.0.
- `../execution-plan.md` مسودة تاريخية مستبدلة، وليست مرجعًا لهذه المراحل.
