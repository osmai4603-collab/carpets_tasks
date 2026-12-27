# 📸 خطة الميزة 10: التوثيق (Documentation)
> [!NOTE]
> المهام التنفيذية لهذه الخطة موجودة في: [documentation_10_tasks.md](../phases_plans_tasks/documentation_10_tasks.md)


## الهدف
توثيق العمل بالصور والفيديوهات لكل مسجد ومشاركتها عبر واتساب.

## الطبقات المطلوبة

### طبقة Domain
- **Entity**: `MediaEntity` (id, mosqueId, type, filePath, caption?, createdAt)
- **Enum**: `MediaType` (image, video)
- **Repository**: `MediaRepository` (add, delete, getByMosque)
- **Use Cases**: AddMedia, DeleteMedia, GetMediaByMosque, ShareMedia

### طبقة Data
- **Model**: `MediaModel`
- **Data Source + Repository**: واجهة + تنفيذ

### طبقة Presentation
- **Bloc**: `MediaBloc`
- **الشاشات/المكونات**:
  1. `MediaGalleryWidget` - معرض صور وفيديوهات (يُدمج في شاشة تفاصيل المسجد)
  2. دعم التقاط من الكاميرا واختيار من المعرض
  3. مشاركة عبر Android Share Intent (واتساب)

## جدول قاعدة البيانات
```sql
CREATE TABLE media (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mosque_id INTEGER NOT NULL REFERENCES mosques(id),
  type TEXT NOT NULL CHECK(type IN ('image', 'video')),
  file_path TEXT NOT NULL,
  caption TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
```

## التبعيات المطلوبة
```yaml
dependencies:
  image_picker: ^1.x      # التقاط صور/فيديو
  share_plus: ^10.x       # مشاركة عبر واتساب
  path_provider: ^2.x     # حفظ الملفات محلياً
```
