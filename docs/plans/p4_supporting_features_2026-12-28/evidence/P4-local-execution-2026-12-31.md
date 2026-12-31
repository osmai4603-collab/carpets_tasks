# دليل التنفيذ والتحقق المحلي — P4

**الخطة:** `PLAN-CARPETS-P4-SUPPORTING-FEATURES`  
**تاريخ التسجيل:** 2026-12-31، Asia/Aden  
**حالة مساحة العمل:** تغييرات محلية غير ملتزمة فوق `2e3648f16aac76cc998029c03977922de784a002`.

## ما نُفذ

- **FIN-SETTLE:** تصحيح استعلام FIFO الذي كان يفشل بسبب اسم عمود ملتبس، وإضافة مزود اتصال قابل للحقن، واختبار إعادة الطلب المتزامن من isolateين مستقلين ومفتاح idempotency واحد.
- **BACKUP:** إضافة أرشيف ZIP مشفر AES-256 يضم قاعدة البيانات والوسائط الأصلية والمشتقات، و`manifest.json` مع SHA-256 والحجم وإصدار قاعدة البيانات، وفحص المحتوى قبل الاستبدال. الاستعادة تُحضّر الملفات أولاً، تحتفظ بنسخة استرداد مشفرة، وتعيد قاعدة البيانات والوسائط عند الفشل. واجهة الإعدادات تطلب كلمة مرور وتتيح مشاركة الأرشيف، والاستعادة تقبل ZIP والنسخ القديمة `.db` مع بيان غياب الوسائط.
- **REPORT:** تصحيح اختبار التصدير لقراءة الأنواع الرقمية التي ينتجها Excel والتحقق من عملة تقرير المساجد؛ اجتازت اختبارات مصدر البيانات والتصدير لجميع أنواع التقارير الخمسة.
- **اختبارات قاعدة البيانات/التكلفة:** تحديث توقع إصدار الاستعادة إلى v22، وإضافة جدول وعينة YER إلى fixture ترحيل الحالات، وربط اختبار واجهة التكلفة بتنسيق العملة المعتمد.

## نتائج الأوامر

| الأمر | النتيجة |
|---|---|
| `flutter test --concurrency=1 --reporter compact` | PASS — 151 اختباراً |
| `flutter analyze` | PASS — لا توجد ملاحظات |
| `dart format` للملفات المعدلة | PASS — 19 ملفاً، لا تغييرات تنسيق متبقية |
| `git diff --check` | PASS |
| `flutter pub get --offline` | PASS |
| `flutter gen-l10n` | PASS |
| `flutter build apk --debug` | PASS — `build/app/outputs/flutter-apk/app-debug.apk` |
| `adb devices -l` | لا يوجد جهاز أو محاكي متصل في هذه الجلسة |

SHA-256 لملف APK debug: `b1bb261ad04e7defa60e8b0c40fe8aeb332717cd7fd942e7790f4ceeb906df5c`.

## ملحق تجربة Android — 2027-01-01

- الجهاز: `SM-N960U`، Android 10. ثُبّت APK في الحزمة المعزولة
  `com.osm.carpets_tasks.p4verify` فقط؛ بقيت حزمة التطبيق الأصلية خارج التجربة.
- وفق توضيح المستخدم، أُنشئ سجل مسجد اصطناعي قبل المهمة لأن التطبيق يشترط
  وجود المسجد عند إنشاء المهمة. أُنشئت حملة `P4DeviceTestCampaign` ومسجد
  `P4TestMosque` ومهمة مرتبطة به، ثم أُرفقت صورة اختبار مصطنعة بعلامة مائية.
- ملف النسخة المشفر `p4-device-backup-with-media.zip` حجمه 12,323 بايت،
  SHA-256: `b3088b09696458bad6444a1f47c361437e0f46b0892a9a9d23475e96a2112ba3`.
  احتوى الأرشيف DB بحجم 266,240 بايت، مشتق الصورة 2,264 بايت، الصورة الأصلية
  406 بايت و`manifest.json` بحجم 658 بايت. نُقل من مساحة التطبيق إلى المضيف
  ثم إلى مجلد Downloads على الجهاز، وتطابقت البصمة في الطرفين.
