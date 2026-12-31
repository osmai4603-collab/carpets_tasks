# سجل تحقق WP-P4-FIN-SETTLE-001

## القرار

**الحالة: INCONCLUSIVE — لا يجوز اعتماد الحزمة رسميًا بعد.**

اجتازت الاختبارات الاصطناعية الحالية معايير الترحيل وFIFO والمطابقة، كما
اجتازت حالات rollback وإعادة المحاولة والتنافس على قفل SQLite. لكن عقد التحقق
يشترط مراجعة مالية مستقلة من مراجع منفصل، ولم تُسجل موافقة كهذه على النسخة
المحددة أدناه. كذلك لم يثبت اختبار إعادة إرسال متزامنة من عمليتي كتابة
مستقلتين باستخدام واجهة الدفتر؛ اختبار التنافس يثبت رفض القفل دون كتابة جزئية
ثم نجاح إعادة المحاولة بعد تحريره.

هذا السجل يخص المخرج `P4-FINANCIAL-SETTLEMENT-LEDGER` فقط، ولا يشهد على بيانات
إنتاج أو معاملات مالية حقيقية أو اعتماد baseline خطة P4.

## هوية الدليل وسلامته

| الحقل | القيمة |
| --- | --- |
| حزمة العمل | `WP-P4-FIN-SETTLE-001`, revision 1 |
| عقد التحقق | `VC-P4-FIN-SETTLE-001`, revision 1 |
| المخرج | `P4-FINANCIAL-SETTLEMENT-LEDGER` |
| وقت تسجيل الأدلة | `2026-12-31T04:16:12+03:00` |
| المصدر | اختبارات Flutter محلية، SQLite مؤقتة، وبيانات اصطناعية |
| قاعدة Git | `aa8a8ba56426b6c03c3cfdb1915ea04a7ad6db5d` |
| بصمة إصدار مساحة العمل | `b8024eaa3462eb72e90da791ebf3445145c9fa89005d21792578106b98392657` |
| طريقة البصمة | SHA-256 لمخرجات `sha256sum` المرتبة حسب المسار للملفات في manifest أدناه |
| المراجعة المستقلة | مراجعة قراءة فقط وجدت فجوات تغطية أولية؛ أضيفت اختبارات لمعالجتها. لم تصدر مراجعة مالية مستقلة أو موافقة نهائية على هذه النسخة. |

البصمة تحدد نسخة ملفات التنفيذ والاختبار التالية، ولا تشمل هذا التقرير:

| الملف | SHA-256 |
| --- | --- |
| `lib/core/database/sqlite_service.dart` | `e287bf9f95ee169e02c135f776625eae565d330dd7f58cc6f2809a1ec630a175` |
| `lib/features/campaigns/presentation/pages/missions_page.dart` | `9712ef5cd899772462dd5296c0af784b9c125f4b8f48f7a3e1d14ce63f23642f` |
| `lib/features/finances/data/datasources/finances_local_datasource_impl.dart` | `5a619c196d03155191e3d699afc2fa28d77a344f888900ef32347efc03fcba2b` |
| `lib/features/finances/data/datasources/settlement_ledger_data_source.dart` | `fa001f624039d159aa98c60835e99665efe0d3276a913c3cb040a884a8b2c2d0` |
| `lib/features/finances/domain/entities/settlement_ledger_entity.dart` | `397acf6ba9e8a9ac1f7d9e70b20e3a21ff97662d2c233f476247a3562fd973b6` |
| `lib/features/finances/finances_injection.dart` | `b1be366b227d52d5b6e1be7c1deefbc21716e94cca0f2479d31518c47709e297` |
| `lib/features/finances/presentation/pages/settlement_ledger_page.dart` | `c71395aadbf18e532449a935c42314107215758a1986c157d1bd06f15993133b` |
| `lib/l10n/app_ar.arb` | `cabf365d195abe4b8f85dda373c2139dcce23844001efdb294d379cce50940dc` |
| `lib/l10n/app_en.arb` | `cc6f95de55b2d0e4cec12deedbd54eb314f6ced48234f38f69a41ccd173bbe32` |
| `lib/l10n/app_localizations.dart` | `938a14b72fd21b9b8d6504918e626468ab3ea31400ba30033c1e0856d28b1f3c` |
| `lib/l10n/app_localizations_ar.dart` | `226e0949033f4c7f3e1769523751ab3963b5af67e11715830d88a9dd0c41394c` |
| `lib/l10n/app_localizations_en.dart` | `cf2530a55761c5794ee7d588561653b2f135dafae5c3554c0e667dc2183f0bec` |
| `test/core/database/sqlite_service_donor_backup_restore_test.dart` | `84096b07d1e519a695794573a883438d9b087d734b52d43fd2d041ad2cf85e61` |
| `test/core/database/sqlite_service_financial_settlement_migration_test.dart` | `74849efb089d4ef28caa573a138232cdfb81e8d023d8744cf8eabc93727d48da` |
| `test/features/execution/data/mission_task_route_order_integration_test.dart` | `6d71641da018e2b196f6f7b07f66a3167b043d4c8cb81df28f42c547abb1980f` |
| `test/features/finances/data/settlement_ledger_data_source_test.dart` | `1d205973df213e26a3d2e7557cd5af89690cfb6adfaad6de97f36cdba219806e` |
| `test/features/finances/presentation/settlement_ledger_page_test.dart` | `2c52b88bd554a056f1e9976108d188a98b9d092fe412c6626691b3c55b8796d8` |

