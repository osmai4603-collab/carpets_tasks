import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../../core/database/sqlite_service.dart';
import 'backup_local_data_source.dart';

class BackupLocalDataSourceImpl implements BackupLocalDataSource {
  static const _archiveFormat = 'carpets_tasks_backup';
  static const _archiveVersion = 1;
  static const _databaseArchivePath = 'database/carpets_tasks.db';
  static const _manifestPath = 'manifest.json';
  static const _mediaFields = {'file_path', 'original_file_path'};

  final SqliteService _sqliteService;

  BackupLocalDataSourceImpl(this._sqliteService);

  @override
  Future<String> backupDatabase({required String password}) async {
    _validatePassword(password);
    final documents = await getApplicationDocumentsDirectory();
    final archivePath = p.join(
      documents.path,
      'carpets_backup_${_timestamp()}_${DateTime.now().microsecondsSinceEpoch}.zip',
    );
    await _createEncryptedArchive(archivePath, password);
    return archivePath;
  }

  @override
  Future<void> restoreDatabase(String filePath, {String? password}) async {
    final archiveFile = File(filePath);
    if (!await archiveFile.exists()) {
      throw FileSystemException('Backup file not found', filePath);
    }

    if (p.extension(filePath).toLowerCase() != '.zip') {
      await _restoreLegacyDatabase(filePath);
      return;
    }

    if (password == null) {
      throw const FormatException('A password is required for this archive.');
    }
    _validatePassword(password);

    final documents = await getApplicationDocumentsDirectory();
    final databasePath = await _sqliteService.getDatabasePath();
    final stageRoot = Directory(
      p.join(
        p.dirname(databasePath),
        'restore_stage_${DateTime.now().microsecondsSinceEpoch}',
      ),
    );
    await stageRoot.create(recursive: true);

    Directory? mediaRollback;
    var newMediaInstalled = false;
    try {
      final decoded = await _decodeArchive(archiveFile, password);
      final archiveEntries = _archiveEntries(decoded);
      final manifest = _readManifest(archiveEntries);
      final stagedDatabase = File(p.join(stageRoot.path, 'carpets_tasks.db'));
      final stagedMedia = Directory(p.join(stageRoot.path, 'media'));
      await stagedMedia.create(recursive: true);

      final databaseBytes = _verifiedEntryBytes(
        archiveEntries,
        _databaseArchivePath,
        manifest['database'],
      );
      await stagedDatabase.writeAsBytes(databaseBytes, flush: true);
      await _sqliteService.validateDatabaseFile(stagedDatabase.path);

      final mediaRecords = _readMediaRecords(manifest['media']);
      final mediaReferences = _readMediaReferences(
        manifest['mediaReferences'],
        mediaRecords,
      );
      final expectedFiles = {
        _manifestPath,
        _databaseArchivePath,
        ...mediaRecords.keys,
      };
      if (archiveEntries.keys.toSet().difference(expectedFiles).isNotEmpty ||
          expectedFiles.difference(archiveEntries.keys.toSet()).isNotEmpty) {
        throw const FormatException(
          'Backup archive contents do not match its manifest.',
        );
      }

      for (final record in mediaRecords.values) {
        final bytes = _verifiedEntryBytes(
          archiveEntries,
          record.archivePath,
          record.raw,
        );
        final target = File(
          p.join(stagedMedia.path, p.basename(record.archivePath)),
        );
        await target.writeAsBytes(bytes, flush: true);
      }

      await _rewriteMediaPaths(
        stagedDatabase.path,
        mediaReferences,
        documents.path,
      );
      await _sqliteService.validateDatabaseFile(stagedDatabase.path);

      // Keep a complete, encrypted recovery copy before replacing active data.
      await _createEncryptedArchive(
        p.join(
          documents.path,
          'carpets_safety_${_timestamp()}_${DateTime.now().microsecondsSinceEpoch}.zip',
        ),
        password,
      );

      final activeMedia = Directory(p.join(documents.path, 'media'));
      if (await activeMedia.exists()) {
        mediaRollback = Directory(
          '${activeMedia.path}.rollback_${DateTime.now().microsecondsSinceEpoch}',
        );
        await activeMedia.rename(mediaRollback.path);
      }

      try {
        await stagedMedia.rename(activeMedia.path);
        newMediaInstalled = true;
        await _sqliteService.replaceDatabaseAtomically(
          stagedDatabase.path,
          verifyReplacement: (database) async {
            for (final reference in mediaReferences) {
              final row = database.select(
                'SELECT ${reference.field} FROM media WHERE id = ?',
                [reference.mediaId],
              );
              if (row.isEmpty || row.single[reference.field] == null) {
                throw StateError(
                  'Restored media reference ${reference.mediaId} is missing.',
                );
              }
              final restoredFile = File(row.single[reference.field] as String);
              if (!await restoredFile.exists()) {
                throw StateError(
                  'Restored media file is missing: ${restoredFile.path}',
                );
              }
            }
          },
        );
      } catch (error) {
        try {
          if (newMediaInstalled && await activeMedia.exists()) {
            await activeMedia.delete(recursive: true);
          }
          if (mediaRollback != null && await mediaRollback.exists()) {
            await mediaRollback.rename(activeMedia.path);
          }
        } catch (rollbackError) {
          throw StateError(
            'Restore failed ($error); media rollback failed ($rollbackError). '
            'The previous media remains at ${mediaRollback?.path}.',
          );
        }
        rethrow;
      }

      if (mediaRollback != null && await mediaRollback.exists()) {
        try {
          await mediaRollback.delete(recursive: true);
        } catch (_) {
          // The restore succeeded; retaining the old media is safer than
          // turning a cleanup problem into a failed restore result.
        }
      }
    } finally {
      if (await stageRoot.exists()) {
        try {
          await stageRoot.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  Future<void> _restoreLegacyDatabase(String filePath) async {
    await _sqliteService.validateDatabaseFile(filePath);
    final documents = await getApplicationDocumentsDirectory();
    final safetyPath = p.join(
      documents.path,
      'carpets_safety_${_timestamp()}_${DateTime.now().microsecondsSinceEpoch}.db',
    );
    final currentDatabase = await _sqliteService.database;
    await _writeDatabaseSnapshot(currentDatabase, safetyPath);
    await _sqliteService.replaceDatabaseAtomically(filePath);
  }

  Future<void> _createEncryptedArchive(
    String archivePath,
    String password,
  ) async {
    final database = await _sqliteService.database;
    final temporaryDirectory = await getTemporaryDirectory();
    final stage = Directory(
      p.join(
        temporaryDirectory.path,
        'backup_stage_${DateTime.now().microsecondsSinceEpoch}',
      ),
    );
    await stage.create(recursive: true);
    final stagedDatabase = File(p.join(stage.path, 'carpets_tasks.db'));
    final archiveMedia = <_StagedMediaRecord>[];
    final mediaReferences = <Map<String, Object?>>[];

    try {
      await _writeDatabaseSnapshot(database, stagedDatabase.path);
      final snapshot = sqlite3.open(
        stagedDatabase.path,
        mode: OpenMode.readOnly,
      );
      final sqliteVersion = snapshot.userVersion;
      try {
        await _stageMedia(
          snapshot,
          documentsPath: p.dirname(await _sqliteService.getDatabasePath()),
          stage: stage,
          archiveMedia: archiveMedia,
          references: mediaReferences,
        );
      } finally {
        snapshot.close();
      }

      final databaseHash = await _sha256File(stagedDatabase);
      final manifest = <String, Object?>{
        'format': _archiveFormat,
        'version': _archiveVersion,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
        'database': {
          'path': _databaseArchivePath,
          'sha256': databaseHash,
          'size': await stagedDatabase.length(),
          'sqliteVersion': sqliteVersion,
        },
        'media': [
          for (final record in archiveMedia)
            {
              'path': record.archivePath,
              'sha256': record.sha256,
              'size': record.size,
            },
        ],
        'mediaReferences': mediaReferences,
      };
      final manifestFile = File(p.join(stage.path, 'manifest.json'));
      await manifestFile.writeAsString(jsonEncode(manifest), flush: true);

      final output = File(archivePath);
      if (await output.exists()) {
        throw FileSystemException('Backup output already exists', archivePath);
      }
      final encoder = ZipFileEncoder(password: password);
      var closed = false;
      try {
        encoder.create(archivePath);
        await encoder.addFile(stagedDatabase, _databaseArchivePath);
        for (final record in archiveMedia) {
          await encoder.addFile(record.file, record.archivePath);
        }
        await encoder.addFile(manifestFile, _manifestPath);
        await encoder.close();
        closed = true;
      } finally {
        if (!closed) {
          try {
            await encoder.close();
          } catch (_) {}
        }
      }
      if (!await output.exists() || await output.length() == 0) {
        throw FileSystemException('Backup archive is empty', archivePath);
      }
    } catch (_) {
      final partial = File(archivePath);
      if (await partial.exists()) {
        try {
          await partial.delete();
        } catch (_) {}
      }
      rethrow;
    } finally {
      if (await stage.exists()) {
        try {
          await stage.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  Future<void> _stageMedia(
    Database snapshot, {
    required String documentsPath,
    required Directory stage,
    required List<_StagedMediaRecord> archiveMedia,
    required List<Map<String, Object?>> references,
  }) async {
    final mediaRoot = p.normalize(p.absolute(p.join(documentsPath, 'media')));
    final archivedBySource = <String, _StagedMediaRecord>{};
    final rows = snapshot.select(
      'SELECT id, file_path, original_file_path, is_deleted '
      'FROM media ORDER BY id',
    );

    for (final row in rows) {
      final mediaId = row['id'] as int;
      final isActive = (row['is_deleted'] as int? ?? 0) == 0;
      for (final field in _mediaFields) {
        final rawPath = row[field] as String?;
        if (rawPath == null || rawPath.isEmpty) continue;
        final sourcePath = p.normalize(p.absolute(rawPath));
        if (!p.isWithin(mediaRoot, sourcePath)) {
          throw FileSystemException(
            'Media path is outside the application media folder',
            rawPath,
          );
        }
        final source = File(sourcePath);
        if (await FileSystemEntity.type(sourcePath, followLinks: false) !=
            FileSystemEntityType.file) {
          if (isActive) {
            throw FileSystemException(
              'Required media file is missing',
              sourcePath,
            );
          }
          continue;
        }
        final length = await source.length();
        if (length == 0 && isActive) {
          throw FileSystemException('Required media file is empty', sourcePath);
        }

        var record = archivedBySource[sourcePath];
        if (record == null) {
          final extension = p.extension(sourcePath).toLowerCase();
          final safeExtension =
              RegExp(r'^\.[a-z0-9]{1,10}$').hasMatch(extension)
              ? extension
              : '';
          final archivePath =
              'media/asset_${(archiveMedia.length + 1).toString().padLeft(6, '0')}$safeExtension';
          final stagedFile = File(
            p.join(stage.path, 'media', p.basename(archivePath)),
          );
          await stagedFile.parent.create(recursive: true);
          await source.copy(stagedFile.path);
          record = _StagedMediaRecord(
            archivePath: archivePath,
            file: stagedFile,
            size: await stagedFile.length(),
            sha256: await _sha256File(stagedFile),
          );
          archivedBySource[sourcePath] = record;
          archiveMedia.add(record);
        }
        references.add({
          'mediaId': mediaId,
          'field': field,
          'path': record.archivePath,
        });
      }
    }
  }

  Future<void> _writeDatabaseSnapshot(
    Database source,
    String outputPath,
  ) async {
    final destination = sqlite3.open(outputPath);
    try {
      await source.backup(destination).drain();
    } finally {
      destination.close();
    }
    await _sqliteService.validateDatabaseFile(outputPath);
  }

  Future<Archive> _decodeArchive(File file, String password) async {
    try {
      return ZipDecoder().decodeBytes(
        await file.readAsBytes(),
        password: password,
        verify: true,
      );
    } catch (error) {
      throw FormatException(
        'Invalid archive, damaged data, or wrong password: $error',
      );
    }
  }

  Map<String, ArchiveFile> _archiveEntries(Archive archive) {
    final entries = <String, ArchiveFile>{};
    for (final entry in archive.files) {
      if (!entry.isFile ||
          entry.isSymbolicLink ||
          !_isSafeArchivePath(entry.name)) {
        throw const FormatException('The archive contains an unsafe path.');
      }
      if (entries.containsKey(entry.name)) {
        throw const FormatException('The archive contains duplicate paths.');
      }
      entries[entry.name] = entry;
    }
    return entries;
  }

  Map<String, Object?> _readManifest(Map<String, ArchiveFile> archive) {
    final manifestEntry = archive[_manifestPath];
    if (manifestEntry == null) {
      throw const FormatException('Backup manifest is missing.');
    }
    final decoded = jsonDecode(utf8.decode(_entryBytes(manifestEntry)));
    if (decoded is! Map) {
      throw const FormatException('Backup manifest is invalid.');
    }
    final manifest = Map<String, Object?>.from(decoded);
    if (manifest['format'] != _archiveFormat ||
        manifest['version'] != _archiveVersion) {
      throw const FormatException('Unsupported backup archive version.');
    }
    return manifest;
  }

  List<int> _verifiedEntryBytes(
    Map<String, ArchiveFile> archive,
    String path,
    Object? record,
  ) {
    if (record is! Map) {
      throw const FormatException('Backup manifest entry is invalid.');
    }
    final metadata = Map<String, Object?>.from(record);
    if (metadata['path'] != path ||
        metadata['sha256'] is! String ||
        metadata['size'] is! int) {
      throw const FormatException('Backup manifest entry does not match.');
    }
    final entry = archive[path];
    if (entry == null) {
      throw FormatException('Backup file is missing: $path');
    }
    final bytes = _entryBytes(entry);
    if (bytes.length != metadata['size'] ||
        sha256.convert(bytes).toString() != metadata['sha256']) {
      throw FormatException('Backup file failed its integrity check: $path');
    }
    return bytes;
  }

  Map<String, _ArchiveMediaRecord> _readMediaRecords(Object? value) {
    if (value is! List) {
      throw const FormatException('Backup media manifest is invalid.');
    }
    final records = <String, _ArchiveMediaRecord>{};
    for (final item in value) {
      if (item is! Map) {
        throw const FormatException('Backup media entry is invalid.');
      }
      final record = Map<String, Object?>.from(item);
      final path = record['path'];
      if (path is! String ||
          !path.startsWith('media/') ||
          !_isSafeArchivePath(path) ||
          records.containsKey(path)) {
        throw const FormatException('Backup media path is invalid.');
      }
      records[path] = _ArchiveMediaRecord(path, record);
    }
    return records;
  }

  List<_MediaReference> _readMediaReferences(
    Object? value,
    Map<String, _ArchiveMediaRecord> mediaRecords,
  ) {
    if (value is! List) {
      throw const FormatException('Backup media references are invalid.');
    }
    final references = <_MediaReference>[];
    final seen = <String>{};
    for (final item in value) {
      if (item is! Map) {
        throw const FormatException('Backup media reference is invalid.');
      }
      final record = Map<String, Object?>.from(item);
      final mediaId = record['mediaId'];
      final field = record['field'];
      final archivePath = record['path'];
      if (mediaId is! int ||
          field is! String ||
          !_mediaFields.contains(field) ||
          archivePath is! String ||
          !mediaRecords.containsKey(archivePath) ||
          !seen.add('$mediaId:$field')) {
        throw const FormatException('Backup media reference is invalid.');
      }
      references.add(
        _MediaReference(
          mediaId: mediaId,
          field: field,
          archivePath: archivePath,
        ),
      );
    }
    return references;
  }

  Future<void> _rewriteMediaPaths(
    String stagedDatabasePath,
    List<_MediaReference> references,
    String documentsPath,
  ) async {
    final database = sqlite3.open(stagedDatabasePath);
    try {
      final activeRows = database.select(
        'SELECT id, file_path, original_file_path FROM media WHERE is_deleted = 0',
      );
      final referenceKeys = references
          .map((item) => '${item.mediaId}:${item.field}')
          .toSet();
      for (final row in activeRows) {
        final id = row['id'] as int;
        for (final field in _mediaFields) {
          final value = row[field] as String?;
          if (value != null &&
              value.isNotEmpty &&
              !referenceKeys.contains('$id:$field')) {
            throw const FormatException(
              'An active media record has no file in the backup archive.',
            );
          }
        }
      }

      for (final reference in references) {
        final exists = database.select('SELECT id FROM media WHERE id = ?', [
          reference.mediaId,
        ]);
        if (exists.isEmpty) {
          throw const FormatException(
            'Backup media points to a missing database record.',
          );
        }
        final restoredPath = p.join(
          documentsPath,
          'media',
          p.basename(reference.archivePath),
        );
        database.execute(
          'UPDATE media SET ${reference.field} = ? WHERE id = ?',
          [restoredPath, reference.mediaId],
        );
      }
    } finally {
      database.close();
    }
  }

  bool _isSafeArchivePath(String path) {
    if (path.isEmpty ||
        path.startsWith('/') ||
        path.contains('\\') ||
        path
            .split('/')
            .any((part) => part.isEmpty || part == '.' || part == '..')) {
      return false;
    }
    return path == _manifestPath ||
        path == _databaseArchivePath ||
        path.startsWith('media/');
  }

  List<int> _entryBytes(ArchiveFile file) {
    try {
      return file.content;
    } catch (error) {
      throw FormatException('Backup archive entry could not be read: $error');
    }
  }

  Future<String> _sha256File(File file) async =>
      (await sha256.bind(file.openRead()).first).toString();

  void _validatePassword(String password) {
    if (password.trim().isEmpty || password.length < 12) {
      throw const FormatException(
        'Choose a backup password with at least 12 characters.',
      );
    }
  }

  String _timestamp() {
    final now = DateTime.now();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${now.year}-${twoDigits(now.month)}-${twoDigits(now.day)}_'
        '${twoDigits(now.hour)}-${twoDigits(now.minute)}-${twoDigits(now.second)}';
  }
}

class _StagedMediaRecord {
  final String archivePath;
  final File file;
  final int size;
  final String sha256;

  const _StagedMediaRecord({
    required this.archivePath,
    required this.file,
    required this.size,
    required this.sha256,
  });
}

class _ArchiveMediaRecord {
  final String archivePath;
  final Map<String, Object?> raw;

  const _ArchiveMediaRecord(this.archivePath, this.raw);
}

class _MediaReference {
  final int mediaId;
  final String field;
  final String archivePath;

  const _MediaReference({
    required this.mediaId,
    required this.field,
    required this.archivePath,
  });
}
