# 🗄️ مخطط هيكل قاعدة البيانات (Database Schema Guide)

يحتوي هذا المستند على تفاصيل ومواصفات قاعدة بيانات SQLite الخاصة بتطبيق **إدارة فرش المساجد**. تم تصميم هذا المخطط ليتوافق مع معايير الأداء والنزاهة المرجعية (Referential Integrity) مع استخدام الفهارس لتسريع العمليات.

---

## 🗺️ مخطط العلاقات بين الجداول (ER Diagram)

```mermaid
erDiagram
    donors ||--o{ mission_donors : "donates"
    missions ||--o{ mission_donors : "receives"
    missions ||--o{ worker_transactions : "finances"
    workers ||--o{ worker_transactions : "receives"
    missions ||--o{ transporter_transactions : "finances"
    transporters ||--o{ transporter_transactions : "receives"
    missions ||--o{ mission_tasks : "has"
    mosques ||--o{ mission_tasks : "assigned to"
    mission_tasks ||--o{ mission_task_workers : "executed by"
    workers ||--o{ mission_task_workers : "works on"
    missions ||--o1 cost_estimates : "estimated by"
    missions ||--o{ purchases : "buys for"
    mosques ||--o{ media : "contains"
```

---

## 📋 تفاصيل الجداول والقيود

### 1. جدول المتبرعين (`donors`)
يخزن البيانات التعريفية للمتبرعين والجهات الداعمة.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | المعرف الفريد للمتبرع |
| `name` | `TEXT` | `NOT NULL` | اسم المتبرع |
| `phone` | `TEXT` | `NOT NULL` | رقم الهاتف |
| `notes` | `TEXT` | `NULL` | ملاحظات إضافية |
| `created_at` | `TEXT` | `NOT NULL DEFAULT (DATETIME('now', 'localtime'))` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL DEFAULT (DATETIME('now', 'localtime'))` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL DEFAULT 0` | مؤشر الحذف المنطقي (`0` أو `1`) |

---

### 2. جدول العمال (`workers`)
بيانات الفنيين والعمال المسؤولين عن تنفيذ عمليات الفرش والتركيب.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | المعرف الفريد للعامل |
| `name` | `TEXT` | `NOT NULL` | اسم العامل |
| `phone` | `TEXT` | `NOT NULL` | رقم الهاتف |
| `created_at` | `TEXT` | `NOT NULL DEFAULT (DATETIME('now', 'localtime'))` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL DEFAULT (DATETIME('now', 'localtime'))` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL DEFAULT 0` | مؤشر الحذف المنطقي |

---

### 3. جدول المعاملات المالية للعمال (`worker_transactions`)
توثيق المستحقات المالية والسلف للعمال المرتبطة بكل حملة.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف المعاملة |
| `worker_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `workers(id)` |
| `mission_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `missions(id)` |
| `type` | `TEXT` | `NOT NULL CHECK(type IN ('advance', 'earning'))` | نوع الحركة (سلفة أو استحقاق) |
| `amount` | `REAL` | `NOT NULL CHECK(amount > 0)` | قيمة المبلغ المالي |
| `description` | `TEXT` | `NULL` | تفاصيل إضافية عن الحركة المادية |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

*   **العلاقات:**
    *   `FOREIGN KEY (worker_id) REFERENCES workers(id) ON DELETE CASCADE`
    *   `FOREIGN KEY (mission_id) REFERENCES missions(id) ON DELETE CASCADE`

---

### 4. جدول الناقلين (`transporters`)
بيانات مقدمي خدمات الشحن والنقل للمواد أو الطواقم.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف الناقل |
| `name` | `TEXT` | `NOT NULL` | اسم الناقل |
| `phone` | `TEXT` | `NOT NULL` | رقم الهاتف |
| `type` | `TEXT` | `NULL` | نوع وسيلة النقل |
| `routes` | `TEXT` | `NULL` | مسارات النقل المغطاة |
| `address` | `TEXT` | `NULL` | عنوان مقر الناقل |
| `notes` | `TEXT` | `NULL` | ملاحظات عامة |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

---

### 5. جدول المعاملات المالية للناقلين (`transporter_transactions`)
تسجيل المبالغ المالية المصروفة للناقلين لقاء خدماتهم.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف المعاملة المادية |
| `transporter_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `transporters(id)` |
| `mission_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `missions(id)` |
| `type` | `TEXT` | `NOT NULL CHECK(type IN ('advance', 'payment'))` | نوع الحركة (مقدم أو دفعة نهائية) |
| `amount` | `REAL` | `NOT NULL CHECK(amount > 0)` | قيمة المبلغ المالي |
| `description` | `TEXT` | `NULL` | وصف الخدمة المقدمة |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

