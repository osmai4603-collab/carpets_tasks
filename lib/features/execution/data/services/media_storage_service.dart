import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/enums/media_type_enum.dart';
import '../../domain/entities/media_entity.dart';

class InsufficientMediaStorageException implements Exception {
  final int availableBytes;
  final int requiredBytes;

  const InsufficientMediaStorageException({
    required this.availableBytes,
    required this.requiredBytes,
  });

  @override
  String toString() =>
      'Insufficient storage: $availableBytes bytes available, '
      '$requiredBytes bytes required.';
}

class StoredMediaFiles {
  final String filePath;
  final String originalFilePath;

  const StoredMediaFiles({
    required this.filePath,
    required this.originalFilePath,
  });
}

class StagedMediaDeletion {
  final List<({File source, File staged})> files;

  const StagedMediaDeletion._(this.files);
}

class MediaStorageService {
  static const MethodChannel _storageChannel = MethodChannel(
    'com.osm.carpets_tasks/media_storage',
  );

  final Future<Directory> Function() _mediaDirectoryProvider;
  final Future<int?> Function() _availableBytesProvider;
  final Future<Uint8List> Function(Uint8List, String) _watermarkRenderer;
  final Random _random;

  MediaStorageService({
    Future<Directory> Function()? mediaDirectoryProvider,
    Future<int?> Function()? availableBytesProvider,
    Future<Uint8List> Function(Uint8List, String)? watermarkRenderer,
    Random? random,
  }) : _mediaDirectoryProvider =
           mediaDirectoryProvider ?? _defaultMediaDirectory,
       _availableBytesProvider =
           availableBytesProvider ?? _defaultAvailableBytes,
       _watermarkRenderer = watermarkRenderer ?? _renderWatermark,
       _random = random ?? Random.secure();

  String createCaptureToken() {
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
    final suffix = _random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0');
    return '${timestamp}_$suffix';
  }

  Future<StoredMediaFiles> savePickedFile({
    required XFile pickedFile,
    required MediaTypeEnum type,
    required String captureToken,
    required String watermark,
  }) async {
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(captureToken)) {
      throw ArgumentError.value(captureToken, 'captureToken');
    }

    final source = File(pickedFile.path);
    if (!await source.exists()) {
      throw FileSystemException(
        'Picked media file does not exist',
        source.path,
      );
    }
    final sourceLength = await source.length();
    if (sourceLength == 0) {
      throw FileSystemException('Picked media file is empty', source.path);
    }

    Uint8List? watermarkedBytes;
    if (type == MediaTypeEnum.image) {
      watermarkedBytes = await _watermarkRenderer(
        await source.readAsBytes(),
        watermark,
      );
    }

    final requiredBytes = sourceLength + (watermarkedBytes?.length ?? 0);
    final directory = await _mediaDirectoryProvider();
    await directory.create(recursive: true);
    final availableBytes = await _availableBytesProvider();
    if (availableBytes != null && availableBytes < requiredBytes) {
      throw InsufficientMediaStorageException(
        availableBytes: availableBytes,
        requiredBytes: requiredBytes,
      );
    }

    final extension = _safeExtension(source.path);
    final original = File(
      p.join(directory.path, 'original_$captureToken$extension'),
    );
    final stagedOriginal = File('${original.path}.partial');
    final derivative = type == MediaTypeEnum.image
        ? File(p.join(directory.path, 'watermarked_$captureToken.png'))
        : original;
    final stagedDerivative = type == MediaTypeEnum.image
        ? File('${derivative.path}.partial')
        : original;
    if (await original.exists() ||
        await stagedOriginal.exists() ||
        (watermarkedBytes != null &&
            (await derivative.exists() || await stagedDerivative.exists()))) {
      throw FileSystemException(
        'A media file already exists for this capture token',
        original.path,
      );
    }
    final createdFiles = <File>[];

