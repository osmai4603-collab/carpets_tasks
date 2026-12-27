# ✅ مهام الميزة 05: إدارة المساجد

## المهمة 1: إنشاء هيكل الميزة
- **المهارة**: إنشاء ميزة جديدة (Create Feature)

## المهمة 2: إنشاء جداول قاعدة البيانات
- **الوصف**: جدولي `mosques` و `mosque_workers`
- **المسار**: `/add_database_table`
- **المهارة**: إدارة قاعدة البيانات (SQLite3 Management)

## المهمة 3: إنشاء Enums
- **الوصف**: `MosquePriority` (important, notImportant) + `TaskStatus` (pending, inProgress, completed)
- **المسار**: `/add_enum`

## المهمة 4: إنشاء الكيانات
- **الوصف**: `MosqueEntity` + `MosqueWorkerEntity`
- **المسار**: `/add_entity`
- **المهارة**: بناء الكائنات (Entity Development)

## المهمة 5: إنشاء الموديلات
- **المسار**: `/add_model`
- **المهارة**: تطوير الموديلات (Model Development)

## المهمة 6: إنشاء واجهة + تنفيذ مصدر البيانات
- **المسارات**: `/add_data_source_interface`, `/add_data_source_implementation`

## المهمة 7: إنشاء واجهة + تنفيذ المستودع
- **المسارات**: `/add_repository_interface`, `/add_repository_implementation`

## المهمة 8: إنشاء حالات الاستخدام
- **الوصف**: CRUD + GetByMission + UpdateTaskStatus + UpdateDelivery + AssignWorker + UpdateTaskNumbers
- **المسار**: `/add_use_case`

## المهمة 9: إنشاء Blocs
- **القاعدة**: `state_management.md`

## المهمة 10: بناء شاشة قائمة المساجد
- **الوصف**: مع فلترة بالأولوية والحالة
- **المهارة**: بناء صفحة واجهة مستخدم (UI Page) 
- **المسار المرجعي**: `stitch_masajid_carpet_manager/screens/` (يجب نسخ الكود منه) 
- **منطق البرمجة**: `docs/screens_dev/`
- **القواعد**: `ui_standards.md`, `localization_rules.md`

## المهمة 11: بناء شاشة نموذج المسجد
- **الوصف**: بيانات المسجد + الإمام + الاحتياجات + الأولوية + الإحداثيات
- **المهارة**: بناء صفحة واجهة مستخدم (UI Page) 
- **المسار المرجعي**: `stitch_masajid_carpet_manager/screens/` (يجب نسخ الكود منه) 
- **منطق البرمجة**: `docs/screens_dev/`

## المهمة 12: بناء شاشة تفاصيل مهمة المسجد
- **الوصف**: المواد المسلمة + المفرشين المعينين + الحالة + الوسائط
- **المهارة**: بناء صفحة واجهة مستخدم (UI Page) 
- **المسار المرجعي**: `stitch_masajid_carpet_manager/screens/` (يجب نسخ الكود منه) 
- **منطق البرمجة**: `docs/screens_dev/`

## المهمة 13: إضافة مفاتيح الترجمة
- **القاعدة**: `localization_rules.md`

## المهمة 14: الفحص
- **المهارة**: فحص الوحدات (Unit Test)
