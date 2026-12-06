import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:mounjaro/data/repositories/mounjaro_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class BackupService {
  BackupService({MounjaroRepository? repository})
      : _repo = repository ?? MounjaroRepository.instance;

  static final BackupService instance = BackupService();

  final MounjaroRepository _repo;

  /// Tüm lokal veriyi JSON dosyası olarak dışa aktarır ve iOS Paylaş menüsünü açar.
  Future<void> exportAndShareBackup() async {
    final map = await _repo.exportAllToJson();
    final jsonString = const JsonEncoder.withIndent('  ').convert(map);

    final tempDir = await getTemporaryDirectory();
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final filePath = p.join(tempDir.path, 'mounjaro_yedek_$stamp.json');
    final file = File(filePath);
    await file.writeAsString(jsonString, encoding: utf8);

    await Share.shareXFiles(
      [XFile(filePath, mimeType: 'application/json')],
      subject: 'Mounjaro Takip Yedek ($stamp)',
      text: 'Mounjaro Takip uygulamasının lokal veri yedeği.',
    );
  }

  /// Kullanıcının seçtiği JSON yedek dosyasından tüm verileri geri yükler.
  /// Geri yükleme yapılırsa `true`, iptal edilirse `false` döndürür.
  Future<bool> pickAndRestoreBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return false;

    final picked = result.files.single;
    String content;
    if (picked.bytes != null) {
      content = utf8.decode(picked.bytes!);
    } else if (picked.path != null) {
      content = await File(picked.path!).readAsString(encoding: utf8);
    } else {
      throw const FormatException('Seçilen dosya okunamadı.');
    }

    final decoded = jsonDecode(content);
    if (decoded is! Map<String, dynamic> ||
        !decoded.containsKey('schemaVersion')) {
      throw const FormatException('Geçerli bir Mounjaro yedek dosyası değil.');
    }

    await _repo.importAllFromJson(decoded, replaceExisting: true);
    return true;
  }
}
