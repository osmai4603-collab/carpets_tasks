# 🛒 خطة الميزة 07: إدارة المشتريات (Procurement)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [procurement_07_tasks.md](../phases_plans_tasks/procurement_07_tasks.md)


## الهدف
تسجيل وتتبع عمليات شراء المواد (سجاد، عازل، شلك) ومقارنتها بالاحتياجات.

## الطبقات المطلوبة

### طبقة Domain
- **Entity**: `PurchaseEntity` (id, missionId, materialType, quantity, unitPrice, totalPrice, supplierName?, notes?, purchaseDate)
- **Enum**: `MaterialType` (carpet سجاد, insulation عازل, glue شلك)
- **Repository**: `PurchaseRepository` (CRUD + getByMission + getTotalsByType)
- **Use Cases**: CRUD + GetByMission + GetPurchaseSummary

### طبقة Presentation
- **Bloc**: `PurchasesBloc`
- **الشاشات**: 
  (المسار: `stitch_masajid_carpet_manager/screens/` - يجب نسخ الكود منه وتعديله) 
  (المنطق البرمجي: `docs/screens_dev/`)
  1. `PurchasesPage` - قائمة المشتريات مع مقارنة (مشترى vs مطلوب)
  2. `PurchaseFormPage` - نموذج تسجيل عملية شراء

## جدول قاعدة البيانات
```sql
CREATE TABLE purchases (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mission_id INTEGER NOT NULL REFERENCES missions(id),
  material_type TEXT NOT NULL CHECK(material_type IN ('carpet', 'insulation', 'glue')),
  quantity REAL NOT NULL,
  unit_price REAL NOT NULL,
  total_price REAL NOT NULL,
  supplier_name TEXT,
  notes TEXT,
  purchase_date TEXT NOT NULL DEFAULT (datetime('now'))
);
```