*   **العلاقات:**
    *   `FOREIGN KEY (transporter_id) REFERENCES transporters(id) ON DELETE CASCADE`
    *   `FOREIGN KEY (mission_id) REFERENCES missions(id) ON DELETE CASCADE`

---

### 6. جدول الحملات الكبرى (`missions`)
يمثل المشاريع أو الحملات الشاملة المخططة لفرش المساجد.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف الحملة |
| `title` | `TEXT` | `NOT NULL` | اسم/عنوان الحملة |
| `description` | `TEXT` | `NULL` | وصف أو أهداف الحملة |
| `status` | `TEXT` | `NOT NULL DEFAULT 'pendingApproval' CHECK(...)` | حالة الحملة الحالية |
| `installation_price_per_meter` | `REAL` | `NOT NULL DEFAULT 0 CHECK(>= 0)` | سعر التركيب للمتر الواحد |
| `total_budget` | `REAL` | `NULL CHECK(total_budget >= 0)` | الميزانية الإجمالية التقديرية |
| `received_amount` | `REAL` | `NULL CHECK(received_amount >= 0)` | إجمالي المبالغ المستلمة للتنفيذ |
| `start_date` | `TEXT` | `NULL` | تاريخ بداية الحملة |
| `end_date` | `TEXT` | `NULL` | تاريخ انتهاء الحملة |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

*   **القيم المقبولة للحالة (`status`):**
    الحالات الثماني لسير العمل: `surveying` (معاينة) - `estimating` (تقدير تكلفة) - `pendingApproval` (بانتظار الموافقة) - `approved` (معتمدة) - `purchasing` (مرحلة الشراء) - `executing` (مرحلة التنفيذ) - `settling` (مرحلة التسوية والتدقيق المالي) - `completed` (مكتملة). وتبقى `canceled` (ملغاة) مدعومة للحفاظ على السجلات القديمة.

---

### 7. جدول تبرعات الحملة (`mission_donors`)
يربط المتبرعين بالمهام لتوثيق المساهمات المالية المخصصة لكل حملة.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف علاقة التبرع |
| `mission_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `missions(id)` |
| `donor_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `donors(id)` |
| `contribution_amount` | `REAL` | `NULL CHECK(contribution_amount >= 0)` | مبلغ المساهمة الفردي |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

*   **القيود الفريدة والعلاقات:**
    *   `UNIQUE(mission_id, donor_id)`: يمنع تكرار نفس المتبرع في نفس الحملة.
    *   `FOREIGN KEY (mission_id) REFERENCES missions(id) ON DELETE CASCADE`
    *   `FOREIGN KEY (donor_id) REFERENCES donors(id) ON DELETE CASCADE`

---

### 8. جدول المساجد (`mosques`)
تخزين معلومات المساجد المستهدفة.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف المسجد |
| `name` | `TEXT` | `NOT NULL` | اسم المسجد |
| `city` | `TEXT` | `NOT NULL` | المدينة |
| `district` | `TEXT` | `NOT NULL` | الحي |
| `village` | `TEXT` | `NULL` | القرية / الهجرة |
| `latitude` | `REAL` | `NULL` | إحداثيات خط العرض الجغرافي |
| `longitude` | `REAL` | `NULL` | إحداثيات خط الطول الجغرافي |
| `imam_name` | `TEXT` | `NOT NULL` | اسم الإمام أو المسؤول |
| `imam_phone` | `TEXT` | `NOT NULL` | رقم هاتف المسؤول |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

---

### 9. جدول مهام الحملة (`mission_tasks`)
يربط المسجد المستهدف بالحملة الكبرى لتوثيق تفاصيل المساحة والاحتياجات.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف المهمة |
| `mission_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `missions(id)` |
| `mosque_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `mosques(id)` |
| `priority` | `TEXT` | `NOT NULL DEFAULT 'normal' CHECK(...)` | مستوى الأولوية |
| `carpet_area` | `REAL` | `NOT NULL DEFAULT 0 CHECK(>= 0)` | مساحة السجاد المطلوبة بالـ $m^2$ |
| `insulation_area` | `REAL` | `NOT NULL DEFAULT 0 CHECK(>= 0)` | مساحة اللباد المطلوبة بالـ $m^2$ |
| `glue_count` | `INTEGER` | `NOT NULL DEFAULT 0 CHECK(>= 0)` | عدد علب الصمغ المطلوبة |
| `delivered_carpet_area` | `REAL` | `DEFAULT 0 CHECK(>= 0)` | مساحة السجاد المستلمة فعلياً |
| `delivered_insulation_area` | `REAL` | `DEFAULT 0 CHECK(>= 0)` | مساحة اللباد المستلمة فعلياً |
| `delivered_glue_count` | `INTEGER` | `DEFAULT 0 CHECK(>= 0)` | عدد علب الصمغ المستلمة فعلياً |
| `task_number` | `INTEGER` | `NULL` | ترتيب أو رقم المهمة التتابعي |
| `task_status` | `TEXT` | `NOT NULL DEFAULT 'pending' CHECK(...)` | الحالة التشغيلية للمهمة |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

