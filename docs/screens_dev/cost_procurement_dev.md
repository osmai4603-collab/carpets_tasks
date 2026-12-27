# 🔧 تطوير شاشات التكاليف والمشتريات

## 1. نموذج تقدير التكاليف (CostEstimateFormPage)
**المسار**: `lib/features/cost_estimation/presentation/pages/cost_estimate_form_page.dart`

### التبعيات
- **Bloc**: `CostEstimateBloc`
- **States**: `CostEstimateLoaded(estimate, quantities, calculatedTotals)`
- **Events**: `LoadCostEstimateEvent(missionId)`, `UpdatePriceEvent(field, value)`, `SaveCostEstimateEvent`
- **Use Cases**: `GetCostEstimateUseCase`, `SaveCostEstimateUseCase`, `GetMosqueTotalsUseCase`

### هيكل الـ Widget
```
Scaffold
└── body: SingleChildScrollView
    └── Column
        ├── _QuantitiesSummaryCard (للقراءة فقط)
        │   └── Row: سجاد Xم² | عازل Xم² | شلك X جوال
        ├── _SectionTitle("أسعار المواد")
        ├── TextFormField (سعر متر السجاد) → onChanged: recalculate
        ├── TextFormField (سعر متر العازل) → onChanged: recalculate
        ├── TextFormField (سعر جوال الشلك) → onChanged: recalculate
        ├── _SectionTitle("تكاليف أخرى")
        ├── TextFormField (تكلفة نقل المواد)
        ├── TextFormField (تكلفة مواصلات المفرشين)
        ├── TextFormField (ملاحظات)
        ├── Divider
        ├── _TotalsCard (يُحدّث فورياً)
        │   ├── _TotalRow("تكلفة السجاد", qty × price)
        │   ├── _TotalRow("تكلفة العازل", qty × price)
        │   ├── _TotalRow("تكلفة الشلك", qty × price)
        │   ├── _TotalRow("أجور العمل", totalCarpet × installPrice)
        │   ├── _TotalRow("نقل المواد", transportCost)
        │   ├── _TotalRow("مواصلات المفرشين", workerTransportCost)
        │   ├── Divider
        │   └── _TotalRow("المجموع الكلي", grandTotal, bold+large)
        └── ElevatedButton ("حفظ")
```

### الحساب الفوري
```dart
// في الـ Bloc عند UpdatePriceEvent:
final carpetCost = quantities.totalCarpet * estimate.carpetPrice;
final insulationCost = quantities.totalInsulation * estimate.insulationPrice;
final glueCost = quantities.totalGlue * estimate.gluePrice;
final laborCost = quantities.totalCarpet * mission.installationPricePerMeter;
final grandTotal = carpetCost + insulationCost + glueCost + laborCost
    + estimate.transportCost + estimate.workerTransportCost;
```

---

## 2. ملخص التكاليف (CostSummaryPage)
**المسار**: `lib/features/cost_estimation/presentation/pages/cost_summary_page.dart`

### هيكل الـ Widget
```
Scaffold
├── AppBar: actions [PDF, Excel, واتساب]
└── body: SingleChildScrollView
    ├── _ReportHeader (اسم المهمة + فاعل الخير + التاريخ)
    ├── DataTable (البند | الكمية | سعر الوحدة | الإجمالي)
    └── _GrandTotalCard (المجموع + العملة)
```

### التصدير
```dart
// PDF
final pdf = CostReportPdfGenerator.generate(estimate, mission, quantities);
await pdf.saveToAppDir();
await Share.shareXFiles([pdfFile]);

// Excel
final excel = CostReportExcelGenerator.generate(...);
await Share.shareXFiles([excelFile]);
```

---

## 3. قائمة المشتريات (PurchasesListPage)
**المسار**: `lib/features/procurement/presentation/pages/purchases_list_page.dart`

- **Bloc**: `PurchasesBloc`
- بنية مشابهة لقوائم أخرى مع بطاقة مقارنة في الأعلى:
```
_ComparisonCard
├── _ProgressBar("سجاد", bought/required)
├── _ProgressBar("عازل", bought/required)
└── _ProgressBar("شلك", bought/required)
```

## 4. نموذج عملية شراء (PurchaseFormPage)
**المسار**: `lib/features/procurement/presentation/pages/purchase_form_page.dart`

- **Bloc**: `PurchaseFormBloc`
- SegmentedButton لنوع المادة + حقول الكمية والسعر + حساب تلقائي للإجمالي

### الملفات المطلوبة
```
lib/features/cost_estimation/presentation/
├── bloc/ (cost_estimate_bloc +events +states)
├── pages/ (cost_estimate_form_page, cost_summary_page)
└── widgets/ (quantities_card, totals_card, report_header)

lib/features/procurement/presentation/
├── bloc/ (purchases_bloc, purchase_form_bloc)
├── pages/ (purchases_list_page, purchase_form_page)
└── widgets/ (purchase_card, comparison_card)
```
