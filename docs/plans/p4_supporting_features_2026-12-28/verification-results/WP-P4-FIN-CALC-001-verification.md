# سجل تحقق واعتماد WP-P4-FIN-CALC-001

## القرار

**الحالة: ACCEPTED — اجتازت الحزمة معايير التحقق AC-P4-CALC-01 إلى AC-P4-CALC-03.**

يشمل هذا القرار مخرج الحزمة `P4-COST-ESTIMATE` فقط، وفق عقد التحقق
`VC-P4-FIN-CALC-001` revision 2 وعقد الحزمة revision 2. لا يعتمد baseline
العام لخطة P4، ولا يغير DEC-005، ولا يشهد على بيانات إنتاج أو معاملات حقيقية.

## هوية الدليل وسلامته

| الحقل | القيمة |
| --- | --- |
| الحزمة | `WP-P4-FIN-CALC-001`, contract revision 2 |
| عقد التنفيذ | `EC-P4-FIN-CALC-001`, contract revision 2 |
| عقد التحقق | `VC-P4-FIN-CALC-001`, contract revision 2 |
| المخرج | `P4-COST-ESTIMATE` |
| وقت تسجيل الأدلة | `2026-12-31T03:10:24+03:00` |
| المصدر | اختبارات Flutter محلية، SQLite مؤقتة، بيانات اصطناعية، وفحص مستقل للشفرة |
| قاعدة Git | `5e13b8f3335b1f6fb5ba51fc3704a8d321ceaf9f` |
| إصدار مساحة العمل | تغييرات غير ملتزمة؛ بصمات ملفات التنفيذ والاختبار ذات الصلة موثقة أدناه |
| المراجعة المستقلة | Code Review agent منفصل، المهمة `calc-verification-review` (`300b227b-f93c-43dc-9206-bab4bf917e34`)؛ انتهى إلى عدم وجود عيوب جوهرية، مع عدم ادعاء اعتماد مؤسسي أو اعتماد baseline |

البصمات هي SHA-256 للملفات كما كانت عند تسجيل الدليل؛ وهي تحدد نسخة الأدلة
حتى لو تغيرت مساحة العمل لاحقًا.

| الملف | SHA-256 |
| --- | --- |
| `lib/features/campaigns/campaigns_injection.dart` | `342e6b9bfa4583d5a1604f0ebf1c3a5f2c2c923a221473fe2bad46f135f76917` |
| `lib/features/campaigns/data/datasources/campaigns_local_datasource.dart` | `e6bf0b6f91e9eb34a2b076e7737b26d6afb53ea56462814ab24b7cec61efdd2c` |
| `lib/features/campaigns/data/datasources/campaigns_local_datasource_impl.dart` | `772cf10f37f6c87a0f323916c2ad31ac48affd9101d34cc9391f41e34b8cc759` |
| `lib/features/campaigns/data/repositories/campaigns_repository_impl.dart` | `03b9d17ae68c03ea055d1936768ac56573f38fefdb27920678043c3745d73207` |
| `lib/features/campaigns/domain/entities/cost_estimate_breakdown.dart` | `ce6210b0518693ba6b44c5eb73bf8acfb9f4e68bd26eed10f21bc4504869cbca` |
| `lib/features/campaigns/domain/entities/cost_estimate_entity.dart` | `bf52d03f6a75006caf08e45da7b83ed79eab601d88db4337c1a1891bd6ac2d1e` |
| `lib/features/campaigns/domain/entities/cost_estimate_quantities.dart` | `3d63c271cfcb32885b8c883221656a435b337f9b1c34860b6440b8673a733fde` |
| `lib/features/campaigns/domain/repositories/campaigns_repository.dart` | `ac9d2378e8fb6c65aee5392529decbe3c959acacdf93307248371dc7d6f7aef3` |
| `lib/features/campaigns/domain/usecases/cost_estimate_usecases.dart` | `1a518e42af16a4fb24250b70eca2e4c3582b7dec1ffd078d4a25e2ca2853d6e5` |
| `lib/features/campaigns/presentation/cubit/cost_estimate_cubit.dart` | `a64e5d245dfcf3863a762c22ea870296ae7796873933055bfe464e9dc809fd63` |
| `lib/features/campaigns/presentation/cubit/cost_estimate_state.dart` | `e71965770e6fe46f07042c1eaadb7ad689d52f841b352da288783760880b7bec` |
| `lib/features/campaigns/presentation/pages/cost_estimate_page.dart` | `e637178031fcd00d74712f770965082469eb74e2d9741537504a65cacccc7d26` |
| `lib/features/campaigns/presentation/pages/missions_page.dart` | `f325db8cf818942ccd893048d7fff750cca9e2c1dd622008153143ed178ee9ea` |
| `lib/l10n/app_ar.arb` | `bd9b1112f6460b7a8e4f809a232aff448deeaf3a86f497113390fc5c67782288` |
| `lib/l10n/app_en.arb` | `184c76ef9d7d09b5677e257bd0d7f3650848ffd1cdd9cd0c78a898ea84ce4836` |
| `test/features/campaigns/data/cost_estimate_workflow_integration_test.dart` | `608a5c0359ffd1c8f3a4e6e610d2b28ca7c863c056555267a9ee4683c147d799` |
| `test/features/campaigns/domain/entities/cost_estimate_breakdown_test.dart` | `9e92a51bd39c572c0b5b0b3011cc2bcc97fe5451d2760ac32d55457bc0ee1b87` |
| `test/features/campaigns/presentation/pages/cost_estimate_page_test.dart` | `4a76b3df24020e7060546852730da97a8515d57c03972c5c8aafe414c5af989d` |

## النتائج حسب معايير القبول

