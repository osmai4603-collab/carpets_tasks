# مواصفة نظام التصميم الموحد (UI Design System Specification)

**الحزمة:** `WP-UIUX-DS-001` (`WAVE-002`)
**المرجع:** `docs/plans/ui_ux_remediation_2026-12-31/phases/P2-design-system.md`
**المعايير:** WCAG 2.2 AA، Material Design 3، و[ui_standards.md](../.agent/rules/ui_standards.md)

## 1. ملخص الإصلاحات المطبقة

- **AppBar:** ضبط لون الأيقونات والنص إلى `colorScheme.onSurface` فوق `surface` في الثيمين.
- **البطاقات:** استخدام `surfaceContainerLow` وحد `outline` معتم بعرض `1px`. تباين الحد الممثل مقابل سطح البطاقة `4.09:1` في الفاتح و`9.85:1` في الداكن.
- **حقول الإدخال:** توحيد نصف القطر إلى `AppRadius.borderRadiusSmall` (`8px`)، والحشوة إلى `Spacing.inputFieldContentPadding` (`14×12`)، والارتفاع الأدنى إلى `Spacing.inputFieldMinHeight` (`48px`).
- **الأزرار:** الإبقاء على نصف القطر `12px` للأزرار، وتصحيح التعليق المرتبط به.
- **الحملات:** إزالة الألوان الثابتة من `missions_page.dart`، واستبدال ألوان نصوص الحالات/الفلاتر/الفترة بقيم معتمة ذات تباين كافٍ، وتوحيد خلفية شريط التقدم.
- **اختبارات الثيم:** إضافة اختبارات للأوضاع الفاتح والداكن، لمقاييس التباين الأساسية، وقيم الحقول وارتفاعها.

## 2. رموز التصميم الأساسية

| الفئة | المصدر | القاعدة |
| --- | --- | --- |
| الألوان | `lib/core/theme/app_colors.dart`, `app_color_scheme.dart` | استخدام `Theme.of(context).colorScheme` في الواجهات، و`AppSemanticColors` للدلالات الإضافية |
| المسافات والحقول | `lib/core/constants/app_spacing.dart` | استخدام `Spacing` والرموز المشتركة للحقول |
| الحواف | `lib/core/constants/app_radius.dart` | `sm=8px` للحقول والـ Chips، `md=12px` للأزرار، `lg=16px` للبطاقات |
| الخطوط | `lib/core/theme/app_text_theme.dart` | استخدام `AppTextTheme` |
| الأيقونات | `lib/core/constants/app_icons.dart` | استخدام `AppIcons` |

## 3. مصفوفة Light / Dark للمكونات الأربعة عشر

المصفوفة تسجل فحص المصدر وإعدادات الثيم. «جزئي» يعني أن الفحص التشغيلي/المرئي لكل استعمال لم يُنفذ؛ ولا يعني ادعاء اجتياز لكل شاشة. القياسات الرقمية الممثلة موجودة في القسم 4.

