import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Menulis & membagikan file backup/ekspor lewat share sheet sistem.
class BackupFileService {
  const BackupFileService._();

  static Future<File> writeTemp(String content, String filename) async {
    final Directory dir = await getTemporaryDirectory();
    final File file = File(p.join(dir.path, filename));
    return file.writeAsString(content, flush: true);
  }

  /// Membuka pemilih file dan mengembalikan isi JSON, atau null jika batal.
  static Future<String?> pickJsonText() async {
    final PlatformFile? picked = await FilePicker.pickFile(
      dialogTitle: 'Pilih file backup Monseeva',
      type: FileType.custom,
      allowedExtensions: <String>['json'],
    );
    if (picked == null) return null;

    final Uint8List bytes = await picked.readAsBytes();
    return utf8.decode(bytes);
  }

  static Future<ShareResult> shareFile(
    File file, {
    String? subject,
    String? text,
  }) {
    return SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        subject: subject,
        text: text,
      ),
    );
  }
}
