import 'package:equatable/equatable.dart';
import '../../../../core/enums/media_type_enum.dart';

class MediaEntity extends Equatable {
  final int id;
  final int mosqueId;
  final MediaTypeEnum type;
  final String filePath;
  final String? originalFilePath;
  final int? missionTaskId;
  final String? captureToken;
  final String caption;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  const MediaEntity({
    required this.id,
    required this.mosqueId,
    required this.type,
    required this.filePath,
    this.originalFilePath,
    this.missionTaskId,
    this.captureToken,
    required this.caption,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
  });

  @override
  List<Object?> get props => [
        id,
        mosqueId,
        type,
        filePath,
        originalFilePath,
        missionTaskId,
        captureToken,
        caption,
        createdAt,
        updatedAt,
        isDeleted,
      ];
}
