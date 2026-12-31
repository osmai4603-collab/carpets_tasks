# المرحلة 6: إصلاح العيوب الوظيفية وإدارة الحالة (WP-UIUX-FUNC-001)

- **الحزمة المرتبطة:** `WP-UIUX-FUNC-001` (`WAVE-005`)
- **المهارات المطلوبة:** `usability-heuristics-auditor`, `performance_auditor`, `architecture-auditor`

## الهدف
1. **إعادة تحميل الإعدادات:** تشخيص سبب إعادة البناء الكامل ثم إصلاحه عبر: إيقاف بث `SettingsLoading()` أثناء `updateSettings` في `SettingsCubit`، وتحديث `AppSettingsController/Settings` محلياً دون إعادة إنشاء مسارات/حالة؛ الحفاظ على `navigatorKey` ثابت في `lib/app.dart`، وعزل أثر تغيير `ThemeMode/Locale` بحيث لا يصفّر موضع التمرير أو حالة النماذج المفتوحة.
2. **خارطة الطريق (Roadmap):** تشخيص السبب الجذري للشاشة البيضاء في `RouteOrderSection` / `mission_tasks_page.dart` قبل التعديل (null/استثناء/حالة غير معالجة)، ثم دعم الحالات: Loading / Success / Empty / DataSource Failure / Parsing Failure / Partial Data / Retry مع تسجيل الأخطاء.
3. **قائمة الحملات (Campaign List):** تشخيص السبب الجذري للشاشة البيضاء في `missions_page.dart` / `MissionsCubit` قبل التعديل، ثم دعم نفس حالات العرض وعدم استخدام Mock Data.

## مخرجات التشخيص الإلزامية (قبل STEP-02/03/04)
- مسار التكاثر (خطوات + شاشة).
- السبب الجذري (ملف/سطر/حالة).
- الإصلاح المقترح وأثره على الحالة.
- اختبار منع تكرار العطل.
