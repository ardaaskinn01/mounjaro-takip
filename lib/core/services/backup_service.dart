import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/side_effect_log.dart';
import 'package:mounjaro/data/models/user_profile.dart';
import 'package:mounjaro/data/models/weight_log.dart';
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

  /// Doktor kontrolü için okunaklı özet klinik rapor metni oluşturur.
  static String buildClinicalSummaryText({
    required UserProfile? profile,
    required List<WeightLog> weightsDesc,
    required List<InjectionLog> injectionsDesc,
    required List<BodyMeasurementLog> measurementsDesc,
    required List<SideEffectLog> sideEffectsDesc,
  }) {
    final buf = StringBuffer()
      ..writeln('MOUNJARO TAKİP - KLİNİK ÖZET RAPORU')
      ..writeln('Tarih: ${formatDateTr(DateTime.now())}')
      ..writeln('----------------------------------------');

    if (profile != null) {
      final summary = HealthMetrics.computeWeightSummary(
        profile: profile,
        weightsDesc: weightsDesc,
      );
      final bmi = HealthMetrics.computeBmi(
        weightKg: summary.currentKg,
        heightCm: profile.heightCm,
      );
      buf
        ..writeln('Kilo Özeti:')
        ..writeln('• Başlangıç: ${formatDecimal(summary.startingKg)} kg')
        ..writeln('• Güncel: ${formatDecimal(summary.currentKg)} kg')
        ..writeln('• Hedef: ${formatDecimal(summary.targetKg)} kg')
        ..writeln(
          '• Toplam Değişim: ${summary.totalLostKg >= 0 ? '-' : '+'}${formatDecimal(summary.totalLostKg.abs())} kg',
        );
      if (summary.weeklyAvgRateKg != null) {
        buf.writeln(
          '• Haftalık Ortalama Hız: ${summary.weeklyAvgRateKg! <= 0 ? '-' : '+'}${formatDecimal(summary.weeklyAvgRateKg!.abs())} kg/hafta',
        );
      }
      if (bmi != null) {
        buf.writeln(
          '• Güncel VKİ: ${formatDecimal(bmi)} (${HealthMetrics.bmiCategoryTr(bmi)})',
        );
      }
      buf.writeln('');
    }

    final transitions = HealthMetrics.findDoseTransitions(injectionsDesc);
    buf.writeln('Doz Geçişleri (${injectionsDesc.length} toplam enjeksiyon):');
    if (transitions.isEmpty) {
      buf.writeln('• Kayıtlı enjeksiyon yok.');
    } else {
      for (final t in transitions) {
        buf.writeln(
          '• ${formatShortDateTr(t.timestamp)}: ${formatDoseMg(t.doseMg)}',
        );
      }
    }
    buf.writeln('');

    final waistLost = HealthMetrics.computeTotalWaistLostCm(measurementsDesc);
    final hipLost = HealthMetrics.computeTotalHipLostCm(measurementsDesc);
    if (waistLost != null || hipLost != null) {
      buf.writeln('Vücut Ölçü Değişimi:');
      if (waistLost != null) {
        buf.writeln(
          '• Bel: ${waistLost >= 0 ? '-' : '+'}${formatDecimal(waistLost.abs())} cm',
        );
      }
      if (hipLost != null) {
        buf.writeln(
          '• Basen: ${hipLost >= 0 ? '-' : '+'}${formatDecimal(hipLost.abs())} cm',
        );
      }
      buf.writeln('');
    }

    buf.writeln('Yan Etki Özeti (${sideEffectsDesc.length} kayıt):');
    if (sideEffectsDesc.isEmpty) {
      buf.writeln('• Bildirilen yan etki yok.');
    } else {
      final counts = <String, int>{};
      int severitySum = 0;
      for (final se in sideEffectsDesc) {
        severitySum += se.severity;
        for (final s in se.symptoms) {
          counts[s] = (counts[s] ?? 0) + 1;
        }
      }
      final avgSeverity = severitySum / sideEffectsDesc.length;
      buf.writeln(
        '• Ortalama şiddet: ${formatDecimal(avgSeverity)}/5',
      );
      final sorted = counts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      for (final entry in sorted) {
        buf.writeln('• ${entry.key}: ${entry.value} kez');
      }
    }

    return buf.toString();
  }

  Future<void> shareClinicalSummary({
    required UserProfile? profile,
    required List<WeightLog> weightsDesc,
    required List<InjectionLog> injectionsDesc,
    required List<BodyMeasurementLog> measurementsDesc,
    required List<SideEffectLog> sideEffectsDesc,
  }) async {
    final report = buildClinicalSummaryText(
      profile: profile,
      weightsDesc: weightsDesc,
      injectionsDesc: injectionsDesc,
      measurementsDesc: measurementsDesc,
      sideEffectsDesc: sideEffectsDesc,
    );
    await Share.share(
      report,
      subject: 'Mounjaro Takip - Klinik Özet Raporu',
    );
  }
}
