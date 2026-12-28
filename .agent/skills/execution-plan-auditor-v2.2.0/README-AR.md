# مهارة مدقق الخطة التنفيذية — v2.2.0

**المهارة المستهدفة الأساسية:** `execution-plan-engineering@4.1.0`  
**التوافق القديم:** `execution-plan-engineering@3.2.0`  
**المواصفة الحاكمة للعقود:** `TCA-SPEC-001@1.0.0`  
**Plan Manifest:** `2.1.0`  
**WorkPackage:** `1.1.0`  
**Risk Assessment Matrix:** `1.0.0`  
**Risk Register Assessment:** داخل Manifest `2.1.0`  
**Execution / Verification / Operational Records:** `1.0.0`  
**عقد تقرير التدقيق:** `2.1.0`

**حالة الإصدار:** `DRAFT — IMPLEMENTED — TOOL TESTED — NOT BEHAVIORALLY QUALIFIED`

## ما الذي تغير؟

1. إضافة ملف توافق مستقل مع Planner v4.1.0 والتحقق من بصمة الحزمة ومحتويات `MANIFEST.sha256` وهويات المخططات.
2. توسيع كتالوج التدقيق من 75 إلى 86 معيارًا بإضافة EPA-076 إلى EPA-086.
3. تدقيق فصل WorkPackage وExecution وVerification وفق TCA-SPEC-001.
4. تدقيق DELIVERY/ENABLER والتتبع ثنائي الاتجاه للمتطلبات ومعايير القبول.
5. تدقيق نموذج المخاطر المهيكل وإعادة حساب الدرجات وقواعد التصعيد والضوابط.
6. تدقيق أدلة PG0–PG8 وربطها العكسي، وترتيب موجات الجدولة مقابل DAG.
7. تدقيق تثبيت مراجع العقود والسجلات، وتعدد EC/VC، وتجميع تغطية التحقق.
8. تدقيق استقلال المراجع ودورة التنفيذ والتحقق وقرار الإكمال وسجل المحاولات.
9. الفصل الصريح بين توافق الحزمة وتأهيل Planner السلوكي، مع عدم اعتبار Execution Safety Adapter مؤهلًا قبل ظهور دليل مستقل.

## مرجع المخاطر

يتضمن `references/risk-assessment-matrix-v1.0.0.md` مرجعًا لمعايرة المخاطر. عند تدقيق v4.1.0، يجب مطابقة العوامل والأوزان والحدود وقواعد التصعيد مع كود المدقق الرسمي الموجود في حزمة Planner المثبتة؛ ولا يكفي وجود المصفوفة وحدها لإثبات سلامة التنفيذ.

## ملف التوافق

الملف المرجعي هو `references/plan-v4.1.0-compatibility.md`. بصمة أرشيف Planner v4.1.0 المعتمد في هذا البناء:

`c739b879cdf3d542767fa0a051b4fb689bb85934f0339d8581a070cab6bc9019`

ويجب التحقق من الأرشيف و`MANIFEST.sha256` وسبعة مخططات قبل منح `COMPATIBLE`. اسم مجلد الاستخراج الذي يحمل v4.0.0 ليس مرجعًا موثوقًا للإصدار؛ المرجع هو Skill front matter وبصمة الأرشيف.

## الفرق بين التوافق والتأهيل

شغّلت اختبارات تحقق Planner v4.1.0 في هذه المراجعة ونجحت 40/40، لكنه يترك تأهيل الوكيل والمحررات وتكامل Execution Safety وبعض اختبارات المطابقة التشغيلية والاعتماد النهائي معلّقة. لذلك يجب أن يسجل المدقق `planner_qualification_status=NOT_QUALIFIED`. لا يعني توافق المخططات أن الوكيل مؤهل، ولا يعني جاهزية الخطة الإذن بالتنفيذ.

## سيناريوهات التأهيل الإضافية

أضيفت 15 حالة خاصة بـ v4.1.0 في `evaluation/v4.1-compatibility-scenarios.json`. لكنها مواصفات سيناريوهات فقط؛ لم تُنشأ بعد Fixtures كاملة ولم تُعتمد أحكام Gold مزدوجة ولم تُنفذ Agent Runs. كما أن Gold Standard التاريخي مربوط بـ v2.1.0 ولا يصلح وحده لتأهيل v2.2.0؛ يلزم إعداد حملة جديدة مرتبطة ببصمة v2.2.0. لا يجوز احتسابها كاختبارات ناجحة. راجع `evaluation/v2.2-qualification-roadmap.md` لمعرفة متطلبات حملة التأهيل الجديدة.

## التشغيل والتحقق

```bash
python validation/validate_audit_report.py examples/sample-audit-report.json
python -m unittest discover -s tests -v
python tools/verify_manifest.py
python tools/verify_planner_package.py --archive [PLANNER_ZIP] --package-root [PLANNER_EXTRACTED_ROOT]
```

يبقى `execution_authorization=false` دائمًا. المهارة تدقق ولا تصلح الخطة ولا تنفذها ولا تمنح إذن تنفيذ.