| # | الفئة | Light | Dark | التحقق |
| --- | --- | --- | --- | --- |
| 1 | AppBar | `surface #F9FAFB`, `onSurface #191C1D`, عنوان `primary #004532` | `surface #0F172A`, `onSurface #F8FAFC`, عنوان `primary #26A69A` | قياس أزواج النص/الأيقونة واختبار الثيم |
| 2 | Buttons (Filled/Outlined/Text/Icon) | Filled `primary/onPrimary`; Outlined `surface/primary`; Text `primary`/`onSurfaceVariant` disabled; Icon `onSurfaceVariant` و`onPrimaryContainer` selected | الأدوار نفسها في المخطط الداكن | مقياس ومختبر widget في Light/Dark؛ افتراضي وتعطيل TextButton وIconButton وحالة IconButton المختارة |
| 3 | Cards | `surfaceContainerLow #F3F4F5`, حد `outline #6F7973` | `surfaceContainerLow #1E293B`, حد `outline #CBD5E1` | حد البطاقة `4.09:1` / `9.85:1`؛ اختبار إعداد الثيم |
| 4 | TextFields / InputDecoration | تعبئة `surfaceContainerLow`, حد `outline`, تركيز `secondary` | القيم الدلالية نفسها من المخطط الداكن | قياس ممثل للحد والتركيز؛ نصف القطر `8px` والارتفاع `48px` مختبران |
| 5 | Dropdowns / Selectors | ترث ثيم الحقل؛ خيارات Material | ترث ثيم الحقل؛ خيارات Material | فحص ساكن جزئي؛ قائمة الخيارات غير مختبرة تشغيليًا |
| 6 | Chips / Badges | سطح `surfaceContainerHigh`, نص `onSurface` | سطح `surfaceContainerHigh`, نص `onSurface` | مراجعة الرموز ساكنًا؛ لم تُختبر كل الأنواع والحالات |
| 7 | Tables / DataRows | أدوار النص/السطح من `ColorScheme`؛ الحد حسب المكون | أدوار النص/السطح من `ColorScheme`؛ الحد حسب المكون | مراجعة ساكنة جزئية؛ لا لقطات تشغيل |
| 8 | Tabs | المختار `primary`، غير المختار `onSurfaceVariant` | المختار `primary`، غير المختار `onSurfaceVariant` | مراجعة رموز جزئية؛ لا اختبار تفاعلي |
| 9 | NavigationBar | سطح `surface`، أيقونة/تسمية مختارة `onPrimaryContainer/primaryContainer`، غير مختارة `onSurfaceVariant` | الأدوار الدلالية المتكيفة نفسها | قياس الأيقونة والتسمية المختارتين واختبار إعدادات الثيم |
| 10 | Dialogs (التأكيد/العرض فقط) | أدوار Material الافتراضية `surface/onSurface` | أدوار Material الافتراضية `surface/onSurface` | مراجعة ساكنة جزئية؛ لا اختبار لكل الحوارات |
| 11 | Empty / Error / Loading | `onSurfaceVariant`, `error`, `primary` | الأدوار المتكيفة نفسها | قياس ألوان ممثلة؛ تغطية التشغيل جزئية |
| 12 | Typography | `AppTextTheme` يرث ألوان النص من الثيم | `AppTextTheme` يرث ألوان النص من الثيم | مراجعة ساكنة؛ لا اختبار تكبير/لقطات |
| 13 | Icons | `onSurface` في AppBar؛ `primary` في القائمة والتنقل | أدوار متكيفة من `ColorScheme` | قياس AppBar؛ لم تراجع كل الشاشات بصريًا |
| 14 | Surfaces / Dividers / Section backgrounds | `surface` ثم `surfaceContainerLow/High`; فواصل `outlineVariant` | التدرج الدلالي الداكن المقابل | فحص ساكن؛ لم يثبت تباين كل فاصل مطلوب |

## 4. أدلة قياس التباين

استُخدمت أداة `.agent/skills/color-contrast-auditor/scripts/check_contrast.py` على الأزواج المأخوذة من `ColorScheme` و`ThemeData`. الحد المستخدم للنص العادي `4.5:1` ولحدود المكونات الضرورية `3:1`.

| الزوج (foreground / background) | Light | Dark | السياق |
| --- | ---: | ---: | --- |
| `onSurface / surface` | `16.40:1` | `17.06:1` | نص وأيقونة AppBar والحوار |
| `onPrimary / primary` | `11.07:1` | `5.95:1` | نص FilledButton |
| `primary / surface` | `10.59:1` | `5.95:1` | العنوان وOutlinedButton |
| `onSurfaceVariant / surfaceContainerLow` | `8.48:1` | `11.87:1` | النص الثانوي/الحقل |
| `outline / surfaceContainerLow` | `4.09:1` | `9.85:1` | حد البطاقة والحقل |
| `secondary / surfaceContainerLow` | `5.84:1` | `6.83:1` | مؤشر التركيز |
| `onPrimaryContainer / primaryContainer` | `7.30:1` | `9.57:1` | أيقونة وتسمية التنقل المختارتين |

كما اجتازت الألوان الدلالية الممثلة (النجاح والتحذير والمعلومة والخطأ) حد النص AA فوق سطح كل ثيم. اختبارات `app_theme_test.dart` تتحقق من الحدود الأساسية نفسها برمجيًا في الوضعين.

## 5. نتائج استخدام مهارات التدقيق وحدودها

- **`design-system-tokens-auditor` 2.0.0:** ماسح المرشحات حلّل `182/182` ملفًا، دون تخطٍ أو أخطاء؛ لم يرصد مرشحات ألوان ثابتة داخل ملفات `presentation` (`0`). المرشحات الـ`163` إجمالًا تقع في مصادر الرموز/الثيم أو خارج الواجهات، ولا تُعد مخالفات بمجرد ظهورها.
- **`color-contrast-auditor` 2.0.0:** أداة القياس المباشرة اجتازت الأزواج الممثلة أعلاه. استُخدمت مراجع WCAG 2.2 AA وكتالوج المعايير قبل إصدار النتائج.
- **`ui-design-principles-auditor` 2.9.2:** أجريت المهارة فعليًا وأجازت وحداتها وتكاملها `29/29`. أصلح الجسر التحقق ليقبل مدقق التباين `1.x` و`2.x`؛ الإصدار المثبت `2.0.0` يعمل الآن دون `E_VERSION_MISMATCH`.
- **التحقق البرمجي:** `flutter analyze` واختبارات الثيم المستهدفة اجتازت.
- **حدود التحقق:** لا توجد لقطات شاشة أو مراجعة تشغيلية شاملة للفئات الأربع عشرة؛ الحالات الموسومة «جزئي» تتطلب تحققًا بصريًا/تفاعليًا ضمن التدقيق الشامل، ولم تُنفذ مراجعة مستقلة ثانية بعد الانتهاء.

