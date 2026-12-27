# 🔧 تطوير التقارير (Reports)

## 1. قائمة التقارير (ReportsMenuPage)
**المسار**: `lib/features/reports/presentation/pages/reports_menu_page.dart`

- لا يحتاج Bloc (شاشة ثابتة)
- يستقبل: `int missionId`
- Widget: `ListView` مع 5 بطاقات `_ReportTypeCard(icon, title, description, onTap)`
- كل بطاقة → `Navigator.push(ReportViewerPage(missionId, reportType))`

## 2. عارض التقرير (ReportViewerPage)
**المسار**: `lib/features/reports/presentation/pages/report_viewer_page.dart`

### التبعيات
- **Bloc**: `ReportViewerBloc`
- **Events**: `GenerateReportEvent(missionId, type)`, `ExportPdfEvent`, `ExportExcelEvent`, `ShareEvent`
- **Use Cases**: حسب نوع التقرير (5 use cases)

### هيكل الـ Widget
```
Scaffold
├── AppBar: actions [PDF, Excel, واتساب]
└── body: BlocBuilder
    └── SingleChildScrollView
        └── Column
            ├── _ReportHeader (اسم التطبيق + المهمة + فاعل الخير + التاريخ)
            └── _ReportContent (حسب النوع)
```

### خدمات التصدير
```
lib/features/reports/services/
├── pdf_generator.dart         // توليد PDF مع هيدر مخصص في كل صفحة
├── excel_generator.dart       // توليد Excel
└── report_share_service.dart  // مشاركة عبر Share Intent
```

## الملفات
```
lib/features/reports/
├── domain/
│   ├── entities/ (report_data_entity)
│   └── usecases/ (5 use cases لكل نوع تقرير)
├── presentation/
│   ├── bloc/ (report_viewer_bloc +events +states)
│   ├── pages/ (reports_menu_page, report_viewer_page)
│   └── widgets/ (report_header, report_tables)
└── services/ (pdf_generator, excel_generator)
```