## نتائج معايير القبول

| المعيار | النتيجة | الدليل والحدود |
| --- | --- | --- |
| `AC-P4-SETTLE-01` | **PASS — بيانات اصطناعية** | ترحيل v16/v17 لا ينشئ قيودًا أو تخصيصات تاريخية، وإعادة الترحيل آمنة. استعادة نسخة v16 تحفظ معاملات العامل والناقل النشطة والمحذوفة منطقيًا بما فيها النوع والمبلغ والوصف والتاريخ وحالة الحذف؛ وتبقي `received_amount` كما هو. الالتزام الجديد يرفض غياب تاريخ الاستحقاق. اختبار المراجعة يسجل المصدر والقرار والوقت من دون استيراد المعاملة أو تغييرها. |
| `AC-P4-SETTLE-02` | **PASS — بيانات اصطناعية** | اختبارات FIFO تغطي دفعات قبل الالتزام وبعده، ومدفوعات متعددة والتزامات جزئية لكل من العامل والناقل، والرصيد غير المخصص، ومنع العبور بين الطرف والحملة. |
| `AC-P4-SETTLE-03` | **INCONCLUSIVE** | اجتازت إعادة الإرسال بالمفتاح نفسه، ورفض إعادة استخدامه مع بيانات مختلفة، وrollback عند فشل التدقيق وبعد إدراج حدث التخصيص، وإعادة المحاولة، وعكس القيد وإعادة إرسال العكس. كما اختُبر تعارض قفل بين اتصالين SQLite مستقلين: لا تُحفظ كتابة جزئية، ثم تنجح إعادة المحاولة بعد تحرير القفل. لكن اختبار إعادة إرسال الطلبات المتزامنة إلى واجهة الدفتر يستخدم `Future.wait` على data source واحد؛ لا يثبت سباق عمليتي كتابة مستقلتين عبر الواجهة ومفتاح idempotency مشترك. |
| `AC-P4-SETTLE-04` | **PASS — بيانات اصطناعية** | استعلامات SQL مستقلة طابقت المستحق والمدفوع والمتبقي وغير المخصص للعامل والناقل، بما فيها عكس دفعة ناقل. ظلت المعاملات التاريخية و`missions.received_amount` دون تغيير ولم تُنشأ لها قيود دفترية. لا توجد مطابقة على قاعدة مالية إنتاجية. |

## الأدلة والأوامر

