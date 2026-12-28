# Execution Plan Engineering v4.1.0

**الحالة:** `DRAFT — HARDENED VALIDATOR; BEHAVIORAL / HOST QUALIFICATION PENDING`  
**المواصفة الحاكمة:** `TCA-SPEC-001 v1.0.0 — APPROVED`  
**المهارة الأساسية:** `execution-plan-engineering@4.1.0`  
**المهارة المساندة:** `execution-safety@3.2.0` (ترابط انتقالي غير مؤهل)  
**Plan Manifest:** `2.1.0`  
**WorkPackage Contract:** `1.1.0`  
**Execution / Verification Contracts:** `1.0.0`

## 1. نطاق هذا الإصدار

هذا إصدار تحصين قبل التأهيل، وليس توسعاً في وظائف التخطيط. يعالج ثغرات إثبات خط الأساس في v4.0.0: الأدلة، المخاطر، تغطية المتطلبات، ترتيب الاعتماديات، تثبيت المراجع، تعدد العقود، واستقلال المراجع.

## 2. نموذج العقود

- `WorkPackage Contract`: يحدد العمل والنتائج ومعايير القبول، ويصرح بغرض `DELIVERY` أو `ENABLER`.
- `Execution Contract`: يحدد كيفية التنفيذ وحدوده وصلاحياته وسياسات الفشل والتراجع.
- `Verification Contract`: يحدد طرق التحقق والأدلة والاستقلالية. ويمكن تجزئة التحقق على أكثر من عقد؛ يجب أن تغطي المجموعة كل معايير القبول.
- `Execution Record`, `Verification Record`, `Completion Decision`: توثق ما حدث ونتائج التحقق وقرار القبول، مع تثبيت كامل للمراجع.

## 3. إصلاحات المدقق

- لا يمر `PGx=PASS` دون مراجع وتوقيت ومراجع evidence بحالة `CURRENT/PASS` وربط عكسي بالبوابة.
- يعاد حساب درجة كل خطر؛ ويطبق المدقق أدنى مستوى تصعيد وقواعد HIGH/CRITICAL.
- كل متطلب `IN_SCOPE` يرتبط بحزمة عمل ومعيار قبول؛ والعمل التمكيني غير المرتبط يحتاج مبرراً صريحاً.
- يجب أن تسبق الموجة التابعة موجة المتطلب السابق، ولا تشترك الحزم المعتمدة في موجة واحدة.
- كل سجل يثبت كامل هوية العقد: النوع والمعرف والمراجعة وإصدار المخطط.
- خط الأساس يتطلب عقوداً بحالة `APPROVED`، ويقبل تعدد عقود التنفيذ والتحقق.

## 4. التثبيت والتحقق

```bash
python -m pip install -r execution-plan-engineering/requirements.txt
python execution-plan-engineering/validation/validate_schema_catalog.py
python execution-plan-engineering/validation/validate_contract_bundle.py execution-plan-engineering/validation/fixtures/valid-bundle/execution-plan.json
python -m unittest discover -s execution-plan-engineering/validation -p 'test_*.py' -v
```

للتحقق من جاهزية خط الأساس: `--require-baseline`. النجاح البنيوي لا يعني اعتماد الخطة تلقائياً، ولا يثبت صدق الأدلة أو كفاءة الوكيل.

## 5. وثائق الإصدار

- `REPAIR-MATRIX-IMPLEMENTATION-v4.1.0.md`: حالة تنفيذ مصفوفة الإصلاح بنداً بنداً.
- `MIGRATION-v4.0-to-v4.1.md`: ترحيل الحزم والعقود ومراجع الإصدارات.
- `TCA-CONFORMANCE-TESTS.md`: سيناريوهات المطابقة وسيناريوهات التحصين H-001 إلى H-020.
- `RELEASE-QUALIFICATION-REPORT.md`: النتائج الفعلية وحدود التأهيل.

## 6. حدود التأهيل

- نتائج v3.2.0 التاريخية ليست تأهيلاً لـ v4.1.0.
- اجتياز اختبارات المدقق لا يثبت السلوك الفعلي لمهندس الخطة.
- تأهيل VS Code وAntigravity لم ينفذ ضمن هذا الإصدار.
- Adapter الخاص بـ execution-safety ما زال انتقالياً وغير مؤهل؛ اختبارات ADP-001 إلى ADP-010 مطلوبة.
- لا تستخدم الحزمة كإثبات Production Ready قبل إكمال تقرير التأهيل واعتماد الجهة المخولة.