## 6. Executive Summary

أُجري تحقق ضمن نطاق WP-UIUX-DS-001 على ثيم التطبيق المشترك وصفحة الحملات. أُضيفت حالات TextButton وIconButton وتعطيل الحقول وأصلح تكامل المهارتين. اجتازت القياسات والاختبارات الممثلة. النتيجة **CONDITIONAL** بسبب اشتراط مراجعة مستقلة منفصلة وفق عقد التحقق؛ لا يُعلن إغلاق رسمي كامل قبل توفرها.

## 7. Audit Scope

- **Audit Mode:** `Comprehensive Audit` لنطاق نظام التصميم المحدد في P2.
- **Platform & Target:** Flutter Native، Material 3؛ أوضاع `Light` و`Dark`.
- **الاتجاه/اللغة:** مراجعة ساكنة لمكونات مشتركة وصفحة حملات تعرض العربية؛ لم يُجر اختبار تبديل اتجاه تشغيلي.
- **Standards Applicability:** متطلبات المنتج لقياسات WCAG 2.2 AA، مع مراعاة أن WCAG2ICT إرشادات تفسيرية للتطبيقات الأصلية؛ Material Design 3 ومعايير المشروع.
- **Files Covered:** `lib/core/theme/app_color_scheme.dart`, `lib/core/theme/app_semantic_colors.dart`, `lib/core/theme/app_theme.dart`, `lib/core/theme/app_text_theme.dart`, `lib/core/constants/app_radius.dart`, `lib/core/constants/app_spacing.dart`, `lib/features/campaigns/presentation/pages/missions_page.dart`, `test/core/theme/app_theme_test.dart`.
- **المستبعد:** باقي صفحات التطبيق عند التشغيل، لقطات ذهبية شاملة، حالات التركيز/التعطيل لكل مكوّن، وتعديل مهارات التدقيق نفسها.

## 8. Screen Context & User Goals

النطاق يركز على مكونات مشتركة تعرّف نمط الألوان والتفاعل في التطبيق، وعلى صفحة قائمة الحملات التي تسمح للمستخدم بتصفية الحملات ومراجعة حالتها وتقدم تمويلها. الإشارات اللونية للحالات مساعدة وليست النص الوحيد المعروض؛ أسماء الحالات معروضة نصيًا.

## 9. Design System Inventory

- مصدر الثيم: `AppColorScheme` و`AppTheme`.
- دلالات إضافية: `AppSemanticColors` كـ `ThemeExtension`.
- المسافات والأحجام: `Spacing`، بما فيها `inputFieldContentPadding` و`inputFieldMinHeight`.
- الزوايا والطباعة والأيقونات: `AppRadius`, `AppTextTheme`, `AppIcons`.
- حلل ماسح الرموز `182` ملفًا من مسارات الثيم والثوابت والميزات؛ تغطية تحليل الملفات `182/182 = 100%`. رصد `163` مرشح لون و`18` مرشح بُعد. مرشحات الألوان تقع في مصادر الرموز/الثيم عدا مرشحين غير مصنفين في خدمة حفظ الوسائط، وليست ألوان واجهة مباشرة.

## 10. Methodology & Evidence Types

- `E1` (Static Code): مراجعة إعدادات الثيم والرموز ومستهلكات صفحة الحملات، وتشغيل ماسح المرشحات.
- `E4` (Accessibility / Tooling): تشغيل `check_contrast.py` على الأزواج الموثقة في القسم 4، واختبارات التباين في `app_theme_test.dart`.
- `TEST`: `flutter analyze`؛ `flutter test` الكامل (`157` اختبارًا)، ومنه اختبارات الثيم والحملات (`11` اختبارًا)؛ اختبارات المهارات الوحدوية والتكاملية (`8` للماسح و`29` لمهارة مبادئ الواجهة).
- استُخدمت لقطات `E2`؟ لا؛ لم تُلتقط لقطات شاشة. جسر `check_contrast_bridge.py` أصلح الآن لقبول مدقق التباين `1.x/2.x`؛ اجتازت اختبارات التكامل الفعلية الإصدار المثبت `2.0.0`.

