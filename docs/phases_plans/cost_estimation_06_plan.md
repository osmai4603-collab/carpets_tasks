# 💰 خطة الميزة 06: تقدير التكاليف (Cost Estimation)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [cost_estimation_06_tasks.md](../phases_plans_tasks/cost_estimation_06_tasks.md)


## الهدف
حساب التكاليف الإجمالية لمهمة تفريش وإعداد تقرير مالي لفاعل الخير.

## الطبقات المطلوبة

### طبقة Domain
- **Entity**: `CostEstimateEntity`
  - id, missionId, carpetPricePerMeter, insulationPricePerMeter, gluePricePerUnit
  - transportCost, workerTransportCost, notes?
- **Repository**: `CostEstimateRepository` (get, save, update)
- **Use Cases**: GetCostEstimate, SaveCostEstimate, CalculateTotalCost

### طبقة Data
- **Model**: `CostEstimateModel`
- **Data Source + Repository**: واجهة + تنفيذ

### طبقة Presentation
- **Bloc**: `CostEstimateBloc`
- **الشاشات**: 
  (المسار: `stitch_masajid_carpet_manager/screens/` - يجب نسخ الكود منه وتعديله) 
  (المنطق البرمجي: `docs/screens_dev/`)
  1. `CostEstimateFormPage` - نموذج إدخال الأسعار
  2. `CostSummaryPage` - ملخص التكاليف التلقائي (قابل للتصدير PDF ومشاركة واتساب)

## جدول قاعدة البيانات
```sql
CREATE TABLE cost_estimates (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mission_id INTEGER NOT NULL UNIQUE REFERENCES missions(id),
  carpet_price_per_meter REAL NOT NULL DEFAULT 0,
  insulation_price_per_meter REAL NOT NULL DEFAULT 0,
  glue_price_per_unit REAL NOT NULL DEFAULT 0,
  transport_cost REAL NOT NULL DEFAULT 0,
  worker_transport_cost REAL NOT NULL DEFAULT 0,
  notes TEXT
);
```

## الحسابات التلقائية
تُجمع من جدول المساجد (SUM) ثم تُضرب في أسعار الوحدة:
- تكلفة السجاد = Σ(carpetArea) × carpetPricePerMeter
- تكلفة العازل = Σ(insulationArea) × insulationPricePerMeter
- تكلفة الشلك = Σ(glueCount) × gluePricePerUnit
- تكلفة العمالة = Σ(carpetArea) × installationPricePerMeter
- **الإجمالي** = مجموع الكل + transportCost + workerTransportCost
