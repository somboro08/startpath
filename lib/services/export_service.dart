import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

abstract class ExportService {
  Future<ExportResult> exportBmc({
    required String projectName,
    required String versionLabel,
    required List<Map<String, String>> blocks,
  });

  Future<ExportResult> exportPitch({
    required String title,
    required String text,
    required List<String> slidePlan,
  });

  Future<ExportResult> exportJournalPath({
    required String projectName,
    required List<Map<String, String>> entries,
  });

  Future<ExportResult> exportWeeklyReview({
    required String projectName,
    required DateTime weekStart,
    required String summary,
  });
}

class ExportResult {
  const ExportResult({
    required this.bytes,
    required this.filename,
    this.savedPath,
    this.success = true,
  });

  final List<int> bytes;
  final String filename;
  final String? savedPath;
  final bool success;
}

String _safeName(String input) {
  final cleaned = input
      .replaceAll(RegExp(r'[^\w\s\-\.]'), '')
      .replaceAll(RegExp(r'\s+'), '_')
      .trim();
  if (cleaned.isEmpty) return 'export';
  return cleaned.length > 80 ? cleaned.substring(0, 80) : cleaned;
}

class LocalPdfExportService implements ExportService {
  Future<Directory> _exportDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'Pilotage', 'exports'));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  Future<ExportResult> _save(String filename, pw.Document doc) async {
    final bytes = await doc.save();
    final dir = await _exportDir();
    final file = File(p.join(dir.path, filename));
    await file.writeAsBytes(bytes, flush: true);
    return ExportResult(bytes: bytes, filename: filename, savedPath: file.path);
  }

  pw.Widget _title(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 12),
        child: pw.Text(text, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
      );

  pw.Widget _body(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Text(text, style: const pw.TextStyle(fontSize: 11)),
      );

  @override
  Future<ExportResult> exportBmc({
    required String projectName,
    required String versionLabel,
    required List<Map<String, String>> blocks,
  }) async {
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (ctx) => [
        _title('Business Model Canvas — $projectName'),
        _body('Version : $versionLabel'),
        _body('Exporté le ${DateTime.now().toIso8601String().substring(0, 16)}'),
        pw.SizedBox(height: 12),
        if (blocks.isEmpty)
          _body('Aucun bloc renseigné.')
        else
          ...blocks.map((b) {
            final title = b['title'] ?? b['key'] ?? 'Bloc';
            final content = b['content'] ?? b['value'] ?? '';
            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(title, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text(content.isEmpty ? '—' : content, style: const pw.TextStyle(fontSize: 11)),
                ],
              ),
            );
          }),
      ],
    ));
    return _save('bmc_${_safeName(projectName)}_${_safeName(versionLabel)}.pdf', doc);
  }

  @override
  Future<ExportResult> exportPitch({
    required String title,
    required String text,
    required List<String> slidePlan,
  }) async {
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (ctx) => [
        _title('Pitch — $title'),
        _body('Exporté le ${DateTime.now().toIso8601String().substring(0, 16)}'),
        pw.SizedBox(height: 8),
        if (text.trim().isNotEmpty) ...[
          pw.Text('Texte', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
          _body(text),
          pw.SizedBox(height: 10),
        ],
        if (slidePlan.isNotEmpty) ...[
          pw.Text('Plan de slides', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
          ...slidePlan.asMap().entries.map((e) => _body('${e.key + 1}. ${e.value}')),
        ],
        if (text.trim().isEmpty && slidePlan.isEmpty)
          _body('Contenu vide — complétez le pitch avant export.'),
      ],
    ));
    return _save('pitch_${_safeName(title)}.pdf', doc);
  }

  @override
  Future<ExportResult> exportJournalPath({
    required String projectName,
    required List<Map<String, String>> entries,
  }) async {
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (ctx) => [
        _title('Parcours — $projectName'),
        _body('Exporté le ${DateTime.now().toIso8601String().substring(0, 16)}'),
        _body('${entries.length} entrée(s)'),
        pw.SizedBox(height: 12),
        if (entries.isEmpty)
          _body('Aucune entrée de journal.')
        else
          ...entries.map((e) {
            final title = e['title'] ?? 'Sans titre';
            final summary = e['summary'] ?? '';
            final date = e['date'] ?? '';
            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(title, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  if (date.isNotEmpty)
                    pw.Text(date.length >= 10 ? date.substring(0, 10) : date,
                        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                  if (summary.isNotEmpty)
                    pw.Text(summary, style: const pw.TextStyle(fontSize: 11)),
                ],
              ),
            );
          }),
      ],
    ));
    return _save('parcours_${_safeName(projectName)}.pdf', doc);
  }

  @override
  Future<ExportResult> exportWeeklyReview({
    required String projectName,
    required DateTime weekStart,
    required String summary,
  }) async {
    final weekLabel =
        '${weekStart.year}-${weekStart.month.toString().padLeft(2, '0')}-${weekStart.day.toString().padLeft(2, '0')}';
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (ctx) => [
        _title('Point hebdomadaire — $projectName'),
        _body('Semaine du $weekLabel'),
        _body('Exporté le ${DateTime.now().toIso8601String().substring(0, 16)}'),
        pw.SizedBox(height: 12),
        pw.Text('Synthèse', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        _body(summary.trim().isEmpty ? 'Aucune synthèse.' : summary),
      ],
    ));
    return _save('point_${_safeName(projectName)}_$weekLabel.pdf', doc);
  }
}

class MockExportService implements ExportService {
  @override
  Future<ExportResult> exportBmc({
    required String projectName,
    required String versionLabel,
    required List<Map<String, String>> blocks,
  }) async =>
      ExportResult(bytes: const [], filename: 'bmc_${projectName}_$versionLabel.pdf');

  @override
  Future<ExportResult> exportPitch({
    required String title,
    required String text,
    required List<String> slidePlan,
  }) async =>
      ExportResult(bytes: const [], filename: 'pitch_$title.pdf');

  @override
  Future<ExportResult> exportJournalPath({
    required String projectName,
    required List<Map<String, String>> entries,
  }) async =>
      ExportResult(bytes: const [], filename: 'parcours_$projectName.pdf');

  @override
  Future<ExportResult> exportWeeklyReview({
    required String projectName,
    required DateTime weekStart,
    required String summary,
  }) async =>
      ExportResult(bytes: const [], filename: 'point_${weekStart.toIso8601String().substring(0, 10)}.pdf');
}