| الدليل | النتيجة |
| --- | --- |
| `EV-SETTLE-MIGRATION` — `sqlite_service_financial_settlement_migration_test.dart` و`sqlite_service_donor_backup_restore_test.dart` | PASS — v16/v17، إعادة الترحيل، وعدم إضافة دلالات/تخصيصات تاريخية؛ استعادة v16 تحفظ السجلات النشطة والمحذوفة منطقيًا والقيم التاريخية. |
| `EV-SETTLE-FIFO-REPORT` — `settlement_ledger_data_source_test.dart` | PASS — FIFO متعدد الدفعات لكلا نوعي الأطراف، مبالغ جزئية وزائدة، وقيود الطرف والحملة. |
| `EV-SETTLE-ATOMIC-TESTS` — `settlement_ledger_data_source_test.dart` | PASS للحالات المختبرة — retries، idempotency، قفل متنافس باتصالين، rollback قبل/بعد حدث التخصيص، append-only، والعكس. يظل سباق عمليتي واجهة دفتر مستقلتين غير مثبت. |
| `EV-SETTLE-RECONCILIATION` — `settlement_ledger_data_source_test.dart` | PASS للحالات الاصطناعية — مطابقة مستقلة للعامل والناقل، بما فيها تاريخ عكس، والتحقق من عدم تغيير التاريخ المالي القديم. |
| `flutter test` | PASS — `119` اختبارًا |
| الاختبارات المركزة للترحيل/الاستعادة/البيانات/الواجهة | PASS — `21` اختبارًا |
| `flutter analyze` | PASS — لا توجد ملاحظات |
| `dart format --set-exit-if-changed` للملفات المختبرة | PASS |
| `git diff --check` | PASS |

مصدر الاختبارات قواعد SQLite مؤقتة وبيانات مصطنعة فقط. لم تُستخدم قاعدة
المستخدم أو نسخة إنتاج، ولم يُنفذ اختبار جهاز. اختبر قفل SQLite المتنافس
اتصالين مستقلين، بينما اختبار تكرار الطلب المتزامن نفسه محصور في isolate
واحد؛ لا ينبغي تفسير النتيجتين على أنهما اختبار ضغط متعدد العمليات.

## بوابة الاعتماد والمتابعة

لا تتحول الحالة إلى **ACCEPTED** إلا بعد:

1. مراجعة ومطابقة مالية مستقلة لهذه البصمة من مراجع منفصل يفي بدور
   `INDEPENDENT_FINANCIAL_LEDGER_REVIEWER`.
2. إغلاق فجوة التزامن بإثبات طلبين متزامنين من اتصالين مستقلين عبر واجهة
   الدفتر، أو توثيق قرار المراجع بأن اختبار قفل الاتصالين مع إعادة المحاولة
   يفي بالعقد.
3. تسجيل نتائج المراجع وموافقته مع مرجع الدليل والبصمة أعلاه.

إلى ذلك الحين، النتائج تثبت نجاح الاختبارات المحددة فقط، ولا تمنح اعتمادًا
رسميًا أو شهادة بصحة بيانات إنتاج.

## ملحق التنفيذ المحلي — 2026-12-31

عالج التنفيذ الحالي عيب SQL الذي كان يجعل تخصيص FIFO يفشل بسبب `amount`
ملتبس. أضيف اختبار إعادة إرسال متزامنة عبر isolateين مستقلين واتصالين SQLite
منفصلين وبمفتاح idempotency مشترك؛ عاد الطلبان إلى القيد نفسه دون إدخال مكرر.
لذلك أُغلقت فجوة التزامن التقنية المذكورة في سجل الاختبار السابق، وأصبحت
`AC-P4-SETTLE-03` **PASS ضمن اختبارات البيانات الاصطناعية**.

اجتازت المجموعة الكاملة `flutter test --concurrency=1 --reporter compact`
151 اختباراً، واجتاز `flutter analyze` بلا ملاحظات. تبقى الحالة الإجمالية
**INCONCLUSIVE** لأن مراجعة `INDEPENDENT_FINANCIAL_LEDGER_REVIEWER` لهذه البصمة
لم تصدر بعد. البصمات الحالية ونتائج التشغيل في
`../evidence/P4-local-execution-2026-12-31.md`؛ بصمات هذا السجل من النسخة
السابقة تاريخية.
