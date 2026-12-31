# المرحلة 6: إصلاح العيوب الوظيفية وإدارة الحالة (WP-UIUX-FUNC-001)

- **الحزمة المرتبطة:** `WP-UIUX-FUNC-001` (`WAVE-005`)
- **المهارات المطلوبة:** `usability-heuristics-auditor`, `performance_auditor`, `architecture-auditor`

## الهدف
1. **إعادة تحميل الإعدادات:** إيقاف بث `SettingsLoading()` عند تحديث الإعدادات في `SettingsCubit.updateSettings`، وعزل تحديث `ThemeMode`/`Locale` في `CarpetsApp` بحيث لا يعيد بناء أو تصفير حالة الصفحات وموضع التمرير؛ ومراجعة بقية شاشات التطبيق للسبب نفسه.
2. **خارطة الطريق (Roadmap):** تشخيص وإصلاح الشاشة البيضاء في `RouteOrderSection` / `mission_tasks_page.dart` ودعم حالات Loading / Success / Empty / DataSource Failure / Parsing Failure / Partial Data / Retry مع تسجيل الأخطاء.
3. **قائمة الحملات (Campaign List):** تشخيص وإصلاح الشاشة البيضاء في `missions_page.dart` / `MissionsCubit` ودعم كافة الحالات مع عدم استخدام Mock Data.
