import '../../../../core/enums/media_type_enum.dart';
import '../../domain/entities/media_entity.dart';

class MediaModel extends MediaEntity {
  const MediaModel({
    required super.id,
    required super.mosqueId,
    required super.type,
    required super.filePath,
    super.originalFilePath,
    super.missionTaskId,
    super.captureToken,
    required super.caption,
    required super.createdAt,
    required super.updatedAt,
    required super.isDeleted,
  });

  factory MediaModel.fromJson(Map<String, dynamic> json) {
    return MediaModel(
      id: json['id'] as int,
      mosqueId: json['mosque_id'] as int,
      type: MediaTypeEnum.of(json['type'] as String),
      filePath: json['file_path'] as String,
      originalFilePath: json['original_file_path'] as String?,
      missionTaskId: json['mission_task_id'] as int?,
      captureToken: json['capture_token'] as String?,
      caption: json['caption'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isDeleted: (json['is_deleted'] as int) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mosque_id': mosqueId,
      'type': type.name,
      'file_path': filePath,
      'original_file_path': originalFilePath,
      'mission_task_id': missionTaskId,
      'capture_token': captureToken,
      'caption': caption,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  MediaModel copyWith({
    int? id,
    int? mosqueId,
    MediaTypeEnum? type,
    String? filePath,
    String? originalFilePath,
    int? missionTaskId,
    String? captureToken,
    String? caption,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return MediaModel(
      id: id ?? this.id,
      mosqueId: mosqueId ?? this.mosqueId,
      type: type ?? this.type,
      filePath: filePath ?? this.filePath,
      originalFilePath: originalFilePath ?? this.originalFilePath,
      missionTaskId: missionTaskId ?? this.missionTaskId,
      captureToken: captureToken ?? this.captureToken,
      caption: caption ?? this.caption,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
