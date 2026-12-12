import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Handles picking, validating, persisting, and deleting user-uploaded
/// category icon images inside local application storage.
class CategoryIconStorageService {
  const CategoryIconStorageService();

  /// Maximum allowed uploaded icon size (5 MB).
  static const int maxIconBytes = 5 * 1024 * 1024;

  static const Set<String> _allowedExtensions = <String>{
    '.png',
    '.jpg',
    '.jpeg',
    '.webp',
  };

  /// Opens a platform file picker for PNG/JPG/WebP images, validates the file,
  /// copies it into `<appDocsDir>/category_icons/`, and returns the saved file
  /// path or `null` if the user cancels.
  Future<String?> pickAndSaveCategoryIcon() async {
    final picked = await openFile(
      acceptedTypeGroups: const <XTypeGroup>[
        XTypeGroup(
          label: 'Gambar Ikon',
          extensions: <String>['png', 'jpg', 'jpeg', 'webp'],
          mimeTypes: <String>['image/png', 'image/jpeg', 'image/webp'],
        ),
      ],
    );

    if (picked == null) {
      return null;
    }

    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) {
      throw const FormatException('Berkas gambar kosong atau rusak.');
    }
    if (bytes.length > maxIconBytes) {
      throw const FormatException('Ukuran gambar maksimal 5 MB.');
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final iconsDir = Directory(p.join(docsDir.path, 'category_icons'));
    if (!iconsDir.existsSync()) {
      iconsDir.createSync(recursive: true);
    }

    final sourceName = picked.name.isNotEmpty ? picked.name : picked.path;
    final rawExt = p.extension(sourceName).toLowerCase();
    final ext = _allowedExtensions.contains(rawExt) ? rawExt : '.png';

    final targetPath = p.join(
      iconsDir.path,
      'cat_${DateTime.now().microsecondsSinceEpoch}$ext',
    );
    File(targetPath).writeAsBytesSync(bytes, flush: true);
    return targetPath;
  }

  /// Deletes a previously saved custom icon file when inside `category_icons`.
  Future<void> deleteIconFile(String? path) async {
    final trimmed = path?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return;
    }
    try {
      final normalized = p.normalize(trimmed);
      final parentName = p.basename(p.dirname(normalized));
      if (parentName != 'category_icons') {
        return;
      }
      final file = File(normalized);
      if (file.existsSync()) {
        file.deleteSync();
      }
    } catch (_) {
      // Ignore file cleanup failures cleanly.
    }
  }
}