| المعيار | النتيجة | الأدلة |
| --- | --- | --- |
| `AC-P4-CALC-01` | **PASS** — طابقت إعادة الحساب المستقلة البنود الستة: مساحة السجاد × سعر المتر، مساحة العازل × سعر المتر، عدد الغراء × سعر العلبة، مساحة السجاد × سعر التركيب للمتر، النقل الثابت، ونقل العمال الثابت. العينة تعطي إجمالي `110.50 YER`. | `EV-CALC-BOUNDARY-TESTS` |
| `AC-P4-CALC-02` | **PASS** — تعرض الشاشة كمية كل بند ووحدة الكمية وسعر الوحدة ووحدة سعرها والمبلغ قبل الإجمالي بعملة YER. تحقق اختبار الواجهة من تغيّر الإجمالي من `110.50` إلى `121.00 YER` بعد تحديث سعر السجاد. اختبار SQLite يثبت بقاء `totalBudget = 98765` كما هو بعد إنشاء التقدير وتعديله. | `EV-CALC-RECONCILIATION` |
| `AC-P4-CALC-03` | **PASS** — اجتازت الحالات الاصطناعية الصفرية، والكميات والأسعار السالبة، والقيمة غير المنتهية، وتغير الكميات، مع إعادة المطابقة. لا يتطلب المخرج تغييرًا للمخطط؛ لذلك لا ينطبق ترحيل خاص بالتقدير. | `EV-CALC-BOUNDARY-TESTS`, `EV-CALC-MIGRATION-RESULT` |

### EV-CALC-BOUNDARY-TESTS

- المصدر: `cost_estimate_breakdown_test.dart` واختبار شاشة التقدير.
- الحالات: جميع البنود الستة والإجمالي، صفر للكميات والأسعار، تغير الكميات،
  ثبات مكوني النقل، رفض القيم السالبة وغير المنتهية، وإعادة الحساب عند تغيير
  سعر الوحدة في الواجهة.
- المطابقة المرجعية: `21 + 12 + 12 + 52.50 + 6 + 7 = 110.50 YER`.
- نتيجة إعادة الحساب بعد رفع سعر السجاد من `2` إلى `3 YER/m²`:
  `31.50 + 12 + 12 + 52.50 + 6 + 7 = 121.00 YER`.

### EV-CALC-RECONCILIATION

- مصدر الكميات هو مجموع `carpet_area` و`insulation_area` و`glue_count` من
  مهام الحملة غير المحذوفة؛ لا تستخدم كميات التسليم أو الشراء.
- وحدة سعر السجاد والعازل والتركيب: YER لكل متر مربع؛ الغراء: YER لكل علبة؛
  النقل ونقل العمال: مبالغ ثابتة بوحدة YER.
- اختبار التكامل يتحقق من تجاهل مهمة محذوفة منطقيًا، ومن استرجاع التقدير
  المحفوظ بعد إعادة قراءته وتعديله.
- الميزانية لا تُكتب من مسار التقدير؛ ويثبت اختبار SQLite بقاء `totalBudget`
  دون تغيير.

### EV-CALC-MIGRATION-RESULT

- لا أضيفت أعمدة أو جداول ولا تغير مخطط SQLite أو إصدار قاعدة البيانات لهذه
  الحزمة؛ مخزن التقديرات الحالي يحوي حقول الأسعار المطلوبة. لذلك لا يوجد
  ترحيل/استعادة خاصان بالتقدير لتشغيلهما.
- اختبار التكامل على قاعدة SQLite مؤقتة يثبت حفظ الأسعار والكميات المرجعية
  وثبات ميزانية الحملة. شغلت أيضًا اختبارات المستودع كاملة، بما فيها اختبارات
  قاعدة البيانات والترحيل القائمة.

## أوامر التحقق ونتائجها

| الأمر | النتيجة |
| --- | --- |
| `flutter test` | PASS — جميع اختبارات المستودع: `99` اختبارًا |
| `flutter test test/features/campaigns/domain/entities/cost_estimate_breakdown_test.dart test/features/campaigns/data/cost_estimate_workflow_integration_test.dart test/features/campaigns/presentation/pages/cost_estimate_page_test.dart` | PASS — `6` اختبارات حزمة |
| `flutter analyze` | PASS — لا توجد ملاحظات |
| `git diff --check` | PASS |

## المراجعة المستقلة والاعتماد

راجع Code Review agent مستقل عن التنفيذ معادلات الحساب ومصادر الكميات ووحدات
الأسعار وعزل الميزانية واختبارات الحزمة، وأفاد بعدم وجود عيوب جوهرية وبأن
تغيير المخطط غير مطلوب. أضيفت بعد المراجعة حالات اختبار صريحة للقيم السالبة؛
لم تتغير شيفرة الإنتاج بعدها، وأعيد تشغيل اختبارات الحزمة بنجاح.

يُسجل اعتماد هذه الحزمة استجابةً لطلب المستخدم بإتمام التحقق واعتماد
`WP-P4-FIN-CALC-001`. يظل الاعتماد محصورًا بهذه الحزمة ومخرجها. لا يمثل
اعتمادًا عامًا لخطة P4 أو baseline جديدًا، ولا يثبت اختبارات أجهزة/Android
أو سلامة بيانات إنتاج.

## الانحرافات والإغلاق

1. لم يتغير مخطط قاعدة البيانات؛ لذا لم يُنشأ ترحيل أو اختبار ترحيل خاص بهذه
   الحزمة.
2. أضيف هذا السجل في `verification-results` لتلبية تتبع الأدلة، دون تعديل
   عقد الحزمة أو عقد التحقق أو الخطة المعيارية.
3. لا توجد حركة مالية حقيقية أو بيانات مستخدم ضمن هذا التحقق.