- أُزيلت الحزمة المعزولة وأُعيد تثبيتها، ثم اختير الأرشيف من Downloads
  واستُعيدت البيانات بكلمة مرور الاختبار. فحص SQLite أعاد `integrity_check=ok`
  ووجد سجل حملة واحداً ومسجداً واحداً ومهمة واحدة وسجل وسائط واحداً.
- بصمة الصورة الأصلية بعد الاستعادة بقيت
  `eef271eb8ad0190a53951329bc27d66e7edb19f5f5092883cc414d3fd7cb5696`؛
  بصمة المشتق ذي العلامة المائية بقيت
  `c0a1d954252a739b7794f166782bf796cf65d422f9ac597864276efd17820acb`.
- أُوقف التطبيق وأُعيد تشغيله بعد الاستعادة. بعد فتح قفل التطبيق ظهرت الحملة
  والمهمة في الواجهة، وعرض معرض المهمة الصورة الواحدة بعلامتها المائية.
  اللقطة محفوظة في
  [`device-backup-restore-cold-launch-gallery.png`](device-backup-restore-cold-launch-gallery.png)
  وبصمتها `0aa1bcba7785928bf29add6293f7e549ccdc7b9d048f87609962904ad4273b91`.
- عند الرجوع الأول إلى لوحة الملخص ظهرت أرقامها القديمة؛ بعد التشغيل البارد
  عرضت اللوحة حملة واحدة ومهمة معلقة واحدة وميزانية YER 1,000. لم يُختبر إن
  كان تبديل التبويب يعيد تحميل اللوحة. يحتاج تحديث الملخص فور الرجوع من
  الاستعادة إلى مراجعة قبل اعتباره سلوكاً نهائياً.
- محاولة أقدم بأرشيف فارغ عرضت تأكيد استعادة ثم ظهرت ملاحظة Flutter
  `_dependents.isEmpty`. لم تتكرر في تجربة إعادة التثبيت الكاملة أعلاه، ولم
  يُحسم سبب المحاولة الأقدم. لا توجد تجربة إعادة تشغيل كاملة للجهاز، ولا اختبار
  حقن أعطال على Android، ولا مشاركة فعلية للأرشيف المحتوي على بيانات اختبار
  عبر هدف مشاركة؛ استدعاء ورقة مشاركة النظام سبق إثباته بنسخة أولية فارغة.

## حدود القبول

- الاختبارات محلية وببيانات اصطناعية؛ لم تُستخدم قاعدة بيانات إنتاجية.
- سجل 2026-12-31 لا يشمل تجربة Android؛ ملحق 2027-01-01 أعلاه يثبت الاستعادة بعد إعادة تثبيت على الجهاز نفسه والوسائط بعد تشغيل بارد. لم تُختبر استعادة على جهاز ثانٍ أو تسليم الإشعارات واستعادتها بعد إقلاع الجهاز.
- لا توجد مراجعة مالية/نسخ احتياطي/تقارير مستقلة لهذه البصمة. نتيجة اختبارات المنفذ لا تحقق متطلب `SEPARATE_REVIEWER`.
- لذلك يظل P4 مفتوحاً. سجلات FIN-SETTLE وBACKUP وREPORT تبقى غير معتمدة حتى إغلاق أدلة المراجعة والجهاز المحددة في عقودها.

## بصمات ملفات التنفيذ والاختبار

البصمات أدناه تخص الملفات المعدلة في مساحة العمل عند إنشاء هذا الدليل؛ لا تشمل هذا الدليل أو APK.

