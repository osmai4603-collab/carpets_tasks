# P5-01 — تقرير الاختبارات الآلية

- **التاريخ:** 2026-12-28
- **البيئة:** Flutter test runner على Linux x64
- **حالة AC-027:** PASS؛ 32 اختبارًا ناجحًا في آخر تشغيل تسلسلي للمجموعة الموسعة.
- **حالة المهمة:** قيد التنفيذ؛ لا يغلق هذا التقرير AC-028 أو تحقق Android.

## تشغيل P5-01 الموسع

```text
flutter test --reporter=compact --concurrency=1 --timeout 2m test/features/auth/data/auth_local_service_test.dart test/features/auth/presentation/auth_gate_test.dart test/features/auth/presentation/auto_lock_test.dart test/features/control/data/datasources/backup_local_data_source_impl_test.dart test/features/control/data/datasources/backup_local_data_source_restore_test.dart test/features/control/presentation/widgets/restore_picker_widget_test.dart test/features/control/presentation/settings_application_test.dart test/features/control/presentation/cubit/dashboard_cubit_test.dart test/features/control/presentation/pages/dashboard_navigation_test.dart test/features/execution/presentation/pages/dashboard_localization_test.dart
```

**النتيجة الحالية:** 32 اختبارًا ناجحًا، 0 فاشلة.

تغطي المجموعة إعداد كلمة المرور وتسجيل الدخول وتغييرها وإعادة تعيينها، رفض كلمة المرور النصية القديمة، بوابة التشغيل الأولى، رفض كلمة المرور الخاطئة، مهلة القفل واستئناف التطبيق، إنشاء نسخة SQLite صالحة ومؤرخة، الاستعادة مع نسخة أمان، رفض الملفات التالفة/غير المتوافقة/المفقودة، والتراجع عند فشل إعادة فتح قاعدة البيانات. كما تشمل تطبيق إعدادات الثيم واللغة والعملة، منتقي استعادة مترجمًا بالعربية والإنجليزية، وترجمة نصوص Dashboard والحملات والموارد، واختبارات Dashboard Cubit وإحالة التنقل القديمة.

اجتاز `flutter analyze --no-fatal-infos` الملفات الأربعة المعدلة دون أخطاء؛ بقيت ملاحظة معلوماتية واحدة سابقة في `resources_page.dart` حول استيفاء نص غير ضروري.

## تشغيلات مساندة

| الأمر | النتيجة |
| --- | --- |
| `flutter test test/features/control/presentation/cubit/dashboard_cubit_test.dart` | 3 ناجحة، 0 فاشلة |
| `flutter test test/features/control/data/datasources/statistics_local_data_source_impl_test.dart` | 2 ناجحة، 0 فاشلة |

هذه تشغيلات منفصلة عن مجموعة AC-027؛ لا تثبت تجربة لوحة التحكم أو التنقل يدويًا على Android.

## تشغيلات تكميلية

| الأمر | النتيجة |
| --- | --- |
| مجموعة المصادقة والقفل والنسخ/الاستعادة (الستة ملفات الأولى من الأمر أعلاه) | 21 ناجحة، 0 فاشلة |
| `flutter test test/features/control/data/datasources/backup_local_data_source_restore_test.dart` | 5 ناجحة، 0 فاشلة |

## إعادة تشغيل P6-01

أُعيد تشغيل الأمر التسلسلي الموسع أعلاه على worktree الحالية باستخدام Flutter 3.44.6 / Dart 3.12.2. النتيجة: **32 ناجحة، 0 فاشلة، exit code 0**. هذا يؤكد AC-027 آليًا فقط؛ ولا يغلق AC-028 أو يحل محل اعتماد QA المستقل.

## التوازي والقيود

