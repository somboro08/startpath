import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/core/windows/ui_state.dart';
import 'package:pilotage/data/local/entity_codec.dart';
import 'package:pilotage/domain/entities/entities.dart';
import 'package:pilotage/domain/enums/enums.dart';

void main() {
  test('all persisted domain payloads round-trip without losing fields', () {
    final now = DateTime.utc(2026, 12, 20, 12);
    final values = <(String, Object)>[
      ('project', Project(
        id: 'p',
        name: 'Pilota',
        problem: 'Coordination des équipes fondatrices',
        targetAudience: 'Équipes fondatrices',
        currentStageId: 's',
        createdAt: now,
        pactRolesAndShares: 'Produit : A ; technique : B',
        pactDecisionRules: 'Consensus puis majorité',
        pactDepartureRules: 'Préavis et transfert des accès',
        pactReviewed: true,
      )),
      ('stage', Stage(id: 's', projectId: 'p', order: 2, name: 'Prototype',
        objective: 'Tester', status: StageStatus.inProgress, passCondition: '5 tests')),
      ('need', Need(id: 'n', parentType: NeedParentType.initiative, parentId: 'i',
        category: NeedCategory.contact, label: 'Mentor', status: NeedStatus.available,
        dueDate: now)),
      ('commitment', Commitment(id: 'c', memberId: 'm', weekStart: now,
        taskIds: const ['t1', 't2'])),
      ('proof', Proof(id: 'pr', taskId: 't', kind: ProofKind.link,
        content: 'https://example.test', createdAt: now)),
      ('journal', JournalEntry(id: 'j', kind: JournalKind.decision, title: 'Choix',
        summary: 'Résumé', projectId: 'p', linkedEntityType: 'task', linkedEntityId: 't', occurredAt: now)),
      ('initiative', Initiative(id: 'i', stageId: 's', kind: InitiativeKind.organize,
        title: 'Atelier', status: InitiativeStatus.ready, date: now,
        why: 'Pourquoi', how: 'Comment', expectedBenefit: 'Impact',
        outcomeBenefit: 'Résultat', progressImpact: 'Avancée', summary: 'Note',
        objective: 'Obtenir 20 prospects', targetValue: 20, actualValue: 12,
        metricUnit: 'prospects', priorityScore: 5, strategicFitScore: 4, effortScore: 2)),
      ('contact', Contact(id: 'co', projectId: 'p', name: 'Nom', status: ContactStatus.engaged,
        organization: 'Organisation', roleTitle: 'Rôle', channel: 'email',
        sourceInitiativeId: 'i', nextFollowUp: now, notes: 'Note')),
      ('document', Document(id: 'd', projectId: 'p', name: 'Document', kind: 'pdf', createdBy: 'm',
        stageId: 's', description: 'Dossier de candidature', tags: const ['jury', 'administratif'],
        linkedTaskId: 't1', linkedInitiativeId: 'i1', updatedAt: now, archivedAt: now,
        versions: [DocumentVersion(id: 'v', createdAt: now,
          label: 'v1', contentPath: 'docs/v1.pdf', fileName: 'candidature.pdf',
          mimeType: 'application/pdf', sizeBytes: 2048, checksum: 'sha256:abc', notes: 'Version validée')],
        recipients: [DocumentRecipient(name: 'Équipe', sentAt: now, note: 'Pour avis')])),
      ('bmc', BmcVersion(id: 'b', projectId: 'p', createdAt: now, label: 'V1',
        blocks: const [BmcBlock(key: 'valueProposition', text: 'Valeur',
          status: BmcBlockStatus.verified)])),
      ('pitch', Pitch(id: 'pi', projectId: 'p', kind: PitchKind.investor, durationSeconds: 60,
        versions: [PitchVersion(id: 'pv', text: 'Pitch', slidePlan: const ['Intro'],
          createdAt: now)])),
      ('dossier', Dossier(id: 'ds', projectId: 'p', kind: DossierKind.grant, targetName: 'Programme',
        deadline: now, sections: const {'impact': 'Impact attendu'},
        sourceEntries: const ['j1'])),
      ('workshop', WorkshopSession(
        id: 'ws', projectId: 'p', kind: WorkshopKind.designThinking,
        title: 'Atelier utilisateurs', summary: 'Besoin identifié',
        content: const {'empathy': 'Entretiens', 'definition': 'Réduire les délais'},
        createdAt: now, linkedTaskId: 't1')),
      ('project_memory', ProjectMemoryEntry(
        id: 'pm', projectId: 'p', kind: ProjectMemoryKind.learning,
        title: 'Les utilisateurs veulent la simplicité',
        content: 'Les tests confirment cette hypothèse.',
        context: 'Entretiens de décembre', tags: const ['UX', 'test'],
        relatedEntityType: 'workshop', relatedEntityId: 'ws',
        createdAt: now, updatedAt: now)),
      ('transaction', Transaction(id: 'tx', kind: TransactionKind.expense,
        amountMinor: 250000, currency: 'XOF', stageId: 's', memberId: 'm',
        projectId: 'p', note: 'Déplacement', occurredAt: now)),
      ('ui_state', const UiState(zoom: 1.2, density: UiDensity.compact,
        reduceAnimations: true, openTabs: ['home', 'roadmap'],
        windowBounds: {'main': '0,0,1200,800'})),
    ];

    for (final (type, value) in values) {
      final json = jsonEncode(encodeEntity(value));
      expect(decodeEntity(type, json), value, reason: 'round-trip for $type');
    }
  });

  test('legacy document payloads decode with safe metadata defaults', () {
    const legacy = '{"id":"legacy","stageId":"s","projectId":"p","name":"Ancien","kind":"document","createdBy":"local","versions":[{"id":"v1","createdAt":"2026-12-20T12:00:00.000Z","label":"v1","contentPath":null}],"recipients":[]}';
    final document = decodeEntity('document', legacy) as Document;
    expect(document.name, 'Ancien');
    expect(document.description, isEmpty);
    expect(document.tags, isEmpty);
    expect(document.archivedAt, isNull);
    expect(document.versions.single.fileName, isNull);
  });
}
