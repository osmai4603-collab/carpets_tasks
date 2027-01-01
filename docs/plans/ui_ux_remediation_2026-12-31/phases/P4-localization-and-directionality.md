# المرحلة 5: التوطين، الاتجاهية، الحقول الرقمية، وشريط التنقل (WP-UIUX-L10N-001)

- **الحزمة المرتبطة:** `WP-UIUX-L10N-001` (`WAVE-004`)
- **المهارات المطلوبة:** `typography-readability-auditor`, `responsive-layout-auditor`

## الهدف

1. نقل كافة النصوص الثابتة (Hardcoded Strings) من الصفحات والـ Cubits و`lib/core/widgets/**` إلى `app_ar.arb` و`app_en.arb` وفق `localization_rules.md`.
2. إزالة النص الثابت `'إدارة سجاد المساجد'` من `lib/app.dart` واستخدام `onGenerateTitle`/مفتاح ترجمة.
3. ضبط الاتجاهية (`TextDirection`) على مستوى التطبيق في `CarpetsApp` بناءً على اللغة (`ar` -> RTL، `en` -> LTR) وإزالة `Directionality(textDirection: TextDirection.rtl)` المكررة في الصفحات الخمس: `missions_page.dart`, `purchase_form_page.dart`, `add_transporter_page.dart`, `resources_page.dart`, `add_worker_page.dart`.
4. فرض اتجاه `LTR` على الحقول الرقمية (أرقام الهواتف، المعرفات، الأرقام المرجعية) حتى في الواجهة العربية دون تغيير اتجاه النموذج.
5. تحسين تسميات وارتفاع `NavigationBar` في `dashboard_page.dart` (إزالة قيد `height: 60` وتقصير تسمية `Resources Management` وغيرها مع الحفاظ على `Semantics` للوصول).
6. توثيق المخرج `docs/LOCALIZATION_AND_DIRECTIONALITY_AUDIT.md`.
