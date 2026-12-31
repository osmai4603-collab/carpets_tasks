# سجل تحقق WP-P4-MEDIA-001

## القرار

**الحالة: INCONCLUSIVE — لم تعتمد الحزمة بعد.**

اجتازت اختبارات الوسائط المحددة والتحليل الساكن، لكن الأدلة الإلزامية من
التجربة التشغيلية على Android وفحص الملفات الفعلية ومراجعة المراجع المستقل
لم تكتمل بعد. لا يثبت هذا السجل استيفاء معايير القبول ولا يغيّر عقد التحقق.

## هوية الدليل وسلامته

| الحقل | القيمة |
| --- | --- |
| الحزمة | `WP-P4-MEDIA-001`, contract revision 2 |
| عقد التحقق | `VC-P4-MEDIA-001`, contract revision 2 |
| المخرج | `P4-MEDIA-FLOW` |
| وقت التسجيل | `2026-12-31T05:54:57+03:00` |
| المصدر | اختبارات Flutter محلية، تحليل ساكن، وفحص Android معزول جزئي |
| قاعدة Git | `8185780b1336bc8f6530f4408d8f3ee87868137b` |
| إصدار مساحة العمل | تغييرات غير ملتزمة؛ بصمات ملفات الوسائط أدناه |
| المراجعة المستقلة | قيد الانتظار |

## النتائج حسب معايير القبول

| المعيار | النتيجة | الأدلة / الفجوات |
| --- | --- | --- |
| `AC-P4-MEDIA-01` | **INCONCLUSIVE** | نجحت اختبارات التخزين وإعادة فتح قاعدة البيانات، لكن تجربة التقاط/اختيار ملف فعلي وإعادة عرضه بعد تشغيل بارد وربطه بسجل مهمة لم تكتمل بعد. |
| `AC-P4-MEDIA-02` | **INCONCLUSIVE** | نجح اختبار حفظ أصل الصورة دون تغيير وإنشاء مشتق منفصل واختبار العلامة العربية، واختبار الفيديو دون علامة مائية. لم يُجر بعد فحص خارجي لملفات الجهاز ومقارنة بصماتها وفق العقد. |
| `AC-P4-MEDIA-03` | **INCONCLUSIVE** | اجتازت اختبارات التخزين حالات نقص المساحة والحذف وفشل قاعدة البيانات ضمن الاختبارات المحددة. لم تُستكمل تجربة رفض الإذن والملف المعطوب وفشل الكتابة/الانقطاع على الجهاز، ولا قياس حدود أحجام ملفات فعلية. |

### EV-MEDIA-DEVICE-TRIAL

- تشغيل أولي ناجح لتطبيق التحقق المعزول `com.osm.carpets_tasks.p4verify`
  على جهاز Galaxy Note 9 / Android 10 سبق تأكيده.
- لم تُحفظ وسائط ولم تكتمل تجربة ربط ملف بمهمة خلال التشغيل الذي وثقته
  الجلسة. أُوقف تفاعلنا مع الجهاز بعد إبلاغ المستخدم أن وكيلًا آخر يجري
  التحقق على الجهاز نفسه؛ تُنتظر نتيجة ذلك الوكيل قبل إكمال هذا الدليل.
- لذلك لا توجد نتيجة قابلة للاعتماد لالتقاط الكاميرا/المعرض أو التشغيل البارد
  أو إعادة عرض وسائط مرتبطة بمهمة.

### EV-MEDIA-ORIGINAL-CHECK

- اختبار الخدمة يثبت بقاء الصورة الأصلية كما هي وإنشاء مشتق منفصل بعلامة
  عربية. كما يختبر عدم وضع علامة مائية على الفيديو.
- لم تُسجل بصمات ملفات أصل/مشتق منشأة عبر تجربة الجهاز؛ يبقى فحص المحتوى
  الفعلي المطلوب في العقد غير مكتمل.

### EV-MEDIA-ERROR-CASES

- اختبارات الخدمة وCubit تغطي نقص السعة، منع التكرار، وفشل حذف السجل مع
  إبقاء ملفات الأصل والمشتق.
- لا تتوفر أدلة جهاز لحالات رفض الصلاحيات أو الملف غير الصالح أو فشل الكتابة
  أو الانقطاع أثناء الحفظ. لم يُقَس حدّ حجم على الجهاز؛ لا يوجد حد اعتباطي
  للحجم في نطاق الحزمة.

## أوامر التحقق ونتائجها

