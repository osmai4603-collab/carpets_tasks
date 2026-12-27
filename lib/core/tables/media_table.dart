final class MediaTable {
  static const MediaTable _instance = MediaTable._internal();
  factory MediaTable() => _instance;
  const MediaTable._internal();

  final String tableName = 'media';

  final String id = 'id';
  final String mosqueId = 'mosque_id';
  final String type = 'type'; // يحدد نوع الوسائط بناءً على [MediaTypeEnum] (image, video)
  final String filePath = 'file_path';
  final String caption = 'caption'; // نص توضيحي أو وصف مرفق مع الوسائط (الصورة أو الفيديو) لتوضيح محتواها
  final String createdAt = 'created_at';
  final String updatedAt = 'updated_at';
  final String isDeleted = 'is_deleted';

  List<String> get columns => [
    id,
    mosqueId,
    type,
    filePath,
    caption,
    createdAt,
    updatedAt,
    isDeleted,
  ];
}