*   **القيود (Constraints):**
    *   `CHECK(priority IN ('important', 'normal'))`
    *   `CHECK(task_status IN ('pending', 'inProgress', 'completed'))`
    *   `FOREIGN KEY (mission_id) REFERENCES missions(id) ON DELETE CASCADE`
    *   `FOREIGN KEY (mosque_id) REFERENCES mosques(id) ON DELETE CASCADE`

---

### 10. جدول عمال مهام الحملة (`mission_task_workers`)
تخصيص المساحات وتوزيع الأجور على العمال المساهمين في تنفيذ فرش كل مسجد.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف التكليف |
| `mission_task_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `mission_tasks(id)` |
| `worker_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `workers(id)` |
| `assigned_area` | `REAL` | `NULL CHECK(assigned_area >= 0)` | المساحة المخصصة للعامل بالـ $m^2$ |
| `earned_amount` | `REAL` | `NULL CHECK(earned_amount >= 0)` | المبلغ المستحق للعامل لهذه المهمة |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

*   **الروابط والقيود:**
    *   `UNIQUE(mission_task_id, worker_id)`: يمنع تكرار تكليف نفس العامل بنفس المهمة.
    *   `FOREIGN KEY (mission_task_id) REFERENCES mission_tasks(id) ON DELETE CASCADE`
    *   `FOREIGN KEY (worker_id) REFERENCES workers(id) ON DELETE CASCADE`

---

### 11. جدول التكاليف التقديرية (`cost_estimates`)
تسجيل الميزانية التقديرية وأسعار الوحدات المتوقعة لتنفيذ كامل ألعاب الحملة.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف الميزانية التقديرية |
| `mission_id` | `INTEGER` | `NOT NULL UNIQUE`, `FOREIGN KEY` | مرتبط بـ `missions(id)` (سجل واحد كحد أقصى) |
| `carpet_price_per_meter` | `REAL` | `NOT NULL DEFAULT 0 CHECK(>= 0)` | سعر متر السجاد التقديري |
| `insulation_price_per_meter` | `REAL` | `NOT NULL DEFAULT 0 CHECK(>= 0)` | سعر متر اللباد التقديري |
| `glue_price_per_unit` | `REAL` | `NOT NULL DEFAULT 0 CHECK(>= 0)` | سعر علبة الصمغ التقديري |
| `installation_price_per_meter` | `REAL` | `NOT NULL DEFAULT 0 CHECK(>= 0)` | سعر تركيب المتر التقديري |
| `transport_cost` | `REAL` | `NOT NULL DEFAULT 0 CHECK(>= 0)` | تكلفة شحن المواد التقديرية |
| `worker_transport_cost` | `REAL` | `NOT NULL DEFAULT 0 CHECK(>= 0)` | تكلفة نقل العمال التقديرية |
| `notes` | `TEXT` | `NULL` | تفاصيل إضافية للميزانية |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

*   **العلاقات:**
    *   `FOREIGN KEY (mission_id) REFERENCES missions(id) ON DELETE CASCADE`

---