| الأمر | النتيجة |
| --- | --- |
| `flutter test test/features/execution/data/media_storage_service_test.dart test/features/execution/data/media_capture_service_test.dart test/features/execution/data/media_persistence_integration_test.dart test/features/execution/presentation/cubit/media_cubit_test.dart test/core/database/sqlite_service_media_storage_migration_test.dart` | PASS — جميع الاختبارات المحددة، 14 اختبارًا |
| `flutter analyze` على ملفات التنفيذ والاختبار ذات الصلة | PASS — لا توجد ملاحظات |
| `git diff --check` | PASS |
| `flutter test test/features/execution test/core/database/sqlite_service_media_storage_migration_test.dart` | FAIL — اختبار `dashboard_statistics_section_test.dart` أخفق في توقع النص `"1000"`؛ الخطأ في واجهة إحصاءات غير متعلقة بالوسائط. نجحت اختبارات الوسائط ضمن هذا التشغيل. لم يُعدل هذا الاختبار لأنه خارج النطاق. |

## بصمات ملفات التنفيذ والاختبار

SHA-256 للملفات كما كانت وقت تسجيل الدليل:

| الملف | SHA-256 |
| --- | --- |
| `lib/features/execution/data/services/media_capture_service.dart` | `bcabac0a8530c3e4db2a528ffce8b6353b82cf023c4700fa3a48582e7187756c` |
| `lib/features/execution/data/services/media_storage_service.dart` | `01e5f7bfe26b449341768e5c04d4f0f4cfeda68830d0605e4a27db78b0ce3ee1` |
| `lib/features/execution/presentation/cubit/media_cubit.dart` | `bf7b58e34a9f40c805ea2c088148ae0c8d39b147510af09b1a3c13488ee62c19` |
| `lib/features/execution/presentation/pages/media_gallery_page.dart` | `e37b4268d002fb8d5cb022001bb8895632431a543b6b1ebda1691347c6d93714` |
| `lib/features/execution/data/models/media_model.dart` | `f9cd65fc258b6d453bd26f375155a0def16be31ffc546c20769ea07e94710905` |
| `lib/core/tables/media_table.dart` | `5a68850c9641e5b0ecc94c8f9be9696ef00279bbe3a1376721fe72566c868bf1` |
| `test/features/execution/data/media_storage_service_test.dart` | `ce7ae54dad15da20d004de889a3643a588259f5d871bf8d6ea75c827b5046a5d` |
| `test/features/execution/data/media_capture_service_test.dart` | `5f5bc019dd8d53a56cb88ba340dbf648a34a8de1b20edec2e342ee14af0797d9` |
| `test/features/execution/data/media_persistence_integration_test.dart` | `71d2e872180a917ad034abc71ab99f9d9b335c8263a4e1f5e88c8e642d3b3c24` |
| `test/features/execution/presentation/cubit/media_cubit_test.dart` | `b067cdee305a01639a103b22de5be3345e49f8fdce64a8c0c6404536ba4f9585` |
| `test/core/database/sqlite_service_media_storage_migration_test.dart` | `6a4e03dd662ee4a6143e877dcb0abff9a8f2cde995d55d9bfec50cab35868c52` |

## الإغلاق

1. استكمال أدلة تجربة Android والملفات الفعلية بواسطة وكيل الجهاز، دون التأثير
   على التطبيق الأساسي أو بياناته.
2. استكمال مراجعة مستقلة منفصلة وفق `INDEPENDENT_MEDIA_REVIEWER`.
3. إعادة تشغيل التحقق المتأثر بأي تغييرات، ثم تحديث هذا السجل بقرار قبول أو
   رفض موثق. إلى ذلك الحين تظل الحزمة **غير معتمدة**.

## ملحق التنفيذ المحلي — 2026-12-31

اجتازت مجموعة الاختبارات الكاملة `flutter test --concurrency=1 --reporter
compact` وعددها 151 اختباراً، واجتاز `flutter analyze` بلا ملاحظات. إخفاق
اختبار لوحة الإحصاءات الموصوف أعلاه لم يعد قائماً في التشغيل الحالي. بُني APK
debug بنجاح، لكن لا يوجد جهاز أو محاكي متصل في جلسة التنفيذ الحالية، لذلك لم
تتجدد أدلة الالتقاط والاختيار والتشغيل البارد أو فشل الوسائط على Android. تظل
الحزمة **INCONCLUSIVE** بانتظار تجربة الجهاز والمراجعة المستقلة. البصمات
الحالية في `../evidence/P4-local-execution-2026-12-31.md`؛ البصمات المدرجة
أعلاه تاريخية.
