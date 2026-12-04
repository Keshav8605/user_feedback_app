import 'dart:convert';
import 'dart:io';

import 'package:media_store_plus/media_store_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../errors/failures.dart';
import '../utils/app_logger.dart';

/// Result returned after saving a file into scoped/public storage.
class StoredFileResult {
  /// Creates a [StoredFileResult].
  const StoredFileResult({
    required this.filePath,
    this.relativePath,
    this.savedFileName,
    this.contentUri,
  });

  /// Display or local file path.
  final String filePath;

  /// Human-readable relative path inside Downloads (e.g. `Download/FeedbackApp/media/<name>`).
  final String? relativePath;

  /// Final display file name returned after any collision rename.
  final String? savedFileName;

  /// Android MediaStore content URI when saved via MediaStore.
  final String? contentUri;
}

/// Abstract service for persisting media and CSV exports into Downloads.
abstract interface class MediaStorageService {
  /// Saves a media [sourceFile] under `Downloads/FeedbackApp/media/`.
  Future<StoredFileResult> saveMedia({
    required File sourceFile,
    required String fileName,
    required String mimeType,
  });

  /// Saves a CSV [content] string under `Downloads/FeedbackApp/`.
  Future<StoredFileResult> saveCsv({
    required String content,
    required String fileName,
  });

  /// Deletes a previously saved media file during rollback on failure.
  Future<void> deleteSavedMedia({required String fileName, String? filePath});
}

/// Android MediaStore + iOS fallback implementation of [MediaStorageService].
class MediaStoreStorageService implements MediaStorageService {
  /// Creates a [MediaStoreStorageService].
  MediaStoreStorageService({MediaStore? mediaStore})
    : _mediaStore = mediaStore ?? MediaStore();

  final MediaStore _mediaStore;
  bool _initialized = false;

  static const String _appFolder = 'FeedbackApp';

  Future<void> _ensureInitialized() async {
    if (_initialized || !Platform.isAndroid) return;
    MediaStore.appFolder = _appFolder;
    await MediaStore.ensureInitialized();
    _initialized = true;
  }

  Future<void> _ensureLegacyStoragePermissionIfNeeded() async {
    if (!Platform.isAndroid) return;
    final sdkInt = await _mediaStore.getPlatformSDKInt();
    if (sdkInt <= 29) {
      final status = await Permission.storage.status;
      if (!status.isGranted) {
        final requested = await Permission.storage.request();
        if (!requested.isGranted) {
          throw PermissionFailure(
            'Storage permission is required to save files to Downloads.',
            isPermanentlyDenied: requested.isPermanentlyDenied,
          );
        }
      }
    }
  }

  @override
  Future<StoredFileResult> saveMedia({
    required File sourceFile,
    required String fileName,
    required String mimeType,
  }) async {
    if (!sourceFile.existsSync()) {
      throw const StorageFailure('Source media file does not exist.');
    }

    final uniqueName = _deduplicateName(fileName);
    if (!Platform.isAndroid) {
      return _saveToFallbackDir(
        bytes: await sourceFile.readAsBytes(),
        subFolder: p.join(_appFolder, 'media'),
        fileName: uniqueName,
      );
    }

    await _ensureInitialized();
    await _ensureLegacyStoragePermissionIfNeeded();

    final tempDir = await getTemporaryDirectory();
    final stagedFile = File(p.join(tempDir.path, uniqueName));
    await sourceFile.copy(stagedFile.path);

    try {
      final saveInfo = await _mediaStore.saveFile(
        tempFilePath: stagedFile.path,
        dirType: DirType.download,
        dirName: DirName.download,
        relativePath: p.join(_appFolder, 'media'),
      );
      if (saveInfo == null) {
        throw const StorageFailure('MediaStore failed to save media file.');
      }
      final relPath = 'Download/$_appFolder/media/${saveInfo.name}';
      return StoredFileResult(
        filePath: relPath,
        relativePath: relPath,
        savedFileName: saveInfo.name,
        contentUri: saveInfo.uri.toString(),
      );
    } catch (e, st) {
      if (e is Failure) rethrow;
      appLogger.e('MediaStore saveMedia error', error: e, stackTrace: st);
      throw StorageFailure('Failed to save media to Downloads: $e');
    } finally {
      if (stagedFile.existsSync()) {
        await stagedFile.delete();
      }
    }
  }

  @override
  Future<StoredFileResult> saveCsv({
    required String content,
    required String fileName,
  }) async {
    final uniqueName = _deduplicateName(fileName);
    final bytes = utf8.encode(content);

    if (!Platform.isAndroid) {
      return _saveToFallbackDir(
        bytes: bytes,
        subFolder: _appFolder,
        fileName: uniqueName,
      );
    }

    await _ensureInitialized();
    await _ensureLegacyStoragePermissionIfNeeded();

    final tempDir = await getTemporaryDirectory();
    final stagedFile = File(p.join(tempDir.path, uniqueName));
    await stagedFile.writeAsBytes(bytes, flush: true);

    try {
      final saveInfo = await _mediaStore.saveFile(
        tempFilePath: stagedFile.path,
        dirType: DirType.download,
        dirName: DirName.download,
        relativePath: _appFolder,
      );
      if (saveInfo == null) {
        throw const StorageFailure('MediaStore failed to save CSV export.');
      }
      final relPath = 'Download/$_appFolder/${saveInfo.name}';
      return StoredFileResult(
        filePath: relPath,
        relativePath: relPath,
        savedFileName: saveInfo.name,
        contentUri: saveInfo.uri.toString(),
      );
    } catch (e, st) {
      if (e is Failure) rethrow;
      appLogger.e('MediaStore saveCsv error', error: e, stackTrace: st);
      throw StorageFailure('Failed to save CSV to Downloads: $e');
    } finally {
      if (stagedFile.existsSync()) {
        await stagedFile.delete();
      }
    }
  }

  @override
  Future<void> deleteSavedMedia({
    required String fileName,
    String? filePath,
  }) async {
    try {
      if (!Platform.isAndroid) {
        if (filePath != null && File(filePath).existsSync()) {
          await File(filePath).delete();
        }
        return;
      }
      await _ensureInitialized();
      await _mediaStore.deleteFile(
        fileName: fileName,
        dirType: DirType.download,
        dirName: DirName.download,
        relativePath: p.join(_appFolder, 'media'),
      );
    } catch (e) {
      appLogger.w('Best-effort rollback delete failed for $fileName: $e');
    }
  }

  Future<StoredFileResult> _saveToFallbackDir({
    required List<int> bytes,
    required String subFolder,
    required String fileName,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final targetDir = Directory(p.join(docsDir.path, subFolder));
    if (!targetDir.existsSync()) {
      await targetDir.create(recursive: true);
    }
    var targetFile = File(p.join(targetDir.path, fileName));
    if (targetFile.existsSync()) {
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final base = p.basenameWithoutExtension(fileName);
      final ext = p.extension(fileName);
      targetFile = File(p.join(targetDir.path, '${base}_$stamp$ext'));
    }
    await targetFile.writeAsBytes(bytes, flush: true);
    final actualName = p.basename(targetFile.path);
    final normalizedSubFolder = subFolder.replaceAll(r'\', '/');
    return StoredFileResult(
      filePath: targetFile.path,
      relativePath: 'Download/$normalizedSubFolder/$actualName',
      savedFileName: actualName,
    );
  }

  String _deduplicateName(String fileName) {
    final clean = fileName.replaceAll(RegExp(r'[^\w.\-]'), '_');
    return clean.isEmpty
        ? 'file_${DateTime.now().millisecondsSinceEpoch}'
        : clean;
  }
}
