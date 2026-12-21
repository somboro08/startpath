import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Generates portable PDF documents from Pilota's business data.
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
    this.success = true,
  });

  final List<int> bytes;
  final String filename;
  final bool success;
}

class PdfExportService implements ExportService {
  static const _ink = PdfColor.fromInt(0xFF20242B);
  static const _muted = PdfColor.fromInt(0xFF68707D);
  static const _line = PdfColor.fromInt(0xFFE3E6EB);
  static const _blue = PdfColor.fromInt(0xFF2563EB);

  String _safe(String value) {
    final normalized = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    return normalized.isEmpty ? 'pilota' : normalized;
  }

  Future<ExportResult> _render({
    required String filename,
    required String title,
    required String subtitle,
    required List<pw.Widget> content,
  }) async {
    final document = pw.Document(
      title: title,
      author: 'Pilota',
      subject: subtitle,
    );
    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(42, 42, 42, 48),
        header: (_) => pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 10),
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: _line)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('PILOTA', style: pw.TextStyle(
                color: _blue, fontSize: 10, fontWeight: pw.FontWeight.bold,
              )),
              pw.Text('Document de travail', style: const pw.TextStyle(
                color: _muted, fontSize: 8,
              )),
            ],
          ),
        ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: const pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: _line)),
          ),
          child: pw.Text(
            'Pilota · Page ${context.pageNumber}/${context.pagesCount}',
            style: const pw.TextStyle(color: _muted, fontSize: 8),
          ),
        ),
        build: (_) => [
          pw.SizedBox(height: 18),
          pw.Text(title, style: pw.TextStyle(
            color: _ink, fontSize: 22, fontWeight: pw.FontWeight.bold,
          )),
          pw.SizedBox(height: 5),
          pw.Text(subtitle, style: const pw.TextStyle(
            color: _muted, fontSize: 10,
          )),
          pw.SizedBox(height: 22),
          ...content,
        ],
      ),
    );
    final data = await document.save();
    return ExportResult(bytes: Uint8List.fromList(data), filename: filename);
  }

  pw.Widget _section(String title, String body) => pw.Container(
    width: double.infinity,
    margin: const pw.EdgeInsets.only(bottom: 12),
    padding: const pw.EdgeInsets.all(12),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _line),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(
          color: _ink, fontSize: 11, fontWeight: pw.FontWeight.bold,
        )),
        pw.SizedBox(height: 5),
        pw.Text(body.isEmpty ? 'Aucun contenu renseigné.' : body,
          style: const pw.TextStyle(color: _muted, fontSize: 9, lineSpacing: 3)),
      ],
    ),
  );

  @override
  Future<ExportResult> exportBmc({
    required String projectName,
    required String versionLabel,
    required List<Map<String, String>> blocks,
  }) => _render(
    filename: 'bmc_${_safe(projectName)}_${_safe(versionLabel)}.pdf',
    title: 'Business Model Canvas',
    subtitle: '$projectName · $versionLabel',
    content: [
      for (final block in blocks)
        _section(block['title'] ?? block['name'] ?? 'Bloc',
          block['text'] ?? block['content'] ?? ''),
    ],
  );

  @override
  Future<ExportResult> exportPitch({
    required String title,
    required String text,
    required List<String> slidePlan,
  }) => _render(
    filename: 'pitch_${_safe(title)}.pdf',
    title: title,
    subtitle: 'Présentation · Plan de communication',
    content: [
      _section('Message principal', text),
      _section('Plan proposé', slidePlan.asMap().entries
        .map((e) => '${e.key + 1}. ${e.value}').join('\n')),
    ],
  );

  @override
  Future<ExportResult> exportJournalPath({
    required String projectName,
    required List<Map<String, String>> entries,
  }) => _render(
    filename: 'parcours_${_safe(projectName)}.pdf',
    title: 'Journal de parcours',
    subtitle: projectName,
    content: [
      for (final entry in entries)
        _section(
          entry['title'] ?? entry['date'] ?? 'Entrée',
          [entry['date'], entry['summary'], entry['content']]
            .whereType<String>().where((v) => v.isNotEmpty).join('\n\n'),
        ),
    ],
  );

  @override
  Future<ExportResult> exportWeeklyReview({
    required String projectName,
    required DateTime weekStart,
    required String summary,
  }) => _render(
    filename: 'point_${_safe(projectName)}_${weekStart.toIso8601String().substring(0, 10)}.pdf',
    title: 'Point hebdomadaire',
    subtitle: '$projectName · Semaine du ${weekStart.toIso8601String().substring(0, 10)}',
    content: [_section('Synthèse', summary)],
  );
}
