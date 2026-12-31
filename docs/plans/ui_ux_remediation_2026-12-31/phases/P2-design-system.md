# المرحلة 3: نظام التصميم الموحد والمكونات المشتركة (WP-UIUX-DS-001)

- **الحزمة المرتبطة:** `WP-UIUX-DS-001` (`WAVE-002`)
- **المهارات المطلوبة:** `design-system-tokens-auditor`, `color-contrast-auditor`, `ui-design-principles-auditor`

## الهدف
بناء وتوحيد Design Tokens ومكونات الواجهة المشتركة (`Buttons`, `Cards`, `InputFields`) في الوضعين الفاتح والداكن مع تحقيق متطلبات تباين WCAG 2.2 AA والالتزام بـ `ui_standards.md`.

## النطاق الأساسي
- إصلاح `AppTheme.appBarTheme.iconTheme` (`colorScheme.onSurface` / `primary` بدلاً من `onPrimary` على خلفية `surface`).
- تحسين تمييز `CardThemeData` في الوضعين وخاصة الوضع الداكن (Surface contrast & border).
- ضبط `inputDecorationTheme` (تقليل `BorderRadius` من 12px إلى 8px، وتقليل `contentPadding`، وتوحيد الارتفاع والعرض).
- إزالة الألوان الثابتة مثل `Colors.deepOrange/orange/amber/indigo/teal/grey` في `missions_page.dart` وغيرها واستبدالها بـ `ColorScheme` / `ThemeExtension`.
- توثيق المواصفة في `docs/UI_DESIGN_SYSTEM_SPECIFICATION.md` مع مصفوفة مراجعة الوضعين الفاتح والداكن لـ 14 فئة مكونات.
