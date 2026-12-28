# P5-01 — تقرير الاختبارات الآلية

- **التاريخ:** 2026-12-28
- **البيئة:** Flutter test runner على Linux x64
- **حالة AC-027:** PASS؛ 30 اختبارًا ناجحًا في التشغيل التسلسلي للمجموعة الموسعة.
- **حالة المهمة:** قيد التنفيذ؛ لا يغلق هذا التقرير AC-028 أو تحقق Android.

## تشغيل P5-01 الموسع

```text
flutter test --concurrency=1 --timeout 2m test/features/auth/data/auth_local_service_test.dart test/features/auth/presentation/auth_gate_test.dart test/features/auth/presentation/auto_lock_test.dart test/features/control/data/datasources/backup_local_data_source_impl_test.dart test/features/control/data/datasources/backup_local_data_source_restore_test.dart test/features/control/presentation/widgets/restore_picker_widget_test.dart test/features/control/presentation/settings_application_test.dart test/features/control/presentation/cubit/dashboard_cubit_test.dart test/features/control/presentation/pages/dashboard_navigation_test.dart
```

**النتيجة:** 30 اختبارًا ناجحًا، 0 فاشلة.

تغطي المجموعة إعداد كلمة المرور وتسجيل الدخول وتغييرها وإعادة تعيينها، رفض كلمة المرور النصية القديمة، بوابة التشغيل الأولى، رفض كلمة المرور الخاطئة، مهلة القفل واستئناف التطبيق، إنشاء نسخة SQLite صالحة ومؤرخة، الاستعادة مع نسخة أمان، رفض الملفات التالفة/غير المتوافقة/المفقودة، والتراجع عند فشل إعادة فتح قاعدة البيانات. كما تشمل تطبيق إعدادات الثيم واللغة والعملة، واختبارات Dashboard Cubit وإحالة التنقل القديمة.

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

## التوازي والقيود

المجموعة الموسعة مع التوازي الافتراضي أخفقت مرة بسبب تهيئة SQLite FFI/الأصول الأصلية، وفي تشغيل آخر تجاوز اختبار الاستعادة مهلة الاختبار الافتراضية البالغة 30 ثانية. اجتاز اختبار الاستعادة منفردًا 5/5، ثم اجتازت المجموعة الموسعة 30/30 عند تشغيلها تسلسليًا مع مهلة اختبار دقيقتين. لذا وثّق أمر التشغيل التسلسلي لإعادة إنتاج النتيجة.

نجاح اختبارات widget وSQLite وحده لا يثبت المشاركة أو منتقي الملفات أو دورة حياة جهاز حقيقي؛ أُجريت هذه الفحوص على الجهاز بشكل منفصل أدناه. بُني APK Debug لـARM64 وشُغّل على `SM-N960U` بنظام Android 10 بعد مسح بيانات الحزمة بتفويض المستخدم.

## تحقق Android اليدوي

- الجهاز: `SM-N960U` (`crownqltesq`)، Android 10؛ الحزمة `com.osm.carpets_tasks`.
- بصمة SHA-256 لملف APK المثبت: `a35a138d48adb763ed811157d4e1fadc530eb6af07af7c6bb7fcf21f59e7df80`.
- شوهدت شاشة التشغيل الأول وشاشة القفل؛ رُفضت كلمة مرور خاطئة برسالة `Incorrect password` وقُبلت الصحيحة ووصل التطبيق إلى لوحة التحكم.
- بعد تفعيل القفل التلقائي (5 دقائق)، أدى الانتقال إلى الخلفية ثم استئناف التطبيق إلى ظهور شاشة القفل. لم يُنتظر انتهاء مهلة الخمول كاملة على الجهاز.
- تحوّل الثيم إلى داكن واللغة إلى English؛ بقيت بعض التسميات بالعربية، والعملة المعروضة YER دون عنصر تحكم لتغييرها.
- أُنشئت نسخة SQLite مؤرخة وظهرت واجهة مشاركة Android. لم تُحدد وجهة خارجية أو يُرسل الملف إلى مستلم.
- استُعيدت نسخة الاختبار من خلال منتقي ملفات Android بعد تأكيد الاستبدال؛ ظهرت رسالة نجاح وأُنشئت نسخة أمان.
- رُفض ملف SQLite تالف. بقيت بصمة قاعدة البيانات الحالية قبل/بعد المحاولة متطابقة (`ea9b9521d03f8be30fc42960a6ccefe863a98aa27f23d6c3beefc7bbfa521955`) ولم تُنشأ نسخة أمان إضافية.
- SCN-005 وSCN-006 لم يُتحقق منهما تفاعليًا، وSCN-043 لا يملك توقعًا موثقًا. قائمة التحقق تسجل الحالات الجزئية والقيود؛ لم يوقعها QA، ولذلك تبقى AC-028 وP5-01 غير مكتملتين.
