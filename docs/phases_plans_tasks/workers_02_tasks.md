# ✅ مهام الميزة 02: إدارة المفرشين

## المهمة 1: إنشاء هيكل الميزة
- **المهارة**: إنشاء ميزة جديدة (Create Feature)

## المهمة 2: إنشاء جداول قاعدة البيانات
- **الوصف**: إضافة جدولي `workers` و `worker_transactions`
- **المسار**: `/add_database_table`
- **المهارة**: إدارة قاعدة البيانات (SQLite3 Management)

## المهمة 3: إنشاء Enum نوع المعاملة
- **الوصف**: إنشاء `TransactionType` (advance, earning)
- **المسار**: `/add_enum`

## المهمة 4: إنشاء الكيانات
- **الوصف**: `WorkerEntity` + `WorkerTransactionEntity`
- **المسار**: `/add_entity`
- **المهارة**: بناء الكائنات (Entity Development)

## المهمة 5: إنشاء الموديلات
- **الوصف**: `WorkerModel` + `WorkerTransactionModel`
- **المسار**: `/add_model`
- **المهارة**: تطوير الموديلات (Model Development)

## المهمة 6: إنشاء واجهة مصدر البيانات
- **المسار**: `/add_data_source_interface`
- **المهارة**: إضافة واجهة مصدر بيانات

## المهمة 7: إنشاء تنفيذ مصدر البيانات
- **المسار**: `/add_data_source_implementation`
- **المهارة**: إضافة تنفيذ مصدر بيانات

## المهمة 8: إنشاء واجهة المستودع
- **المسار**: `/add_repository_interface`
- **المهارة**: إضافة واجهة مستودع

## المهمة 9: إنشاء تنفيذ المستودع
- **المسار**: `/add_repository_implementation`
- **المهارة**: إضافة تنفيذ مستودع

## المهمة 10: إنشاء حالات الاستخدام
- **الوصف**: CRUD + GetBalance + AddTransaction + GetTransactions
- **المسار**: `/add_use_case`
- **المهارة**: إضافة حالة استخدام

## المهمة 11: إنشاء Blocs
- **الوصف**: `WorkersBloc` + `WorkerAccountBloc`
- **القاعدة**: `state_management.md`

## المهمة 12: بناء شاشة قائمة المفرشين
- **المهارة**: بناء صفحة واجهة مستخدم (UI Page) 
- **المسار المرجعي**: `stitch_masajid_carpet_manager/screens/` (يجب نسخ الكود منه) 
- **منطق البرمجة**: `docs/screens_dev/`
- **القواعد**: `ui_standards.md`, `localization_rules.md`

## المهمة 13: بناء شاشة النموذج
- **المهارة**: بناء صفحة واجهة مستخدم (UI Page) 
- **المسار المرجعي**: `stitch_masajid_carpet_manager/screens/` (يجب نسخ الكود منه) 
- **منطق البرمجة**: `docs/screens_dev/`

## المهمة 14: بناء شاشة كشف الحساب
- **الوصف**: عرض المساجد المفروشة + المستحق + المسحوب + المتبقي
- **المهارة**: بناء صفحة واجهة مستخدم (UI Page) 
- **المسار المرجعي**: `stitch_masajid_carpet_manager/screens/` (يجب نسخ الكود منه) 
- **منطق البرمجة**: `docs/screens_dev/`

## المهمة 15: إضافة مفاتيح الترجمة
- **القاعدة**: `localization_rules.md`

## المهمة 16: الفحص
- **المهارة**: فحص الوحدات (Unit Test)
