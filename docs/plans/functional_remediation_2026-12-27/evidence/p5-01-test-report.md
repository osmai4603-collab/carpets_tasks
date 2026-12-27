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

نجاح اختبارات widget وSQLite لا يثبت مشاركة الملف عبر Android، أو منتقي الملفات الفعلي، أو سلوك التطبيق على دورة حياة جهاز حقيقي. بعد التشغيل الآلي، ظهر جهاز `SM N960U` بنظام Android 10، لكن الحزمة `com.osm.carpets_tasks` مثبتة مسبقًا؛ لم يُفتح التطبيق ولم تُمس بياناته. اختبار الاستعادة قد يبدل قاعدة بيانات التطبيق، لذلك ينتظر التنفيذ تأكيد أن بيانات الجهاز قابلة للتغيير أو جهاز/تثبيت اختبار مستقل.
