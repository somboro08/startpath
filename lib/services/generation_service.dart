/// Generates drafts from recorded facts. Mock implementation returns
/// plausible French text after a short delay. Every result is marked as draft.
abstract class GenerationService {
  Future<GeneratedDraft> generateRoadmap({
    required String projectName,
    required String problem,
    required String targetAudience,
    required String currentLevel,
  });

  Future<GeneratedDraft> generateBmc({
    required String projectId,
    required List<String> factIds,
  });

  Future<GeneratedDraft> generatePitch({
    required String projectId,
    required String kind,
    required List<String> factIds,
  });

  Future<GeneratedDraft> generateTasks({
    required String stageId,
    required String objective,
    required List<String> missingNeedLabels,
  });

  Future<GeneratedDraft> generateNeeds({
    required String stageId,
    required String objective,
  });

  Future<GeneratedDraft> generateWeeklySummary({
    required DateTime weekStart,
    required List<String> done,
    required List<String> notDone,
    required List<String> blocked,
  });

  Future<GeneratedDraft> generateDossierSection({
    required String sectionKey,
    required List<String> factIds,
  });
}

class GeneratedDraft {
  const GeneratedDraft({
    required this.content,
    required this.factsUsed,
    this.isDraft = true,
  });

  final String content;
  final List<String> factsUsed;
  final bool isDraft;
}

class MockGenerationService implements GenerationService {
  MockGenerationService({this.delay = const Duration(milliseconds: 1200)});

  final Duration delay;

  Future<void> _wait() => Future<void>.delayed(delay);

  @override
  Future<GeneratedDraft> generateRoadmap({
    required String projectName,
    required String problem,
    required String targetAudience,
    required String currentLevel,
  }) async {
    await _wait();
    return GeneratedDraft(
      content: '''
1. Idée — Clarifier le problème « $problem » pour $targetAudience.
2. Problème validé — Mener 10 entretiens et synthétiser les insights.
3. Solution et prototype — Construire un prototype testable en 4 semaines.
4. Premiers utilisateurs — Onboarder 20 utilisateurs pilotes.
5. Premiers revenus — Obtenir les 5 premières transactions payantes.
6. Structuration et croissance — Formaliser l'équipe et les process.
''',
      factsUsed: [projectName, problem, targetAudience, currentLevel],
    );
  }

  @override
  Future<GeneratedDraft> generateBmc({
    required String projectId,
    required List<String> factIds,
  }) async {
    await _wait();
    return GeneratedDraft(
      content: 'Brouillon BMC généré à partir de ${factIds.length} faits.',
      factsUsed: factIds,
    );
  }

  @override
  Future<GeneratedDraft> generatePitch({
    required String projectId,
    required String kind,
    required List<String> factIds,
  }) async {
    await _wait();
    return GeneratedDraft(
      content:
          'Pitch $kind (brouillon).\n\nAccroche basée sur les faits du projet.\nProblème, solution, traction, équipe, demande.',
      factsUsed: factIds,
    );
  }

  @override
  Future<GeneratedDraft> generateTasks({
    required String stageId,
    required String objective,
    required List<String> missingNeedLabels,
  }) async {
    await _wait();
    final lines = missingNeedLabels.isEmpty
        ? ['Définir les prochaines actions pour : $objective']
        : missingNeedLabels
            .map((l) => 'Obtenir ou débloquer : $l')
            .toList();
    return GeneratedDraft(
      content: lines.join('\n'),
      factsUsed: [objective, ...missingNeedLabels],
    );
  }

  @override
  Future<GeneratedDraft> generateNeeds({
    required String stageId,
    required String objective,
  }) async {
    await _wait();
    return GeneratedDraft(
      content: [
        'Compétence : entretien utilisateur',
        'Contact : 5 producteurs cibles',
        'Document : trame d\'interview',
        'Matériel : téléphone pour enregistrement',
      ].join('\n'),
      factsUsed: [objective],
    );
  }

  @override
  Future<GeneratedDraft> generateWeeklySummary({
    required DateTime weekStart,
    required List<String> done,
    required List<String> notDone,
    required List<String> blocked,
  }) async {
    await _wait();
    return GeneratedDraft(
      content:
          'Semaine du ${weekStart.day}/${weekStart.month} : '
          '${done.length} tenus, ${notDone.length} non faits, '
          '${blocked.length} bloqués.',
      factsUsed: [...done, ...notDone, ...blocked],
    );
  }

  @override
  Future<GeneratedDraft> generateDossierSection({
    required String sectionKey,
    required List<String> factIds,
  }) async {
    await _wait();
    if (factIds.isEmpty) {
      return GeneratedDraft(
        content: 'À compléter : aucun fait sélectionné pour « $sectionKey ».',
        factsUsed: const [],
      );
    }
    return GeneratedDraft(
      content: 'Section $sectionKey rédigée à partir de ${factIds.length} faits.',
      factsUsed: factIds,
    );
  }
}