### 12. جدول المشتريات الفعلية (`purchases`)
تسجيل المواد والقطع التي تم شراؤها فعلياً من الأسواق أو الموردين لصالح المشروع.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف الفاتورة/المشترى |
| `mission_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `missions(id)` |
| `material_type` | `TEXT` | `NOT NULL CHECK(...)` | نوع المادة المشتراة |
| `quantity` | `REAL` | `NOT NULL CHECK(quantity > 0)` | كمية القطع/الأمتار |
| `unit_price` | `REAL` | `NOT NULL CHECK(unit_price >= 0)` | سعر القطعة/المتر الواحد |
| `total_price` | `REAL` | `NOT NULL CHECK(total_price >= 0)` | إجمالي قيمة الفاتورة |
| `supplier_name` | `TEXT` | `NULL` | اسم الشركة الموردة |
| `notes` | `TEXT` | `NULL` | تفاصيل أو ملحوظات الفاتورة |
| `purchase_date` | `TEXT` | `NOT NULL DEFAULT (DATETIME('now', 'localtime'))` | تاريخ الشراء الفعلي |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

*   **القيود والعلاقات:**
    *   `CHECK(material_type IN ('carpet', 'insulation', 'glue'))`
    *   `FOREIGN KEY (mission_id) REFERENCES missions(id) ON DELETE CASCADE`

---

### 13. جدول المرفقات والوسائط (`media`)
يربط الصور واللقطات بالمعاينات الجغرافية للمساجد.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف المرفق |
| `mosque_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY` | مرتبط بـ `mosques(id)` |
| `type` | `TEXT` | `NOT NULL CHECK(type IN ('image', 'video'))` | تصنيف المرفق (صورة أو فيديو) |
| `file_path` | `TEXT` | `NOT NULL` | مسار تخزين الملف محلياً |
| `caption` | `TEXT` | `NULL` | تعليق أو عنوان مرافق للمرفق |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإنشاء |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

*   **العلاقات:**
    *   `FOREIGN KEY (mosque_id) REFERENCES mosques(id) ON DELETE CASCADE`

---

### 14. جدول الإشعارات (`notifications`)
تخزين وإدارة تنبيهات النظام داخل التطبيق.

| اسم الحقل | نوع البيانات | القيود | الوصف |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT NOT NULL` | معرف الإشعار الفريد |
| `type` | `TEXT` | `NOT NULL` | نوع التنبيه |
| `title` | `TEXT` | `NOT NULL` | عنوان الإشعار التلخيصي |
| `body` | `TEXT` | `NOT NULL` | نص التنبيه التفصيلي |
| `related_id` | `INTEGER` | `NULL` | معرف العنصر ذي الصلة بالمشكلة |
| `related_type` | `TEXT` | `NULL` | نوع الكائن المرتبط (مثل `mission`, `task`) |
| `is_read` | `INTEGER` | `NOT NULL DEFAULT 0 CHECK(is_read IN (0, 1))` | حالة القراءة |
| `created_at` | `TEXT` | `NOT NULL` | تاريخ الإرسال |
| `updated_at` | `TEXT` | `NOT NULL` | تاريخ آخر تحديث |
| `is_deleted` | `INTEGER` | `NOT NULL` | مؤشر الحذف المنطقي |

---

## ⚡ الفهارس المُحسنة (Performance Indexes)

تم إنشاء الفهارس التالية لضمان السرعة القصوى أثناء تصفية وتصفح السجلات والروابط:

```sql
-- فهارس ربط المتبرعين بالحملات
CREATE INDEX IF NOT EXISTS idx_mission_donors_mission_id ON mission_donors(mission_id);
CREATE INDEX IF NOT EXISTS idx_mission_donors_donor_id ON mission_donors(donor_id);

-- فهارس مهام المساجد
CREATE INDEX IF NOT EXISTS idx_mission_tasks_mission_id ON mission_tasks(mission_id);
CREATE INDEX IF NOT EXISTS idx_mission_tasks_mosque_id ON mission_tasks(mosque_id);

-- فهارس عمال المهام
CREATE INDEX IF NOT EXISTS idx_mission_task_workers_task_id ON mission_task_workers(mission_task_id);
CREATE INDEX IF NOT EXISTS idx_mission_task_workers_worker_id ON mission_task_workers(worker_id);

-- فهارس مرفقات المعاينات للمساجد
CREATE INDEX IF NOT EXISTS idx_media_mosque_id ON media(mosque_id);

-- فهارس تقدير الميزانيات والمشتريات
CREATE INDEX IF NOT EXISTS idx_cost_estimates_mission_id ON cost_estimates(mission_id);
CREATE INDEX IF NOT EXISTS idx_purchases_mission_id ON purchases(mission_id);

-- فهارس المعاملات المالية للعمال والناقلين
CREATE INDEX IF NOT EXISTS idx_worker_transactions_worker_id ON worker_transactions(worker_id);
CREATE INDEX IF NOT EXISTS idx_worker_transactions_mission_id ON worker_transactions(mission_id);
CREATE INDEX IF NOT EXISTS idx_transporter_transactions_transporter_id ON transporter_transactions(transporter_id);
CREATE INDEX IF NOT EXISTS idx_transporter_transactions_mission_id ON transporter_transactions(mission_id);

-- فهرس التنبيهات غير المقروءة
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);
```
