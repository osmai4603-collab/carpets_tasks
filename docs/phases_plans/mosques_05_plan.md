# 🕌 خطة الميزة 05: إدارة المساجد (Mosques Management)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [mosques_05_tasks.md](../phases_plans_tasks/mosques_05_tasks.md)


## الهدف
تسجيل وإدارة بيانات المساجد ضمن مهمة محددة مع بيانات الإمام والاحتياجات.

## الطبقات المطلوبة

### طبقة Domain
- **Entity**: `MosqueEntity`
  - id, missionId, name, city, district, village?
  - latitude?, longitude? (للربط المستقبلي بالخرائط)
  - priority (enum: important/notImportant)
  - imamName, imamPhone
  - carpetArea, insulationArea, glueCount (الاحتياج)
  - deliveredCarpetArea?, deliveredInsulationArea?, deliveredGlueCount? (المسلّم)
  - taskNumber?, taskStatus (enum)
  - createdAt
- **Enum**: `MosquePriority` (important, notImportant)
- **Enum**: `TaskStatus` (pending, inProgress, completed)
- **Entity**: `MosqueWorkerEntity` (id, mosqueId, workerId, assignedArea?, earnedAmount?)
- **Repository**: `MosqueRepository`
  - CRUD + getByMission + updateTaskStatus + updateDelivery
  - assignWorker + removeWorker + getAssignedWorkers
  - updateTaskNumbers (ترتيب المساجد)

### طبقة Data
- **Models**: `MosqueModel`, `MosqueWorkerModel`
- **Data Source**: واجهة + تنفيذ
- **Repository**: `MosqueRepositoryImpl`

### طبقة Presentation
- **Bloc**: `MosquesBloc`, `MosqueDetailBloc`
- **الشاشات**: 
  (المسار: `stitch_masajid_carpet_manager/screens/` - يجب نسخ الكود منه وتعديله) 
  (المنطق البرمجي: `docs/screens_dev/`)
  1. `MosquesPage` - قائمة مساجد المهمة
  2. `MosqueFormPage` - نموذج تسجيل/تعديل
  3. `MosqueDetailPage` - تفاصيل مهمة المسجد

## جداول قاعدة البيانات
```sql
CREATE TABLE mosques (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mission_id INTEGER NOT NULL REFERENCES missions(id),
  name TEXT NOT NULL,
  city TEXT NOT NULL,
  district TEXT NOT NULL,
  village TEXT,
  latitude REAL,
  longitude REAL,
  priority TEXT NOT NULL DEFAULT 'important',
  imam_name TEXT NOT NULL,
  imam_phone TEXT NOT NULL,
  carpet_area REAL NOT NULL DEFAULT 0,
  insulation_area REAL NOT NULL DEFAULT 0,
  glue_count INTEGER NOT NULL DEFAULT 0,
  delivered_carpet_area REAL,
  delivered_insulation_area REAL,
  delivered_glue_count INTEGER,
  task_number INTEGER,
  task_status TEXT NOT NULL DEFAULT 'pending',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE mosque_workers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mosque_id INTEGER NOT NULL REFERENCES mosques(id),
  worker_id INTEGER NOT NULL REFERENCES workers(id),
  assigned_area REAL,
  earned_amount REAL,
  UNIQUE(mosque_id, worker_id)
);
```
