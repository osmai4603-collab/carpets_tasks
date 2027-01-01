# المرحلة 4: بنية التنقل، النماذج الموحدة، إصلاح المتبرعين، ونموذج المسجد (WP-UIUX-NAV-001)

- **الحزمة المرتبطة:** `WP-UIUX-NAV-001` (`WAVE-003`)
- **المهارات المطلوبة:** `forms-ux-auditor`, `usability-heuristics-auditor`, `sqlite3_management`

## الهدف

1. تفعيل نظام التنقل المركزي (`AppRouter` و`AppRouteKeys`) وربطه بـ `MaterialApp` في `lib/app.dart` مع الحفاظ على `navigatorKey`.
2. إلغاء `showDialog`/`BottomSheet` الخاصة بإدخال وتعديل السجلات الرئيسية ونقلها إلى صفحات نموذج مستقلة (Dedicated Form Pages).
3. إصلاح زر إضافة المتبرعين (`donors_management_page.dart`) وربطه بصفحة نموذج مستقلة مع تحديث القائمة محلياً بعد الحفظ.
4. إنشاء قالب نموذج موحد (`AppFormPage`, `AppFormSection`, حقول ومحددات وأزرار حفظ/إلغاء موحدة).
5. إعادة تصميم نموذج المسجد لقسمين ودعم تعدد الأئمة والوكلاء عبر `mosque_personnel` مع ترحيل SQLite آمن `v23+`.

## فرز `showDialog` المرصود (قرار DEC-UIUX-003)

### تُنقل إلى صفحات مستقلة (نماذج إدخال/تعديل سجلات رئيسية)

- `lib/features/human_resources/presentation/pages/donors_management_page.dart:73` — إضافة/تعديل متبرع (إصلاح زر الإضافة + دورة الحفظ).
- `lib/features/campaigns/presentation/pages/missions_page.dart:684` — نموذج حملة/مهمة رئيسية.
- `lib/features/human_resources/presentation/pages/mosques_page.dart:74` — نموذج مسجد.
- `lib/features/finances/presentation/pages/purchases_list_page.dart:530` — نموذج شراء.
- `lib/features/execution/presentation/pages/assign_workers_page.dart:591,665,700` — نماذج تعيين/مصروف/دفعة مرتبطة بسجل تنفيذي.
- `lib/features/execution/presentation/pages/mission_tasks_page.dart:465,537` — نماذج مهام/تعيينات مسار التنفيذ.
- `lib/features/finances/presentation/pages/settlement_ledger_page.dart:153` — نموذج إدخال/تعديل سجل تسوية.

### تبقى `Dialog` (تأكيد/حذف/كلمة مرور/ملاحظة قصيرة/معاينة)

- `donors_management_page.dart:88,380` (تأكيد/حذف/إجراء بسيط)
- `missions_page.dart:700` (تأكيد/حذف)
- `human_resources/presentation/pages/resources_page.dart:176,217` (تأكيد/حذف)
- `mosques_page.dart:198` (تأكيد/حذف)
- `control/presentation/pages/settings_page.dart:39` (كلمة مرور/تأكيد حساس)
- `control/presentation/widgets/restore_picker_widget.dart:41,84` (اختيار/تأكيد استعادة)
- `control/presentation/pages/media_gallery_page.dart:554,577` (معاينة/تأكيد)

> أي `showDialog` إضافي يُكتشف أثناء التنفيذ يُصنّف بنفس القاعدة ويُوثّق في evidence.

## خطة `mosque_personnel` (DEC-UIUX-004/007)

- **الجدول الجديد:** `mosque_personnel` (id, mosque_id FK, role [`imam`/`agent`], name, phone, notes, created_at, updated_at, is_deleted/deleted_at حسب نمط المشروع).
- **الترحيل:** رفع `_version` في `lib/core/database/sqlite_service.dart` من `22` إلى `23` وإضافة `migrateMosquePersonnel` (أو ما يعادله ضمن نمط migrations الحالي).
- **ترحيل البيانات الحالية:** نسخ `imam_name`/`imam_phone` من `mosques` إلى صف `mosque_personnel` بدور `imam` عند وجود قيمة غير فارغة.
- **التوافق العكسي:** الحفاظ على استعادة النسخ `v16..v22` ثم ترقيتها إلى `v23`.
- **الطبقات:** تحديث `MosquesTable` + DataSource/Repository/UseCases/Cubit/UI لنموذج المسجد (قسم بيانات المسجد + قسم الأشخاص مع إضافة/تعديل/حذف متعدد).

## سجل التنفيذ — 2027-01-01

- فُعّل `AppRouter` مع `AppRouteKeys` في `MaterialApp` مع الإبقاء على `AppRouter.navigatorKey` و`AuthGate` ومسار لوحة التحكم. صارت المسارات ذات النتائج المكتوبة ترجع `MaterialPageRoute<T>` المطابق لعقد `pushNamed<T>`، بما فيها نتائج المتبرع والحملة والمسجد والمهمة والتعيين والكميات والتسوية.
- نُقلت نماذج المتبرع ومساهمته والحملة وتقدير التكلفة والمسجد والشراء وتعيين العامل ومهمة المسجد والكميات المنجزة وقيد التسوية إلى صفحات مستقلة. حُفظت صفحة المصدر وحالتها عبر الدفع ثم الرجوع إلى المكدس نفسه.
- بني `AppFormPage` و`AppFormSection` وحقلا الرقم والهاتف المشتركان؛ استُخدمت صفحات النموذج في كل التدفقات أعلاه. لأن العقد يطلب «12 عنصراً قياسياً» دون أن يسردها، يوثق التقرير تفسيراً تشغيلياً من اثني عشر معياراً ملموساً للقالب بدلاً من نسب قائمة غير موجودة إلى العقد.
- بقيت الحوارات الموجودة ضمن النطاق تأكيد حذف/إزالة، وملاحظات قصيرة/سبب عكس/مراجعة سجل تاريخي فقط؛ لا يبقى حوار لإدخال أو تعديل سجل رئيسي.
- أضيف `mosque_personnel` وطبقات الكيان/الموديل/المستودع/حالات المسجد/الواجهة. حفظ بيانات المسجد والأشخاص معاً داخل معاملة واحدة؛ وحُذف الأشخاص المستبعدون حذفاً منطقياً. بقيت أعمدة الإمام القديمة في `mosques` للتوافق، وتُحدّث من أول إمام في النموذج.
- أصبح إصدار قاعدة البيانات `23` مع ترحيل آمن وقابل لإعادة التشغيل ينسخ الإمام القديم غير الفارغ، ويُبقي دعم الإصدارات السابقة ابتداءً من `16`.
- روجعت مهارات `forms-ux-auditor` و`usability-heuristics-auditor` و`sqlite3_management` أثناء التنفيذ؛ تفاصيل تطبيقها وأدلة التحقق في [تقرير P3](../evidence/WP-UIUX-NAV-001-report.md).

**حالة التنفيذ:** اكتمل التنفيذ البرمجي. حالة التحقق والإغلاق النهائي موثقة في سجلات الحزمة؛ تتطلب مراجعة مستقلة منفصلة وفق عقد التحقق.
