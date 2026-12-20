/// PDF export service. Real implementation arrives in prompt 18.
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

/// Placeholder until P18 — returns empty but valid structure.
class MockExportService implements ExportService {
  @override
  Future<ExportResult> exportBmc({
    required String projectName,
    required String versionLabel,
    required List<Map<String, String>> blocks,
  }) async {
    return ExportResult(
      bytes: const [],
      filename: 'bmc_${projectName}_$versionLabel.pdf',
    );
  }

  @override
  Future<ExportResult> exportPitch({
    required String title,
    required String text,
    required List<String> slidePlan,
  }) async {
    return ExportResult(bytes: const [], filename: 'pitch_$title.pdf');
  }

  @override
  Future<ExportResult> exportJournalPath({
    required String projectName,
    required List<Map<String, String>> entries,
  }) async {
    return ExportResult(bytes: const [], filename: 'parcours_$projectName.pdf');
  }

  @override
  Future<ExportResult> exportWeeklyReview({
    required String projectName,
    required DateTime weekStart,
    required String summary,
  }) async {
    return ExportResult(
      bytes: const [],
      filename: 'point_${weekStart.toIso8601String().substring(0, 10)}.pdf',
    );
  }
}