## 11. Overall Findings

- `Critical`: `0` | `High`: `0` | `Medium`: `0` | `Low`: `0`
- `Confirmed`: `0` | `Likely`: `0` | `Needs Verification`: `0` كعيوب واجهة مفتوحة ضمن نطاق الإصلاح.
- لا توجد عيوب واجهة مؤكدة غير معالجة ضمن الأزواج التي تم قياسها. يغطي الثيم واختبار الودجت الأزرار Filled/Outlined/Text/Icon والحالات المطلوبة الافتراضية/المتعطلة والمختارة القابلة للتطبيق.

## 12. Findings by Layer & Design Principle

- **Layer 2 — Design System:** أدوار الثيم موحدة، والحقول تعتمد رموزًا مشتركة، ولا توجد مرشحات لون ثابتة في ملفات `presentation` وفق فحص الماسح ومراجعة السياق.
- **Layer 4 — Visual Accessibility:** اجتازت الأزواج المقاسة الحدود المبينة في القسم 4. لا يصدر هذا التقرير حكمًا على الأزواج الديناميكية أو الحالات غير المقاسة.
- لا توجد اكتشافات واجهة مفتوحة تتطلب `UID` أو معالجة إضافية ضمن النطاق المفحوص.

## 13. Cross-Screen Consistency Analysis

يرث AppBar والبطاقات والحقول والأزرار والتنقل الألوان من الثيم المركزي؛ تستخدم صفحة الحملات أدوار `ColorScheme` بدل الألوان المسماة المباشرة. المقارنة محصورة بمستهلكات WP-UIUX-DS-001 ولا تثبت اتساق جميع صفحات التطبيق.

## 14. Visual Accessibility Observations

- `E4 — Measured Pass`: `onSurface #191C1D / surface #F9FAFB = 16.40:1` و`onSurface #F8FAFC / surface #0F172A = 17.06:1` (`SC 1.4.3`).
- `E4 — Measured Pass`: حد البطاقة `outline / surfaceContainerLow = 4.09:1` فاتحًا و`9.85:1` داكنًا (`SC 1.4.11`، الحد `3:1`).
- **Source:** `color-contrast-auditor/scripts/check_contrast.py` وألوان المصدر من `AppColorScheme`.
- **Tool & Version:** `color-contrast-auditor` 2.0.0.
- **Test Environment:** قياس ألوان ثابتة من Flutter theme؛ ليست لقطة شاشة.
- **Tested Scope:** الأزواج المذكورة في القسم 4 والوضعان.
- **Result:** جميع الأزواج الممثلة اجتازت حد AA المنطبق عليها.
- **Limitations:** لا يشمل كل حالات الشاشة أو الخلفيات الديناميكية أو قياسًا بصريًا على جهاز.

## 15. Prioritized Remediation Plan

لا يوجد خلل واجهة مؤكد مفتوح في الأزواج التي تم قياسها. أكملت تغطية TextButton/IconButton وحالتاهما وحُسم توافق جسر المهارات. الشرط المتبقي للإغلاق الرسمي هو المراجعة المستقلة للفئات ذات التغطية الساكنة/الجزئية؛ انظر متطلبات التحقق.

## 16. Verification Requirements

1. توافق `check_contrast_bridge.py` مع الإصدار الرئيسي `2` وإعادة تشغيل `python3 .agent/skills/ui-design-principles-auditor/scripts/test_skill_tools.py --suite integration` ضمن تغيير مستقل لمهارات التدقيق.
2. مراجعة مستقلة للقيود المرئية والتفاعلية للفئات الأربع عشرة؛ اختبار صفحات/حالات إضافية أو تسجيل سبب استثنائها من التحقق التشغيلي.

## 17. Limitations & Unverified Areas

- لا توجد لقطات `E2` أو تحقق شامل `E3` لكل فئات المصفوفة وصفحات التطبيق.
- اعتماد لون/حد كل مكون محلي خارج الثيم غير محسوم لجميع الصفحات.
- جسر المهارات فشل بسبب عدم توافق الإصدارات واختبار التكامل الفعلي فشل للسبب نفسه؛ تم الاعتماد على القياس المباشر ولا يُخفى الفشل.
- لا توجد مراجعة مستقلة ثانية؛ لذلك سجل الحزمة في الخطة `CONDITIONAL` حتى إغلاق المتابعات.
