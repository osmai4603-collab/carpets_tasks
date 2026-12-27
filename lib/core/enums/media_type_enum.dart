import 'package:carpets_tasks/l10n/app_localizations.dart';
import 'app_enum.dart';

sealed class MediaTypeEnum extends AppEnum {
  static const image = ImageMediaType._();
  static const video = VideoMediaType._();

  const MediaTypeEnum();

  static List<MediaTypeEnum> get values => [image, video];

  static MediaTypeEnum of(String name) {
    return values.firstWhere(
      (e) => e.name == name,
      orElse: () => throw ArgumentError('Unknown MediaTypeEnum: $name'),
    );
  }
}

final class ImageMediaType extends MediaTypeEnum {
  const ImageMediaType._();

  @override
  String get name => 'image';

  @override
  int get index => 0;

  @override
  String displayName(AppLocalizations localization) =>
      localization.mediaTypeImage;
}

final class VideoMediaType extends MediaTypeEnum {
  const VideoMediaType._();

  @override
  String get name => 'video';

  @override
  int get index => 1;

  @override
  String displayName(AppLocalizations localization) =>
      localization.mediaTypeVideo;
}
