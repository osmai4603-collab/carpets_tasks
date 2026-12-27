# 📋 خطة الميزة 04: إدارة المهام الرئيسية (Missions Management)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [missions_04_tasks.md](../phases_plans_tasks/missions_04_tasks.md)


## الهدف
الكيان المركزي الذي يجمع حملة تفريش كاملة مرتبطة بفاعل خير.

## الطبقات المطلوبة

### طبقة Domain
- **Entity**: `MissionEntity`
  - id, title, description?, donorId, status, installationPricePerMeter
  - totalBudget?, receivedAmount?, startDate?, endDate?, createdAt
- **Enum**: `MissionStatus` (surveying, estimating, pendingApproval, approved, purchasing, executing, settling, completed); legacy `canceled` records remain supported.
- **Repository**: `MissionRepository` (CRUD + getByDonor + updateStatus)
- **Use Cases**: CRUD + GetByDonor + UpdateStatus + GetMissionSummary

### طبقة Data
- **Model**: `MissionModel extends MissionEntity`
- **Data Source**: واجهة + تنفيذ SQLite
- **Repository**: `MissionRepositoryImpl`

### طبقة Presentation
- **Bloc**: `MissionsBloc`, `MissionDetailBloc`
- **الشاشات**: 
  (المسار: `stitch_masajid_carpet_manager/screens/` - يجب نسخ الكود منه وتعديله) 
  (المنطق البرمجي: `docs/screens_dev/`)
  1. `MissionsPage` - قائمة المهام مع فلترة بالحالة
  2. `MissionFormPage` - نموذج إنشاء/تعديل (مع اختيار فاعل الخير)
  3. `MissionDashboardPage` - لوحة تفاصيل المهمة (ملخص شامل)

## جدول قاعدة البيانات
```sql
CREATE TABLE missions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  donor_id INTEGER NOT NULL REFERENCES donors(id),
  status TEXT NOT NULL DEFAULT 'surveying',
  installation_price_per_meter REAL NOT NULL DEFAULT 0,
  total_budget REAL,
  received_amount REAL,
  start_date TEXT,
  end_date TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
```

## الملخص التلقائي (Dashboard)
- عدد المساجد (حسب الحالة والأولوية)
- إجمالي أمتار السجاد والعازل وجوالين الشلك
- نسبة الإنجاز
- إجمالي التكاليف المقدرة vs المصروفة