    try {
      createdFiles.add(stagedOriginal);
      await source.copy(stagedOriginal.path);
      if (watermarkedBytes != null) {
        createdFiles.add(stagedDerivative);
        await stagedDerivative.writeAsBytes(watermarkedBytes, flush: true);
      }

      await stagedOriginal.rename(original.path);
      createdFiles
        ..remove(stagedOriginal)
        ..add(original);
      if (watermarkedBytes != null) {
        await stagedDerivative.rename(derivative.path);
        createdFiles
          ..remove(stagedDerivative)
          ..add(derivative);
      }

      return StoredMediaFiles(
        filePath: derivative.path,
        originalFilePath: original.path,
      );
    } catch (error, stackTrace) {
      final cleanupErrors = <Object>[];
      for (final file in createdFiles.reversed) {
        try {
          if (await file.exists()) {
            await file.delete();
          }
        } catch (cleanupError) {
          cleanupErrors.add(cleanupError);
        }
      }
      if (cleanupErrors.isNotEmpty) {
        Error.throwWithStackTrace(
          FileSystemException(
            'Saving media failed ($error); temporary-file cleanup failed '
            '(${cleanupErrors.join('; ')}). The picked source was preserved.',
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> deleteFiles(MediaEntity media) async {
    for (final file in await _ownedFiles(media)) {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<StagedMediaDeletion> stageFilesForDeletion(MediaEntity media) async {
    final stagedFiles = <({File source, File staged})>[];
    try {
      for (final source in await _ownedFiles(media)) {
        if (!await source.exists()) continue;

        final staged = File(
          '${source.path}.deleting_${_random.nextInt(1 << 32).toRadixString(16)}',
        );
        if (await staged.exists()) {
          throw FileSystemException(
            'A temporary media deletion file already exists',
            staged.path,
          );
        }
        await source.rename(staged.path);
        stagedFiles.add((source: source, staged: staged));
      }
      return StagedMediaDeletion._(stagedFiles);
    } catch (error, stackTrace) {
      final rollbackErrors = await _restoreStagedFiles(stagedFiles);
      if (rollbackErrors.isNotEmpty) {
        Error.throwWithStackTrace(
          FileSystemException(
            'Media deletion staging failed ($error); restoration failed '
            '(${rollbackErrors.join('; ')}).',
          ),
          stackTrace,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> restoreStagedDeletion(StagedMediaDeletion deletion) async {
    final errors = await _restoreStagedFiles(deletion.files);
    if (errors.isNotEmpty) {
      throw FileSystemException(
        'Could not restore media files after database deletion failed: '
        '${errors.join('; ')}.',
      );
    }
  }

  Future<void> finalizeStagedDeletion(StagedMediaDeletion deletion) async {
    final errors = <Object>[];
    for (final entry in deletion.files) {
      try {
        if (await entry.staged.exists()) {
          await entry.staged.delete();
        }
      } catch (error) {
        errors.add(error);
      }
    }
    if (errors.isNotEmpty) {
      throw FileSystemException(
        'The media record was deleted, but file cleanup failed: '
        '${errors.join('; ')}.',
      );
    }
  }

  Future<List<Object>> _restoreStagedFiles(
    List<({File source, File staged})> stagedFiles,
  ) async {
    final errors = <Object>[];
    for (final entry in stagedFiles.reversed) {
      try {
        if (await entry.staged.exists()) {
          if (await entry.source.exists()) {
            throw FileSystemException(
              'Cannot restore media because the original path is occupied',
              entry.source.path,
            );
          }
          await entry.staged.rename(entry.source.path);
        }
      } catch (error) {
        errors.add(error);
      }
    }
    return errors;
  }

  Future<List<File>> _ownedFiles(MediaEntity media) async {
    final directory = await _mediaDirectoryProvider();
    final rootPath = p.normalize(p.absolute(directory.path));
    final paths = <String>{media.filePath};
    if (media.originalFilePath != null) {
      paths.add(media.originalFilePath!);
    }

    return [
      for (final path in paths)
        if (Uri.tryParse(path)?.hasScheme != true &&
            p.isWithin(rootPath, p.normalize(p.absolute(path))))
          File(p.normalize(p.absolute(path))),
    ];
  }

  static Future<Directory> _defaultMediaDirectory() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    return Directory(p.join(documentsDirectory.path, 'media'));
  }

  static Future<int?> _defaultAvailableBytes() async {
    if (!Platform.isAndroid) {
      return null;
    }
    final availableBytes = await _storageChannel.invokeMethod<int>(
      'getAvailableBytes',
    );
    if (availableBytes == null || availableBytes < 0) {
      throw StateError('Android did not provide a valid free-storage value');
    }
    return availableBytes;
  }

  static String _safeExtension(String filePath) {
    final extension = p.extension(filePath).toLowerCase();
    if (RegExp(r'^\.[a-z0-9]{1,10}$').hasMatch(extension)) {
      return extension;
    }
    return '.bin';
  }

  static Future<Uint8List> _renderWatermark(
    Uint8List sourceBytes,
    String watermark,
  ) async {
    final codec = await ui.instantiateImageCodec(sourceBytes);
    try {
      final frame = await codec.getNextFrame();
      final sourceImage = frame.image;
      try {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        canvas.drawImage(sourceImage, ui.Offset.zero, ui.Paint());

        final textPainter =
            TextPainter(
              text: TextSpan(
                text: watermark,
                style: const TextStyle(
                  color: ui.Color(0xFFFFFFFF),
                  fontSize: 18,
                  fontWeight: ui.FontWeight.w600,
                ),
              ),
              textDirection: ui.TextDirection.rtl,
              textAlign: ui.TextAlign.right,
              maxLines: 1,
              ellipsis: '…',
            )..layout(
              maxWidth: (sourceImage.width - 32)
                  .clamp(1, double.infinity)
                  .toDouble(),
            );

        final top = sourceImage.height - textPainter.height - 28;
        canvas.drawRect(
          ui.Rect.fromLTWH(
            0,
            top,
            sourceImage.width.toDouble(),
            textPainter.height + 28,
          ),
          ui.Paint()..color = const ui.Color(0xAA000000),
        );
        textPainter.paint(
          canvas,
          ui.Offset(sourceImage.width - textPainter.width - 16, top + 14),
        );

        final picture = recorder.endRecording();
        try {
          final outputImage = await picture.toImage(
            sourceImage.width,
            sourceImage.height,
          );
          try {
            final pngBytes = await outputImage.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (pngBytes == null) {
              throw StateError('Could not encode the watermarked image');
            }
            return pngBytes.buffer.asUint8List();
          } finally {
            outputImage.dispose();
          }
        } finally {
          picture.dispose();
        }
      } finally {
        sourceImage.dispose();
      }
    } finally {
      codec.dispose();
    }
  }
}