المجموعة الموسعة مع التوازي الافتراضي أخفقت مرة بسبب تهيئة SQLite FFI/الأصول الأصلية، وفي تشغيل آخر تجاوز اختبار الاستعادة مهلة الاختبار الافتراضية البالغة 30 ثانية. اجتاز اختبار الاستعادة منفردًا 5/5، ثم اجتازت المجموعة الموسعة 32/32 عند تشغيلها تسلسليًا مع مهلة اختبار دقيقتين. لذا وثّق أمر التشغيل التسلسلي لإعادة إنتاج النتيجة.

نجاح اختبارات widget وSQLite وحده لا يثبت المشاركة أو منتقي الملفات أو دورة حياة جهاز حقيقي؛ أُجريت هذه الفحوص على الجهاز بشكل منفصل أدناه. بُني APK Debug لـARM64 وشُغّل على `SM-N960U` بنظام Android 10 بعد مسح بيانات الحزمة بتفويض المستخدم.

## تحقق Android اليدوي

- الجهاز: `SM-N960U` (`crownqltesq`)، Android 10؛ الحزمة `com.osm.carpets_tasks`.
- بصمات SHA-256 للبناءات المستخدمة: `a35a138d48adb763ed811157d4e1fadc530eb6af07af7c6bb7fcf21f59e7df80`، و`be3f8c9eef4350b3aa4ffbb1680f898fe8fc629010b87d61ae472e5079e6d239`، و`fc6281d9aaf42f98d79a2f4faa3b36619cb0a1df449d2f270378cc7128259c74` (البناء النهائي الذي تحقق عليه الخمول والتصدير).
- شوهدت شاشة التشغيل الأول وشاشة القفل؛ رُفضت كلمة مرور خاطئة برسالة `Incorrect password` وقُبلت الصحيحة ووصل التطبيق إلى لوحة التحكم.
- بعد تفعيل القفل التلقائي (5 دقائق)، أدى الانتقال إلى الخلفية ثم استئناف التطبيق إلى ظهور شاشة القفل. كما أدى ترك APK النهائي في الواجهة دون تفاعل خمس دقائق إلى شاشة القفل؛ قُبلت كلمة المرور الصحيحة بعد الاختبار.
- تحوّل الثيم إلى داكن واللغة إلى English؛ أُصلحت النصوص الثابتة في الإعدادات وDashboard والحملات والموارد. بعد تثبيت APK النهائي وإعادة تشغيل التطبيق ظلت اللغة والثيم كما اختيرَا، وظلت العملة YER وفق DEC-001؛ ظهرت واجهتا Dashboard وMissions بالإنجليزية.
- أُنشئت نسخة SQLite على APK النهائي وحُفظت محليًا في `/storage/emulated/0/Download/P5-01/carpets_backup_2026-12-28_03-28-58_1798417738346794.db`؛ الحجم 155648 بايت واجتازت `PRAGMA integrity_check`. بصمة الملف المنقول للتحقق `04f7af3a512916301dce1b184efd8b95e09d767916828ed69893134766aebc97`. لم يُرسل الملف إلى مستلم خارجي.
- استُعيدت نسخة الاختبار من خلال منتقي ملفات Android بعد تأكيد الاستبدال؛ ظهرت رسالة نجاح وأُنشئت نسخة أمان.
- رُفض ملف SQLite تالف. بقيت بصمة قاعدة البيانات الحالية قبل/بعد المحاولة متطابقة (`ea9b9521d03f8be30fc42960a6ccefe863a98aa27f23d6c3beefc7bbfa521955`) ولم تُنشأ نسخة أمان إضافية.
- فُتحت تبويبات لوحة التحكم الخمسة. بعد إنشاء حملة اختبار بميزانية 12500، طابقت المؤشرات وقيم SQLite المستقلة: حملة واحدة وميزانية 12500، دون مهام أو مصروفات.
- SCN-043 بانتظار تعريف أو تأجيل رسمي من Product Owner. قائمة التحقق لا تزال بانتظار توقيع QA Engineer المستقل عن قرار Product Owner، كما تتطلب بوابة إغلاق P5 مراجعة Tech Lead منفصلة؛ لذلك تبقى AC-028 وP5-01 غير مكتملتين.
