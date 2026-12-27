# 👷 خطة الميزة 02: إدارة المفرشين (Workers Management)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [workers_02_tasks.md](../phases_plans_tasks/workers_02_tasks.md)


## الهدف
بناء ميزة كاملة لإدارة المفرشين (العمال) مع نظام محاسبي لتتبع السلف والاستحقاقات.

## الطبقات المطلوبة

### طبقة Domain
- **Entity**: `WorkerEntity` (id, name, phone, createdAt)
- **Entity**: `WorkerTransactionEntity` (id, workerId, missionId, type, amount, description, createdAt)
- **Enum**: `TransactionType` (advance سلفة, earning استحقاق)
- **Repository Interface**: `WorkerRepository`
  - `getAllWorkers()`, `getWorkerById(int)`, `addWorker()`, `updateWorker()`, `deleteWorker()`
  - `getWorkerTransactions(int workerId, int? missionId)`
  - `addWorkerTransaction(WorkerTransactionEntity)`
  - `getWorkerBalance(int workerId, int missionId)` → (إجمالي المستحق، إجمالي المسحوب، المتبقي)
- **Use Cases**: CRUD + GetBalance + AddTransaction + GetTransactions

### طبقة Data
- **Model**: `WorkerModel`, `WorkerTransactionModel`
- **Data Source**: `WorkerLocalDataSource` + `WorkerLocalDataSourceImpl`
- **Repository**: `WorkerRepositoryImpl`
- **جداول SQLite**: `workers`, `worker_transactions`

### طبقة Presentation
- **Bloc**: `WorkersBloc`, `WorkerAccountBloc`
- **الشاشات**: 
  (المسار: `stitch_masajid_carpet_manager/screens/` - يجب نسخ الكود منه وتعديله) 
  (المنطق البرمجي: `docs/screens_dev/`) قائمة المفرشين، نموذج إضافة/تعديل، كشف حساب

## جداول قاعدة البيانات
```sql
CREATE TABLE workers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE worker_transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  worker_id INTEGER NOT NULL REFERENCES workers(id),
  mission_id INTEGER NOT NULL REFERENCES missions(id),
  type TEXT NOT NULL CHECK(type IN ('advance', 'earning')),
  amount REAL NOT NULL,
  description TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
```
