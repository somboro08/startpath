import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/services/export_service.dart';

void main() {
  late PdfExportService service;

  setUp(() {
    service = PdfExportService();
  });

  test('BMC export returns a non-empty PDF document', () async {
    final result = await service.exportBmc(
      projectName: 'Pilota Demo',
      versionLabel: 'Version 1',
      blocks: const [
        {'title': 'Proposition de valeur', 'text': 'Une valeur test.'},
      ],
    );

    expect(result.success, isTrue);
    expect(result.filename, 'bmc_pilota_demo_version_1.pdf');
    expect(result.bytes.length, greaterThan(500));
    expect(utf8.decode(result.bytes.take(4).toList()), '%PDF');
  });

  test('pitch export includes a safe filename for punctuation', () async {
    final result = await service.exportPitch(
      title: 'Mon pitch : version #2',
      text: 'Notre proposition.',
      slidePlan: const ['Problème', 'Solution'],
    );

    expect(result.filename, 'pitch_mon_pitch_version_2.pdf');
    expect(result.bytes, isNotEmpty);
  });

  test('journal and weekly review exports are generated', () async {
    final journal = await service.exportJournalPath(
      projectName: 'Projet',
      entries: const [
        {'date': '2026-12-21', 'title': 'Décision', 'summary': 'Décision prise.'},
      ],
    );
    final weekly = await service.exportWeeklyReview(
      projectName: 'Projet',
      weekStart: DateTime(2026, 12, 21),
      summary: 'Avancées et blocages.',
    );

    expect(journal.bytes, isNotEmpty);
    expect(weekly.bytes, isNotEmpty);
    expect(weekly.filename, 'point_projet_2026-12-21.pdf');
  });
}
