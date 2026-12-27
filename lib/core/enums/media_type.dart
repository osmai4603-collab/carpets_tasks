import 'package:carpets_tasks/core/enums/app_enum.dart';
import 'package:carpets_tasks/l10n/app_localizations.dart';

sealed class MediaType extends AppEnum {
  const MediaType();
  static const image = ImageMediaType._();
  static const video = VideoMediaType._();

  static const values = [image, video];

  static MediaType fromName(String name) {
    return values.firstWhere((e) => e.name == name, orElse: () => image);
  }
}

final class ImageMediaType extends MediaType {
  const ImageMediaType._();
  @override
  // TODO: implement index
  int get index => 0;

  @override
  // TODO: implement name
  String get name => 'image';

  @override
  String displayName(AppLocalizations localization) {
    return localization.mediaTypeImage;
  }
}

final class VideoMediaType extends MediaType {
  const VideoMediaType._();
  @override
  // TODO: implement index
  int get index => 1;

  @override
  // TODO: implement name
  String get name => 'video';

  @override
  String displayName(AppLocalizations localization) {
    return localization.mediaTypeVideo;
  }
}
