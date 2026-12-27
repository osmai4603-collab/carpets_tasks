# سجل التحقق

## WAVE-002 — 2026-12-27

شُغّلت الاختبارات المستهدفة عبر مشغّل اختبارات VS Code على عشرة ملفات:

- `test/features/auth/data/auth_local_service_test.dart`
- `test/features/auth/presentation/auth_gate_test.dart`
- `test/features/control/data/datasources/backup_local_data_source_impl_test.dart`
- `test/core/database/sqlite_service_purchase_migration_test.dart`
- `test/features/finances/data/purchase_model_test.dart`
- `test/features/human_resources/presentation/pages/mosques_page_test.dart`
- `test/features/human_resources/presentation/cubit/mosques_cubit_test.dart`
- `test/features/human_resources/presentation/cubit/workers_cubit_test.dart`
- `test/features/human_resources/presentation/cubit/transporters_cubit_test.dart`
- `test/features/human_resources/presentation/pages/resources_crud_validation_test.dart`

**النتيجة:** 28 اختبارًا ناجحًا، 0 فاشلة.

### حالة معايير القبول — التحقق الأول

- **P1-01 / AC-001, AC-002:** نجحت اختبارات إعداد كلمة المرور والتحقق وتغييرها، واختبار بوابة التشغيل الأولى. كانت المراجعة الأمنية المستقلة معلقة وقت التحقق الأول.
- **P1-03 / AC-004:** نجح اختبار تصدير SQLite والتحقق من سلامة الملف والبيانات. **AC-005** ينتظر اختبار المشاركة/الحفظ على جهاز Android.
- **P2-01 / AC-112:** نجحت اختبارات ترحيل بيانات v13، والحفاظ على المعرّفات والقيم، وإيقاف الترحيل بأمان عند قيمة غير معروفة. اختبارات CRUD/الملخص end-to-end لـ **AC-007/AC-008** ما زالت مطلوبة.
- **P3-05 / AC-015:** نجحت اختبارات إضافة/تعديل/حذف/بحث المساجد والتعامل مع قيد السجل المرتبط.
- **P3-06 / AC-016:** نجحت اختبارات CRUD والتحقق للعاملين والناقلين.

لم يُجرَ تحقق Android يدوي لهذه الموجة. لا تُعد نتيجة الاختبارات المستهدفة اعتمادًا لبوابات PG0..PG8 أو إغلاقًا للمخاطر التي تتطلب تحققًا مستقلًا أو على الجهاز.

## WAVE-002 — استكمال المعايير المفتوحة

- **P1-01:** مراجعة مصدر مستقلة أكدت أن التحقق هو PBKDF2-SHA256 بإصدار موثق وملح عشوائي 16 بايت، ولا يُحفظ verifier نصي لكلمة المرور. أُصلح التعامل مع إكمال الإعداد بعد إزالة الشاشة، وتُمسح مدخلات كلمة المرور بعد نجاح الإعداد/الدخول. **5 اختبارات مصادقة نجحت.** هذه مراجعة مصدر واختبارات، وليست اختبار اختراق للمنصة.
- **P1-03:** أُثبت إنشاء ملف SQLite صالح ومؤرخ. لا يوجد جهاز Android متصل؛ لذلك لم تُفتح نافذة المشاركة الأصلية. يحقق تصدير الملف نفسه البديل الصريح في AC-005 («نافذة المشاركة/الحفظ على الجهاز أو تصدير الملف»)، ومسار المشاركة عبر `share_plus` موجود في الإعدادات. لا ندعي تحقق نافذة Android.
- **P2-01:** اختبارات SQLite/repository/cubit أثبتت تخزين وإعادة تحميل كل أنواع المواد المعروضة، وانعكاس الإضافة/التعديل/الحذف على القائمة والملخص. **8 اختبارات مشتريات/ترحيل نجحت**، وتشمل تغطية AC-112 الموجودة.
- **P3-05 وP3-06:** لا تغييرات إضافية؛ معاييرها اجتازت 28 اختبارًا في التشغيل المستهدف السابق.

بعد هذه التعديلات، أُعيد تشغيل مجموعة الاختبارات المستهدفة للموجة: **28 ناجحًا، 0 فاشلة**. كما نجحت اختبارات المتابعة المنفصلة للمصادقة (5) والمشتريات/الترحيل (8).

بذلك تحققت معايير القبول AC-001/002/004/005/007/008/112/015/016 لكل مهام WAVE-002. نافذة المشاركة الأصلية على Android لم تُختبر يدويًا، لكن ذلك ليس شرطًا لإغلاق AC-005 لأن بديل تصدير الملف المنصوص عليه قد تحقق. بوابات PG0..PG8 تبقى خارج نطاق إغلاق هذه الموجة.

### تشغيل مجموعة المستودع

شُغّلت ملفات الاختبار الاثنا عشر في المستودع: **33 ناجحًا و3 فاشلة**. الإخفاقات الثلاثة في `test/features/campaigns/presentation/pages/missions_page_test.dart`؛ جميعها تتعطل أثناء بناء `BlocProvider` لأن `MockMissionsCubit.stream` يعيد `null`. هذا الملف لم يتغير في WAVE-002، ولا يوجد تشغيل baseline سابق يثبت هل كانت الإخفاقات موجودة قبل الموجة.

## WAVE-003 — 2026-12-27

شُغّلت مجموعة مركزة عبر مشغّل اختبارات VS Code على تسعة ملفات:

- `test/features/auth/presentation/auth_gate_test.dart`
- `test/features/auth/presentation/auto_lock_test.dart`
- `test/features/auth/data/auth_local_service_test.dart`
- `test/features/control/presentation/widgets/restore_picker_widget_test.dart`
- `test/features/control/data/datasources/backup_local_data_source_impl_test.dart`
- `test/features/control/data/datasources/backup_local_data_source_restore_test.dart`
- `test/core/database/sqlite_service_purchase_migration_test.dart`
- `test/features/finances/data/purchase_model_test.dart`
- `test/features/finances/data/purchase_persistence_integration_test.dart`

**النتيجة:** 27 اختبارًا ناجحًا، 0 فاشلة.

### حالة معايير القبول

- **P1-02 / AC-003:** اجتازت اختبارات بوابة الدخول والقفل عند الخمول/استئناف التطبيق مع تمكين/تعطيل الإعداد والانتقالات المتكررة.
- **P1-04 / AC-006, AC-009:** اجتازت اختبارات الاستعادة والنسخ الاحتياطي والتعامل مع الملفات غير الصالحة/غير المتوافقة والفشل والتراجع. دُمج `RestorePickerWidget` في صفحة الإعدادات بدل مسار الملف الثابت.
- **P2-02 / AC-102:** اجتازت اختبارات المشتريات والترحيل؛ الإجماليات والعملات تتسق مع الإنشاء والتعديل والحذف وإعادة التحميل.

لم يُجرَ تحقق يدوي على جهاز Android. اختبارات المصدر لا تُغلق المراجعة المستقلة المطلوبة لـRISK-001؛ يبقى الخطر المتبقي مرتفعًا حتى اختبار استعادة/تراجع ممثل ومراجعة مستقلة. هذا التشغيل مركز على WAVE-003 ولا يمثل تشغيلًا كاملًا لمجموعة المستودع أو اعتمادًا لبوابات PG0..PG8.

ملاحظة إعداد: يستخدم القفل التلقائي خمس دقائق كقيمة احتياطية عندما لا تكون مدة الخمول مضبوطة؛ لم يُعثر على قرار منتج يوثق القيمة الافتراضية، لذا يلزم توحيدها مع إعداد المدة في P2-03.
