# 🚚 خطة الميزة 03: إدارة الناقلين (Transporters Management)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [transporters_03_tasks.md](../phases_plans_tasks/transporters_03_tasks.md)


## الهدف
بناء ميزة لإدارة ناقلي الشاحنات مع تتبع الدفعات المالية (سلف ديزل ودفعات أجرة).

## الطبقات المطلوبة

### طبقة Domain
- **Entity**: `TransporterEntity` (id, name, phone, address?, createdAt)
- **Entity**: `TransporterTransactionEntity` (id, transporterId, missionId, type, amount, description, createdAt)
- **Repository Interface**: `TransporterRepository`
  - CRUD + getTransporterTransactions + addTransaction + getBalance

### طبقة Data
- **Model**: `TransporterModel`, `TransporterTransactionModel`
- **Data Source**: واجهة + تنفيذ
- **Repository**: `TransporterRepositoryImpl`
- **جداول SQLite**: `transporters`, `transporter_transactions`

### طبقة Presentation
- **Bloc**: `TransportersBloc`, `TransporterAccountBloc`
- **الشاشات**: 
  (المسار: `stitch_masajid_carpet_manager/screens/` - يجب نسخ الكود منه وتعديله) 
  (المنطق البرمجي: `docs/screens_dev/`) قائمة الناقلين، نموذج إضافة/تعديل، كشف حساب

## جداول قاعدة البيانات
```sql
CREATE TABLE transporters (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  address TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE transporter_transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  transporter_id INTEGER NOT NULL REFERENCES transporters(id),
  mission_id INTEGER NOT NULL REFERENCES missions(id),
  type TEXT NOT NULL CHECK(type IN ('advance', 'payment')),
  amount REAL NOT NULL,
  description TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
```

> [!NOTE]
> هذه الميزة مشابهة جداً لميزة المفرشين من حيث البنية، مع اختلاف الحقول والسياق.
