import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/enums/media_type_enum.dart';

enum MediaCaptureSource {
  camera(ImageSource.camera),
  gallery(ImageSource.gallery);

  const MediaCaptureSource(this.imageSource);

  final ImageSource imageSource;
}

class MediaCaptureRequest {
  final int mosqueId;
  final String mosqueName;
  final int missionTaskId;
  final int taskNumber;
  final MediaTypeEnum type;
  final String caption;
  final String watermark;
  final String captureToken;

  const MediaCaptureRequest({
    required this.mosqueId,
    required this.mosqueName,
    required this.missionTaskId,
    required this.taskNumber,
    required this.type,
    required this.caption,
    required this.watermark,
    required this.captureToken,
  });

  Map<String, Object> toJson() => {
    'mosqueId': mosqueId,
    'mosqueName': mosqueName,
    'missionTaskId': missionTaskId,
    'taskNumber': taskNumber,
    'type': type.name,
    'caption': caption,
    'watermark': watermark,
    'captureToken': captureToken,
  };

  factory MediaCaptureRequest.fromJson(Map<String, dynamic> json) {
    return MediaCaptureRequest(
      mosqueId: json['mosqueId'] as int,
      mosqueName: json['mosqueName'] as String,
      missionTaskId: json['missionTaskId'] as int,
      taskNumber: json['taskNumber'] as int,
      type: MediaTypeEnum.of(json['type'] as String),
      caption: json['caption'] as String,
      watermark: json['watermark'] as String,
      captureToken: json['captureToken'] as String,
    );
  }
}

class CapturedMedia {
  final XFile file;
  final MediaCaptureRequest request;

  const CapturedMedia({required this.file, required this.request});
}

class MediaCaptureService {
  static const String _pendingCaptureKey = 'pending_media_capture';

  final ImagePicker _imagePicker;
  final Future<SharedPreferences> Function() _preferencesProvider;

  MediaCaptureService({
    required ImagePicker imagePicker,
    Future<SharedPreferences> Function()? preferencesProvider,
  }) : _imagePicker = imagePicker,
       _preferencesProvider =
           preferencesProvider ?? SharedPreferences.getInstance;

  Future<CapturedMedia?> pickMedia({
    required MediaCaptureRequest request,
    required MediaCaptureSource source,
  }) async {
    final preferences = await _preferencesProvider();
    final saved = await preferences.setString(
      _pendingCaptureKey,
      jsonEncode(request.toJson()),
    );
    if (!saved) {
      throw StateError('Could not persist pending media capture details');
    }

    try {
      final file = switch (request.type) {
        ImageMediaType() => await _imagePicker.pickImage(
          source: source.imageSource,
        ),
        VideoMediaType() => await _imagePicker.pickVideo(
          source: source.imageSource,
        ),
      };
      if (file == null) {
        await clearPendingCapture();
        return null;
      }
      return CapturedMedia(file: file, request: request);
    } catch (_) {
      await clearPendingCapture();
      rethrow;
    }
  }

  Future<CapturedMedia?> retrieveLostMedia() async {
    final response = await _imagePicker.retrieveLostData();
    if (response.exception != null) {
      await clearPendingCapture();
      throw response.exception!;
    }

    final files = response.files;
    final file = files != null && files.isNotEmpty
        ? files.first
        : response.file;
    if (file == null) {
      await clearPendingCapture();
      return null;
    }

    final preferences = await _preferencesProvider();
    final serializedRequest = preferences.getString(_pendingCaptureKey);
    if (serializedRequest == null) {
      throw StateError(
        'A recovered media file has no saved mosque and task details',
      );
    }

    final MediaCaptureRequest request;
    try {
      request = MediaCaptureRequest.fromJson(
        jsonDecode(serializedRequest) as Map<String, dynamic>,
      );
    } catch (error, stackTrace) {
      await clearPendingCapture();
      Error.throwWithStackTrace(
        StateError('Saved media capture details could not be restored: $error'),
        stackTrace,
      );
    }
    return CapturedMedia(file: file, request: request);
  }

  Future<void> clearPendingCapture() async {
    final preferences = await _preferencesProvider();
    await preferences.remove(_pendingCaptureKey);
  }
}
