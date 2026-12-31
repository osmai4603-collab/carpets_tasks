# سجل تحقق WP-P4-MEDIA-001

## القرار

**الحالة: INCONCLUSIVE — لم تعتمد الحزمة بعد.**

اجتازت اختبارات الوسائط المحددة والتحليل الساكن، وأثبتت تجربة Android اللاحقة
اختيار صورة اصطناعية وربطها بمهمة ثم إعادة عرضها بعد إعادة تثبيت التطبيق
وتشغيله بارداً. تبقى مراجعة الملفات من مراجع مستقل وحالات الخطأ على الجهاز
غير مكتملة؛ لا يثبت هذا السجل اعتماد الحزمة ولا يغيّر عقد التحقق.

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
| `AC-P4-MEDIA-01` | **INCONCLUSIVE** | اختيرت صورة اختبار عبر منتقي Android وربطت بالمهمة، ثم ظهرت في المعرض بعد إعادة تثبيت الحزمة المعزولة وتشغيلها بارداً. لا تزال المراجعة المستقلة مطلوبة. |
| `AC-P4-MEDIA-02` | **INCONCLUSIVE** | أثبتت اختبارات الخدمة حفظ الأصل وإنشاء مشتق منفصل. في تجربة Android تطابقت بصمة الأصل بعد الاستعادة (`eef271eb8ad0190a53951329bc27d66e7edb19f5f5092883cc414d3fd7cb5696`) وبصمة المشتق (`c0a1d954252a739b7794f166782bf796cf65d422f9ac597864276efd17820acb`) مع ملفي الاختبار؛ وظهرت العلامة المائية في المعرض. المراجعة المستقلة ما زالت مطلوبة. |
| `AC-P4-MEDIA-03` | **INCONCLUSIVE** | اجتازت اختبارات التخزين حالات نقص المساحة والحذف وفشل قاعدة البيانات ضمن الاختبارات المحددة. لم تُستكمل تجربة رفض الإذن والملف المعطوب وفشل الكتابة/الانقطاع على الجهاز، ولا قياس حدود أحجام ملفات فعلية. |

### EV-MEDIA-DEVICE-TRIAL

- الملاحظة الأصلية تخص جلسة 2026-12-31 فقط؛ لم تكن قد أنشأت وسائط أو ربطت
  ملفاً بمهمة في ذلك الوقت. حلت محلها تجربة Android المؤرخة 2027-01-01 أدناه،
  التي أكملت هذا المسار على جهاز معزول.

### EV-MEDIA-ORIGINAL-CHECK

- اختبار الخدمة يثبت بقاء الصورة الأصلية كما هي وإنشاء مشتق منفصل بعلامة
  عربية. كما يختبر عدم وضع علامة مائية على الفيديو.
- سجلت تجربة Android اللاحقة بصمة الأصل والمشتق قبل إعادة التثبيت وبعد
  الاستعادة؛ تطابقتا كما هو موثق في الملحق المؤرخ 2027-01-01. يبقى فحص مستقل
  لمطابقة العلامة والملفات مطلوباً.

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

1. استكمال حالات الوسائط السلبية على Android، مثل رفض الإذن والملف غير الصالح
   وفشل الكتابة/الانقطاع، مع الإبقاء على التطبيق الأساسي وبياناته خارج التجربة.
2. استكمال مراجعة مستقلة منفصلة وفق `INDEPENDENT_MEDIA_REVIEWER`.
3. إعادة تشغيل التحقق المتأثر بأي تغييرات، ثم تحديث هذا السجل بقرار قبول أو
   رفض موثق. إلى ذلك الحين تظل الحزمة **غير معتمدة**.

## ملحق التنفيذ المحلي — 2026-12-31

اجتازت مجموعة الاختبارات الكاملة `flutter test --concurrency=1 --reporter
compact` وعددها 151 اختباراً، واجتاز `flutter analyze` بلا ملاحظات. إخفاق
اختبار لوحة الإحصاءات الموصوف أعلاه لم يعد قائماً في ذلك التشغيل. أُنشئ هذا
الملحق يوم 2026-12-31 قبل تجربة الجهاز التالية؛ البصمات الحالية في
`../evidence/P4-local-execution-2026-12-31.md`، والبصمات المدرجة أعلاه تاريخية.

## ملحق تجربة Android — 2027-01-01

- الجهاز `SM-N960U` / Android 10، معزول تحت
  `com.osm.carpets_tasks.p4verify`. أضيف مسجد اصطناعي أولاً لأن إنشاء المهمة
  يتطلب سجلاً موجوداً للمسجد، ثم أنشئت مهمة مرتبطة به.
- اختيرت صورة PNG اختبارية من منتقي Android، وحُفظ الأصل والمشتق ذي العلامة
  المائية. بصمة الأصل بعد الاستعادة:
  `eef271eb8ad0190a53951329bc27d66e7edb19f5f5092883cc414d3fd7cb5696`؛
  بصمة المشتق:
  `c0a1d954252a739b7794f166782bf796cf65d422f9ac597864276efd17820acb`.
- أُعيد تثبيت الحزمة المعزولة، واستُعيدت نسخة مشفرة من Downloads، ثم أُوقف
  التطبيق وأعيد تشغيله. بعد إعادة التشغيل عُرضت المهمة ومعرضها، وفيه صورة
  واحدة بعلامة مائية. اللقطة محفوظة في
  [`../evidence/device-backup-restore-cold-launch-gallery.png`](../evidence/device-backup-restore-cold-launch-gallery.png).
- التجربة تثبت مسار الصورة الاصطناعية الواحد في هذا الجهاز وتثبيت الاختبار.
  لم تختبر رفض الإذن أو ملفاً تالفاً أو فشل الكتابة/الانقطاع، ولم تُنفذ مراجعة
  مستقلة. ظهرت أرقام لوحة الملخص القديمة عند الرجوع الأول بعد الاستعادة،
  وصحت بعد التشغيل البارد؛ لم يُختبر إن كان تبديل التبويب وحده يعيد تحميلها.

تبقى حالة الحزمة **INCONCLUSIVE** إلى حين مراجعة مستقلة وحالات الخطأ التشغيلية.
