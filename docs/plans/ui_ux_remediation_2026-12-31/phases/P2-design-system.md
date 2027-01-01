# المرحلة 3: نظام التصميم الموحد والمكونات المشتركة (WP-UIUX-DS-001)

- **الحزمة المرتبطة:** `WP-UIUX-DS-001` (`WAVE-002`)
- **المهارات المطلوبة:** `design-system-tokens-auditor`, `color-contrast-auditor`, `ui-design-principles-auditor`

## الهدف

بناء وتوحيد Design Tokens ومكونات الواجهة المشتركة (`Buttons`, `Cards`, `InputFields`) في الوضعين الفاتح والداكن مع تحقيق متطلبات تباين WCAG 2.2 AA والالتزام بـ `ui_standards.md`.

## النطاق الأساسي

- إصلاح `AppTheme.appBarTheme.iconTheme` (`colorScheme.onSurface` / `primary` بدلاً من `onPrimary` على خلفية `surface`).
- تحسين تمييز `CardThemeData` في الوضعين وخاصة الوضع الداكن (Surface contrast & border).
- ضبط `inputDecorationTheme`: استخدام `AppRadius.borderRadiusSmall` (**8.0px**) بدلاً من `borderRadiusMedium` (12.0px)، وتصحيح التعليق المضلل الحالي في `lib/core/theme/app_theme.dart`، وتقليل `contentPadding` وتوحيد الارتفاع/العرض.
- إزالة الألوان الثابتة مثل `Colors.deepOrange/orange/amber/indigo/teal/grey` في `missions_page.dart` وغيرها واستبدالها بـ `ColorScheme` / `ThemeExtension`.
- توثيق المواصفة في `docs/UI_DESIGN_SYSTEM_SPECIFICATION.md`.

## مصفوفة Light/Dark Mode الإلزامية (14 فئة مسماة)

يجب توثيق وفحص كل فئة في الوضعين الفاتح والداكن:

1. AppBar
2. Buttons (Filled/Outlined/Text/Icon)
3. Cards
4. TextFields/InputDecoration
5. Dropdowns/Selectors
6. Chips/Badges
7. Tables/DataRows
8. Tabs
9. NavigationBar
10. Dialogs (التأكيد/العرض فقط)
11. Empty/Error/Loading states
12. Typography
13. Icons
14. Surfaces/Dividers/Section backgrounds

## معايير القبول المرتبطة

- AC-UIUX-DS-01..04 (انظر عقد WP/VC).
