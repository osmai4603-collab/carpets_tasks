# القرارات وتحليل التعارضات مع خطة P4 (`p4_supporting_features_2026-12-28`)

## 1. ملخص التعارضات المكتشفة عند اعتبار `p4_supporting_features_2026-12-28` منفذة

| المعرف | موضع التعارض في P4 | المتطلب الجديد | القرار / آلية الحل المعتمدة (`DEC-UIUX-*`) |
| --- | --- | --- | --- |
| **CONF-001** | `p4_supporting_features_2026-12-28/decisions.md` يثبت أن العملة الأساسية هي `YER`؛ و`lib/app.dart` يحول `SAR` إلى `YER` قسراً؛ وواجهات P4 (`donors_management_page.dart`) تثبت `localization.currencyRial` | دعم تعدد العملات (ISO 4217 مثل `YER`, `USD`, `SAR`, `EUR`)، حفظ العملة مع كل سجل مالي، ومنع جمع عملات مختلفة دون تحويل موثق (البند 11) | **DEC-UIUX-001:** إلغاء فرض `YER` كعملة وحيدة في `app.dart` والواجهات، إضافة جدول `currencies` وعمود `currency_code` لجداول الماليات (بما فيها جداول P4: `mission_donors`, `donor_reconciliations`, `cost_estimates`, `worker_transactions`, `transporter_transactions`)، وتحديث تقارير P4 لعرض الرمز ومنع الجمع المختلط. |
| **CONF-002** | `p4_supporting_features_2026-12-28/decisions.md` يثبت أن التطبيق محلي `offline-first` ولا يوجد Backend أو مزامنة سحابية | المتطلبات تذكر `Backend API Contracts` و`API Integration` و`API Loading` (البنود 2، 5.2، 8، 9، 10، 11.3) | **DEC-UIUX-002:** توحيد المصطلح المعماري: أي إشارة إلى `Backend / API` في المتطلبات تُنفذ على طبقة `LocalDataSource / SQLite Schema / Repository / UseCase` المحلية وفق معمارية المشروع الحالية دون إنشاء خادم خارجي. |
| **CONF-003** | واجهات P4 المنفذة في `donors_management_page.dart` تعتمد على `showDialog` (`_DonorFormDialog` ونوافذ المساهمات) | إلغاء `Dialog` / `Modal` / `BottomSheet` لنماذج إدخال السجلات الرئيسية واستبدالها بصفحات مستقلة (البند 3.1 و3.2) | **DEC-UIUX-003:** نقل نموذج المتبرع (والمساهمات الرئيسية) من `showDialog` إلى صفحات نموذج مستقلة مرتبطة بـ `AppRouter` وتستخدم قالب النموذج الموحد. |
| **CONF-004** | `WP-P4-BACKUP-001` يعتمد على فحص توافق إصدار قاعدة البيانات في `manifest.json` داخل أرشيف ZIP المشفر | إضافة جداول/أعمدة `currencies` و`mosque_personnel` يرفع إصدار SQLite من `v17` إلى `v18+` (البنود 5.2 و11.3 و11.4) | **DEC-UIUX-004:** تحديث آلية الاستعادة في `WP-P4-BACKUP-001` لتدعم استعادة نسخ `v17` الأقدم وتطبيق الترحيل إلى `v18+` تلقائياً بأمان دون فقدان البيانات. |
| **CONF-005** | `WP-P4-REPORT-001` ينشئ 5 تقارير PDF/Excel بمجاميع أحادية العملة (`YER`) | يجب إظهار رمز ISO 4217 لكل مبلغ ومنع دمج العملات في المجاميع (البند 11.2 و11.3) | **DEC-UIUX-005:** تعديل مولدات تقارير PDF/Excel في P4 لتفصيل المبالغ والمجاميع حسب `currency_code`. |
| **CONF-006** | بعض مكونات P4 والواجهات الحالية تحتوي نصوصاً أو ألواناً مباشرة أو تحدّث الحالة عبر إعادة تحميل كاملة | الالتزام بقواعد `.agent/rules/ui_standards.md` و`state_management.md` و`localization_rules.md` | **DEC-UIUX-006:** تطبيق التحديث المحلي للحالة (State) بدلاً من إعادة التحميل، ونقل كافة النصوص إلى `.arb` والألوان إلى `ColorScheme`. |

## 2. القرارات المعتمدة

- **DEC-UIUX-001..006:** معتمدة كقواعد حاكمة لفض التعارضات مع `p4_supporting_features_2026-12-28` وتوحيد التنفيذ ضمن معمارية Flutter + Clean Architecture + BLoC/Cubit + SQLite المحلية.
