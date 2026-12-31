# خطة التحسين الشامل لواجهة وتجربة المستخدم ومعالجة العيوب الوظيفية (UI/UX & Functional Remediation)

- **Plan ID:** `PLAN-CARPETS-UIUX-REMEDIATION`
- **الإصدار:** `1.0.0`
- **الحالة:** `BASELINED` — حزمة التخطيط وعقود العمل والتنفيذ والتحقق مكتملة ومتحققة آلياً.
- **المسار:** `docs/plans/ui_ux_remediation_2026-12-31/`
- **البيان المعياري:** [execution-plan.json](execution-plan.json)
- **الخطة السردية:** [execution-plan.md](execution-plan.md)
- **القرارات والتعارضات مع P4:** [decisions.md](decisions.md)
- **سجل التغييرات:** [change-log.md](change-log.md)

## النطاق والهدف

تغطي هذه الخطة التنفيذية معالجة المشكلات التصميمية والوظيفية على مستوى تطبيق `carpets_tasks` بالكامل (Application-Wide UI/UX & Functional Remediation) مع افتراض أن خطة `p4_supporting_features_2026-12-28` منفذة ومعتمدة:

1. **الفحص المرجعي وتحليل الأسباب الجذرية** (`WP-UIUX-BASE-001`).
2. **نظام التصميم الموحد والمكونات المشتركة والوضعين الفاتح والداكن** (`WP-UIUX-DS-001`).
3. **بنية التنقل، إلغاء النماذج المنبثقة، إصلاح زر المتبرعين، توحيد النماذج، ونموذج المسجد المتعدد** (`WP-UIUX-NAV-001`).
4. **التوطين الكامل، الاتجاهية على مستوى التطبيق، الحقول الرقمية LTR، وتحسين شريط التنقل** (`WP-UIUX-L10N-001`).
5. **إصلاح العيوب الوظيفية: خارطة الطريق، قائمة الحملات، وإعادة تحميل الإعدادات** (`WP-UIUX-FUNC-001`).
6. **دعم تعدد العملات (ISO 4217) وسلامة البيانات المالية والترحيل** (`WP-UIUX-CURR-001`).
7. **التدقيق الشامل على مستوى التطبيق، اختبارات القبول، والتوثيق النهائي** (`WP-UIUX-AUDIT-001`).

## المهارات المدمجة في هذه الخطة

تم استيراد مهارات تدقيق الواجهات وتجربة المستخدم المطلوبة إلى `.agent/skills/`:
- `color-contrast-auditor`
- `design-system-tokens-auditor`
- `forms-ux-auditor`
- `responsive-layout-auditor`
- `typography-readability-auditor`
- `ui-design-principles-auditor`
- `usability-heuristics-auditor`

بالإضافة إلى مهارات المشروع القائمة: `architecture-auditor`, `functional-auditor`, `sqlite3_management`, `performance_auditor`, `integration_test`.

## المواصفة

أُعدت الخطة وفق مهارة `execution-plan-engineering` (`4.1.0`) ومواصفة `TCA-SPEC-001@1.0.0`، وبنيت على `Plan Manifest 2.1.0` و`WorkPackage 1.1.0` و`Execution/Verification Contract 1.0.0`.
