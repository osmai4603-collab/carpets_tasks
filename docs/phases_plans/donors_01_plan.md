# 🤲 خطة الميزة 01: إدارة فاعلي الخير (Donors Management)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [donors_01_tasks.md](../phases_plans_tasks/donors_01_tasks.md)


## الهدف
بناء ميزة كاملة لإدارة بيانات فاعلي الخير وفق معمارية Clean Architecture.

## الطبقات المطلوبة

### طبقة Domain
- **Entity**: `DonorEntity` (id, name, phone, notes, createdAt)
- **Repository Interface**: `DonorRepository`
  - `getAllDonors()` → `Future<Either<Failure, List<DonorEntity>>>`
  - `getDonorById(int id)` → `Future<Either<Failure, DonorEntity>>`
  - `addDonor(DonorEntity)` → `Future<Either<Failure, int>>`
  - `updateDonor(DonorEntity)` → `Future<Either<Failure, void>>`
  - `deleteDonor(int id)` → `Future<Either<Failure, void>>`
- **Use Cases**: GetAllDonors, GetDonorById, AddDonor, UpdateDonor, DeleteDonor

### طبقة Data
- **Model**: `DonorModel extends DonorEntity` (مع fromMap/toMap)
- **Data Source Interface**: `DonorLocalDataSource`
- **Data Source Implementation**: `DonorLocalDataSourceImpl` (SQLite)
- **Repository Implementation**: `DonorRepositoryImpl`
- **جدول SQLite**: `donors`

### طبقة Presentation
- **BLoC/Bloc**: `DonorsBloc` (لإدارة حالة القائمة والنموذج)
- **الشاشات**: 
  (المسار: `stitch_masajid_carpet_manager/screens/` - يجب نسخ الكود منه وتعديله) 
  (المنطق البرمجي: `docs/screens_dev/`)
  1. `DonorsPage` - قائمة فاعلي الخير مع بحث
  2. `DonorFormPage` - نموذج إضافة/تعديل
  3. `DonorDetailsPage` - تفاصيل فاعل الخير

## جدول قاعدة البيانات
```sql
CREATE TABLE donors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  notes TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
```