| الملف | SHA-256 |
|---|---|
| `lib/features/control/data/datasources/backup_local_data_source.dart` | `d31c0cfc8a137753a0b34bc9982bdc24ea2d7385d6403d16ea8bfa79fcee1bcf` |
| `lib/features/control/data/datasources/backup_local_data_source_impl.dart` | `2f4a9f2e93094983e2debf566f9b1f457557bb688c970ae55be94724272184b4` |
| `lib/features/control/data/repositories/backup_repository_impl.dart` | `f436cf5dc97beecba1733391e343db3accc422ca84d6f10fb0caed1c7d18170d` |
| `lib/features/control/domain/repositories/backup_repository.dart` | `066d9c1dab34d1076287fa545fe67d32f396207d863d0e6c922b9e56025376a0` |
| `lib/features/control/domain/use_cases/backup_database_use_case.dart` | `d91449b5bb593940f319acf90e5834419f482177521b9cf23cf3b815e59dfe2c` |
| `lib/features/control/domain/use_cases/restore_database_use_case.dart` | `72d924ba4ed66c7ec751a00c3a73d5e400f4145a0950a1ba0b464d41cb2c6154` |
| `lib/features/control/presentation/cubit/settings_cubit.dart` | `d17ca77bf5116d512679b56eee9db907d3776db552454e0c6f969a3bf6d2d0c9` |
| `lib/features/control/presentation/pages/settings_page.dart` | `2de63ab0490874f53332c77c7376c5ee9b70452040b35a6b663bce77ffa44f16` |
| `lib/features/control/presentation/widgets/restore_picker_widget.dart` | `7543364377706eac4d4d907a6a523f3d87c13105cdc32fb2597b9af174c3195f` |
| `lib/features/finances/data/datasources/settlement_ledger_data_source.dart` | `a2bb2ac1fe23e24bce9ec3faffad15fbc49111e2b3051a55e79868734da98d2c` |
| `lib/l10n/app_ar.arb` | `8896de26f77c410dcc5964612d70cebcfff94028cb0ec62bee9e9fd934bd6819` |
| `lib/l10n/app_en.arb` | `7fad311466a3dad5e5a9a6bbce994d17cdd820dbd08861021b791bf01de9ab83` |
| `lib/l10n/app_localizations.dart` | `6a93fd74014851e57fd48a7e7747d706cfacce6e63fded1ecac00abdcb555259` |
| `lib/l10n/app_localizations_ar.dart` | `7a66ec5d432d7cc22964edea5b2c62b1e45f104fc5c91d44b7d9c3ed4652a2f2` |
| `lib/l10n/app_localizations_en.dart` | `75cf4cb64525de1935ff5bc24e10a4745fc3597453add5151da158a27c5d7e51` |
| `pubspec.lock` | `ee4b820a90429b27260648fe03b97591172269c708666fb164254ab7f2f0e360` |
| `pubspec.yaml` | `f4e8b2e5ffb199efa134b10c22e9c04da1ca4a8c3d920bf8787e3d6422cf63a7` |
| `test/core/database/sqlite_service_donor_backup_restore_test.dart` | `213c370a10bf78b1f31a8f4250aa13d8567712c5df2133ebdf3f32a1334463ae` |
| `test/core/database/sqlite_service_mission_status_migration_test.dart` | `8e5b89f08236f4ba36e173b5b51e5e88813a263701f8327d09775d8c86b28922` |
| `test/features/campaigns/presentation/pages/cost_estimate_page_test.dart` | `9f0262737143c6f1a2b7ec23ad064d57648171e8c859f037dc172b76147e144f` |
| `test/features/control/data/datasources/backup_local_data_source_impl_test.dart` | `dfaea1284958d9ee35564318e16fd1bb8255d3d1b24f43933fbaa59c6b13c560` |
| `test/features/finances/data/settlement_ledger_data_source_test.dart` | `922cb7dc5e2ad2b30116465fad065044d0a25310ad83cf973a44859a1211cf3e` |
| `test/features/reports/data/report_export_service_test.dart` | `81a17879070223789b0853d179b429aef48cc033f21efa2049f282fe6904d051` |
