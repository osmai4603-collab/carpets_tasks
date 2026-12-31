# المرحلة 7: تدقيق واستكمال تعدد العملات وسلامة البيانات المالية (WP-UIUX-CURR-001)

- **الحزمة المرتبطة:** `WP-UIUX-CURR-001` (`WAVE-006`)
- **المهارات المطلوبة:** `sqlite3_management`, `functional-auditor`

## خط الأساس الفعلي (مُصحح)
- `lib/core/database/sqlite_service.dart`: `_version = 22`.
- جدول `currencies` موجود منذ `v21`.
- `migrateCurrencyRules` موجود ويُستدعى في `v22`.
- `AppSettingsController` يدعم `supportedCurrencies` ولا يفرض تحويل `SAR -> YER`.

## الهدف
1. **تدقيق** نموذج/جدول العملات (`currencies`) القائم وفق ISO 4217 (3 أحرف إنجليزية كبيرة مثل `YER`, `USD`, `SAR`, `EUR`) مع الحالة والدقة العشرية (بدون إعادة إنشاء من الصفر).
2. مراجعة واكتمال `currency_code` في جداول وكيانات الماليات (`missions`, `mission_donors`, `donor_reconciliations`, `cost_estimates`, `purchases`, `worker_transactions`, `transporter_transactions`) وأي مسار مالي مرتبط.
3. إزالة استخدام `localization.currencyRial` الثابت في الواجهات (`resources_page.dart`, `purchase_form_page.dart`, `purchases_list_page.dart` وغيرها إن وُجد) واستبداله برمز عملة السجل/الإعداد.
4. تحديث تقارير PDF/Excel لعرض `currency_code` لكل مبلغ وتفصيل المجاميع حسب العملة (DEC-UIUX-005) ومنع جمع عملات مختلفة في مجموع واحد دون تحويل موثق.
5. ضمان الدقة العشرية وسلامة الترحيل/الاستعادة (`v16..v22 -> v23+` حيث `v23+` مخصص لـ `mosque_personnel` ولنظام العملات القائم أثر توافق فقط).
6. توثيق المخرج `docs/MULTI_CURRENCY_IMPLEMENTATION_REPORT.md`.

## نطاق الملفات المتوقع (ضمن write_scope)
- `lib/core/database/**`, `lib/core/tables/**`, `lib/core/currency/**`, `lib/core/utils/**`
- `lib/features/finances/**`, `lib/features/campaigns/**`, `lib/features/control/**`, `lib/features/reports/**`, `lib/features/human_resources/**`
- `lib/l10n/**`, `lib/app.dart`, `test/**`
