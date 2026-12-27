# ✅ مهام الميزة 01: إدارة فاعلي الخير

## المهمة 1: إنشاء هيكل الميزة
- **الوصف**: إنشاء مجلدات Clean Architecture لميزة donors
- **المهارة**: إنشاء ميزة جديدة (Create Feature)

## المهمة 2: إنشاء جدول قاعدة البيانات
- **الوصف**: إضافة جدول `donors` في SQLite
- **المسار**: `/add_database_table`
- **المهارة**: إدارة قاعدة البيانات (SQLite3 Management)

## المهمة 3: إنشاء الكيان (Entity)
- **الوصف**: إنشاء `DonorEntity` مع الحقول المطلوبة
- **المسار**: `/add_entity`
- **المهارة**: بناء الكائنات (Entity Development)

## المهمة 4: إنشاء الموديل (Model)
- **الوصف**: إنشاء `DonorModel extends DonorEntity` مع fromMap/toMap
- **المسار**: `/add_model`
- **المهارة**: تطوير الموديلات (Model Development)

## المهمة 5: إنشاء واجهة مصدر البيانات
- **الوصف**: إنشاء `DonorLocalDataSource` abstract class
- **المسار**: `/add_data_source_interface`
- **المهارة**: إضافة واجهة مصدر بيانات

## المهمة 6: إنشاء تنفيذ مصدر البيانات
- **الوصف**: إنشاء `DonorLocalDataSourceImpl` مع عمليات SQLite
- **المسار**: `/add_data_source_implementation`
- **المهارة**: إضافة تنفيذ مصدر بيانات

## المهمة 7: إنشاء واجهة المستودع
- **الوصف**: إنشاء `DonorRepository` abstract class
- **المسار**: `/add_repository_interface`
- **المهارة**: إضافة واجهة مستودع

## المهمة 8: إنشاء تنفيذ المستودع
- **الوصف**: إنشاء `DonorRepositoryImpl`
- **المسار**: `/add_repository_implementation`
- **المهارة**: إضافة تنفيذ مستودع

## المهمة 9: إنشاء حالات الاستخدام
- **الوصف**: إنشاء 5 حالات استخدام (CRUD + GetAll)
- **المسار**: `/add_use_case`
- **المهارة**: إضافة حالة استخدام (Use Case Development)

## المهمة 10: إنشاء Bloc
- **الوصف**: إنشاء `DonorsBloc` مع States
- **القاعدة**: `state_management.md`

## المهمة 11: بناء شاشة القائمة
- **الوصف**: بناء `DonorsPage` مع بحث وعرض القائمة
- **المهارة**: بناء صفحة واجهة مستخدم (UI Page) 
- **المسار المرجعي**: `stitch_masajid_carpet_manager/screens/` (يجب نسخ الكود منه) 
- **منطق البرمجة**: `docs/screens_dev/`
- **القواعد**: `ui_standards.md`, `localization_rules.md`

## المهمة 12: بناء شاشة النموذج
- **الوصف**: بناء `DonorFormPage` لإضافة/تعديل
- **المهارة**: بناء صفحة واجهة مستخدم (UI Page) 
- **المسار المرجعي**: `stitch_masajid_carpet_manager/screens/` (يجب نسخ الكود منه) 
- **منطق البرمجة**: `docs/screens_dev/`
- **القواعد**: `ui_standards.md`, `localization_rules.md`

## المهمة 13: بناء شاشة التفاصيل
- **الوصف**: بناء `DonorDetailsPage` مع سجل المهام
- **المهارة**: بناء صفحة واجهة مستخدم (UI Page) 
- **المسار المرجعي**: `stitch_masajid_carpet_manager/screens/` (يجب نسخ الكود منه) 
- **منطق البرمجة**: `docs/screens_dev/`

## المهمة 14: إضافة مفاتيح الترجمة
- **الوصف**: إضافة جميع النصوص في ملف الترجمة العربي
- **القاعدة**: `localization_rules.md`

## المهمة 15: الفحص
- **الوصف**: كتابة اختبارات الوحدات
- **المهارة**: فحص الوحدات (Unit Test)
