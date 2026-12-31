# المرحلة 7: دعم تعدد العملات وسلامة البيانات المالية (WP-UIUX-CURR-001)

- **الحزمة المرتبطة:** `WP-UIUX-CURR-001` (`WAVE-006`)
- **المهارات المطلوبة:** `sqlite3_management`, `functional-auditor`

## الهدف
1. إنشاء نموذج وجدول العملات (`currencies`) وفق ISO 4217 (3 أحرف إنجليزية كبيرة مثل `YER`, `USD`, `SAR`, `EUR`) مع الحالة والدقة العشرية.
2. إضافة `currency_code` لجداول وكيانات الماليات (`missions`, `mission_donors`, `donor_reconciliations`, `cost_estimates`, `purchases`, `worker_transactions`, `transporter_transactions`).
3. إزالة تحويل `SAR -> YER` القسري في `lib/app.dart` وإزالة تثبيت `localization.currencyRial` في الواجهات والتقارير.
4. ضمان الدقة العشرية ومنع جمع مبالغ بعملات مختلفة دون تحويل موثق، وتنفيذ ترحيل آمن للبيانات القديمة مع توافق النسخ الاحتياطي والاستعادة.
5. توثيق المخرج `docs/MULTI_CURRENCY_IMPLEMENTATION_REPORT.md`.
