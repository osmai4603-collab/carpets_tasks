# 🔧 تطوير معرض الوسائط (MediaGalleryWidget)

**المسار**: `lib/features/documentation/presentation/widgets/media_gallery_widget.dart`

## التبعيات
- **Bloc**: `MediaBloc`
- **Events**: `LoadMediaEvent(mosqueId)`, `CaptureImageEvent`, `CaptureVideoEvent`, `PickFromGalleryEvent`, `DeleteMediaEvent(id)`, `ShareMediaEvent(id)`
- **Use Cases**: `AddMediaUseCase`, `DeleteMediaUseCase`, `GetMediaByMosqueUseCase`
- **حزم**: `image_picker`, `share_plus`, `path_provider`
- **خدمة**: `WatermarkService` (إضافة علامة مائية)

## هيكل الـ Widget
```
BlocProvider<MediaBloc>
└── Column
    ├── Text("التوثيق")
    ├── BlocBuilder → GridView.builder(crossAxisCount: 3)
    │   └── GestureDetector
    │       └── Stack
    │           ├── Image.file (صورة مصغرة)
    │           └── Positioned (أيقونة فيديو إن كان فيديو)
    ├── Row
    │   ├── IconButton(📷 التقاط صورة)
    │   ├── IconButton(🎥 التقاط فيديو)
    │   └── IconButton(🖼️ من المعرض)
```

## WatermarkService
```dart
class WatermarkService {
  static Future<File> addWatermark(File image, {
    required String mosqueName,
    required String date,
    required int taskNumber,
  }) async {
    // استخدام Canvas لإضافة نص شفاف أسفل يمين الصورة
    // النص: "مسجد X | التاريخ | مهمة #N"
  }
}
```

## الملفات
```
lib/features/documentation/
├── data/ (media_model, data_source, repository)
├── domain/ (media_entity, media_type_enum, usecases, repository interface)
├── presentation/
│   ├── bloc/ (media_bloc +events +states)
│   └── widgets/
│       ├── media_gallery_widget.dart
│       └── media_viewer_dialog.dart
└── services/
    └── watermark_service.dart
```
