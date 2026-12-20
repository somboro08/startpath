import '../core/clock.dart';
import '../domain/entities/entities.dart';
import '../domain/enums/enums.dart';
import 'repositories/memory_repositories.dart';

/// Seeds a realistic French demo project « AgriLink ».
/// All dates are relative to [clock].
class DemoSeed {
  DemoSeed(this.store, this.clock);

  final MemoryStore store;
  final Clock clock;

  static const projectId = 'proj_agrilink';
  static const stageIds = [
    'stage_1',
    'stage_2',
    'stage_3',
    'stage_4',
    'stage_5',
    'stage_6',
  ];

  Future<void> seed() async {
    store.clear();
    final now = clock.now();
    final weekStart = startOfWeek(now);

    // --- Project ---
    store.project = Project(
      id: projectId,
      name: 'AgriLink',
      problem:
          'Les producteurs ruraux peinent à écouler leurs surplus vers les marchés urbains à un prix juste.',
      targetAudience:
          'Producteurs maraîchers de la ceinture rurale et commerçants de marchés urbains.',
      currentStageId: stageIds[2], // étape 3
      createdAt: now.subtract(const Duration(days: 90)),
    );

    // --- Members (4) ---
    final members = [
      Member(
        id: 'mem_lea',
        projectId: projectId,
        name: 'Léa Ndiaye',
        email: 'lea@agrilink.demo',
        role: 'Coordination',
        weeklyHours: 10,
        avatarColorIndex: 0,
      ),
      Member(
        id: 'mem_sam',
        projectId: projectId,
        name: 'Samuel Okeke',
        email: 'sam@agrilink.demo',
        role: 'Produit',
        weeklyHours: 8,
        avatarColorIndex: 1,
      ),
      Member(
        id: 'mem_aya',
        projectId: projectId,
        name: 'Aya Traoré',
        email: 'aya@agrilink.demo',
        role: 'Commerce',
        weeklyHours: 5,
        avatarColorIndex: 2,
      ),
      Member(
        id: 'mem_marc',
        projectId: projectId,
        name: 'Marc Diop',
        email: 'marc@agrilink.demo',
        role: 'Technique',
        weeklyHours: 3,
        avatarColorIndex: 3,
        pause: MemberPause(
          start: now.subtract(const Duration(days: 7)),
          expectedReturn: now.add(const Duration(days: 14)),
          reason: 'Congé familial',
        ),
      ),
    ];
    for (final m in members) {
      store.members[m.id] = m;
    }

    // --- Stages (6) ---
    final stageDefs = [
      (1, 'Idée', 'Formaliser le problème et l\'intuition de solution.',
          StageStatus.completed),
      (2, 'Problème validé', 'Valider le problème auprès de 10 producteurs.',
          StageStatus.completed),
      (3, 'Solution et prototype',
          'Construire et tester un prototype de mise en relation.',
          StageStatus.inProgress),
      (4, 'Premiers utilisateurs',
          'Onboarder 20 producteurs et 5 commerçants pilotes.',
          StageStatus.upcoming),
      (5, 'Premiers revenus', 'Obtenir les 5 premières transactions payantes.',
          StageStatus.upcoming),
      (6, 'Structuration et croissance',
          'Formaliser l\'équipe, le pacte et les process.',
          StageStatus.upcoming),
    ];
    for (var i = 0; i < stageDefs.length; i++) {
      final d = stageDefs[i];
      store.stages[stageIds[i]] = Stage(
        id: stageIds[i],
        projectId: projectId,
        order: d.$1,
        name: d.$2,
        objective: d.$3,
        status: d.$4,
        passCondition: i < 2
            ? 'Critères remplis'
            : (i == 2
                ? 'Prototype testé par 5 utilisateurs ; besoins critiques couverts'
                : ''),
      );
    }

    // --- Needs (4–6 per stage, mix available/missing) ---
    void addNeed(String id, int stageIndex, NeedCategory cat, String label,
        NeedStatus status,
        {String? ownerId, String? how}) {
      store.needs[id] = Need(
        id: id,
        parentType: NeedParentType.stage,
        parentId: stageIds[stageIndex],
        category: cat,
        label: label,
        status: status,
        ownerId: ownerId,
        howToObtain: how,
      );
    }

    // Stage 1
    addNeed('n1_1', 0, NeedCategory.personOrSkill, 'Facilitation atelier idée',
        NeedStatus.available,
        ownerId: 'mem_lea');
    addNeed('n1_2', 0, NeedCategory.document, 'Canvas problème',
        NeedStatus.available);
    addNeed('n1_3', 0, NeedCategory.other, 'Temps de réflexion équipe',
        NeedStatus.available);
    addNeed('n1_4', 0, NeedCategory.contact, 'Mentor startup agri',
        NeedStatus.available,
        ownerId: 'mem_sam');

    // Stage 2
    addNeed('n2_1', 1, NeedCategory.personOrSkill, 'Compétence entretien',
        NeedStatus.available,
        ownerId: 'mem_aya');
    addNeed('n2_2', 1, NeedCategory.contact, '10 producteurs cibles',
        NeedStatus.available);
    addNeed('n2_3', 1, NeedCategory.document, 'Trame d\'interview',
        NeedStatus.available);
    addNeed('n2_4', 1, NeedCategory.material, 'Enregistreur / téléphone',
        NeedStatus.available);
    addNeed('n2_5', 1, NeedCategory.money, 'Frais de déplacement (50 000 XOF)',
        NeedStatus.available);

    // Stage 3 (current) — mix
    addNeed('n3_1', 2, NeedCategory.personOrSkill, 'Développeur mobile partiel',
        NeedStatus.missing,
        ownerId: 'mem_marc', how: 'Freelance 2 semaines');
    addNeed('n3_2', 2, NeedCategory.contact, '5 commerçants urbains testeurs',
        NeedStatus.missing,
        ownerId: 'mem_aya', how: 'Réseau marché Sandaga');
    addNeed('n3_3', 2, NeedCategory.document, 'Maquettes écran producteur',
        NeedStatus.available,
        ownerId: 'mem_sam');
    addNeed('n3_4', 2, NeedCategory.material, 'Téléphones Android de test',
        NeedStatus.missing,
        how: 'Emprunt incubateur');
    addNeed('n3_5', 2, NeedCategory.money, 'Hébergement cloud 3 mois',
        NeedStatus.available);
    addNeed('n3_6', 2, NeedCategory.authorization, 'Accès données marché local',
        NeedStatus.missing);
    addNeed('n3_7', 2, NeedCategory.personOrSkill, 'Designer UI 3 jours',
        NeedStatus.available,
        ownerId: 'mem_sam');
    addNeed('n3_8', 2, NeedCategory.contact, 'Agronome conseil',
        NeedStatus.missing);
    addNeed('n3_9', 2, NeedCategory.document, 'Protocole de test utilisateur',
        NeedStatus.available);

    // Stage 4
    addNeed('n4_1', 3, NeedCategory.contact, '20 producteurs pilotes',
        NeedStatus.missing);
    addNeed('n4_2', 3, NeedCategory.personOrSkill, 'Support onboarding',
        NeedStatus.missing);
    addNeed('n4_3', 3, NeedCategory.document, 'Guide d\'utilisation simple',
        NeedStatus.missing);
    addNeed('n4_4', 3, NeedCategory.money, 'Budget formation terrain',
        NeedStatus.missing);

    // Stage 5
    addNeed('n5_1', 4, NeedCategory.money, 'Moyen de paiement mobile',
        NeedStatus.missing);
    addNeed('n5_2', 4, NeedCategory.authorization, 'Conformité paiement',
        NeedStatus.missing);
    addNeed('n5_3', 4, NeedCategory.contact, 'Premier acheteur engagé',
        NeedStatus.missing);
    addNeed('n5_4', 4, NeedCategory.document, 'Conditions tarifaires',
        NeedStatus.missing);

    // Stage 6
    addNeed('n6_1', 5, NeedCategory.document, 'Pacte d\'équipe signé',
        NeedStatus.missing);
    addNeed('n6_2', 5, NeedCategory.personOrSkill, 'Comptable part-time',
        NeedStatus.missing);
    addNeed('n6_3', 5, NeedCategory.money, 'Trésorerie 3 mois',
        NeedStatus.missing);
    addNeed('n6_4', 5, NeedCategory.authorization, 'Immatriculation',
        NeedStatus.missing);

    // --- Tasks (25) ---
    void addTask(
      String id,
      int stageIndex,
      String title,
      TaskStatus status,
      TaskOrigin origin, {
      String? assigneeId,
      int? minutes,
      DateTime? week,
      String? blockedReason,
      String? note,
    }) {
      store.tasks[id] = Task(
        id: id,
        stageId: stageIds[stageIndex],
        title: title,
        status: status,
        origin: origin,
        assigneeId: assigneeId,
        estimateMinutes: minutes,
        weekStart: week,
        blockedReason: blockedReason,
        note: note,
      );
    }

    // Stage 1–2 done
    addTask('t01', 0, 'Rédiger le problème en une phrase', TaskStatus.done,
        TaskOrigin.created,
        assigneeId: 'mem_lea', minutes: 30);
    addTask('t02', 0, 'Cartographier les acteurs de la chaîne', TaskStatus.done,
        TaskOrigin.suggested,
        assigneeId: 'mem_sam', minutes: 60);
    addTask('t03', 1, 'Mener 10 entretiens producteurs', TaskStatus.done,
        TaskOrigin.created,
        assigneeId: 'mem_aya', minutes: 300);
    addTask('t04', 1, 'Synthétiser les insights entretiens', TaskStatus.done,
        TaskOrigin.created,
        assigneeId: 'mem_sam', minutes: 120);
    addTask('t05', 1, 'Valider le problème en équipe', TaskStatus.done,
        TaskOrigin.suggested,
        assigneeId: 'mem_lea', minutes: 45);

    // Stage 3 — mix of statuses
    addTask('t06', 2, 'Finaliser les maquettes producteur', TaskStatus.done,
        TaskOrigin.created,
        assigneeId: 'mem_sam', minutes: 180, week: weekStart);
    addTask('t07', 2, 'Recruter un développeur mobile', TaskStatus.inProgress,
        TaskOrigin.created,
        assigneeId: 'mem_lea', minutes: 90, week: weekStart);
    addTask('t08', 2, 'Contacter 5 commerçants de Sandaga', TaskStatus.todo,
        TaskOrigin.suggested,
        assigneeId: 'mem_aya', minutes: 120, week: weekStart);
    addTask('t09', 2, 'Écrire le protocole de test', TaskStatus.done,
        TaskOrigin.created,
        assigneeId: 'mem_sam', minutes: 60);
    addTask(
        't10',
        2,
        'Obtenir 2 téléphones Android de test',
        TaskStatus.blocked,
        TaskOrigin.created,
        assigneeId: 'mem_marc',
        minutes: 45,
        week: weekStart,
        blockedReason: 'Incubateur fermé cette semaine');
    addTask('t11', 2, 'Configurer l\'hébergement cloud', TaskStatus.todo,
        TaskOrigin.suggested,
        assigneeId: 'mem_marc', minutes: 90);
    addTask('t12', 2, 'Préparer le script de démo', TaskStatus.todo,
        TaskOrigin.created,
        assigneeId: 'mem_lea', minutes: 40, week: weekStart);
    addTask('t13', 2, 'Tester le flux producteur → commerçant', TaskStatus.todo,
        TaskOrigin.suggested,
        assigneeId: 'mem_sam', minutes: 120);
    addTask('t14', 2, 'Collecter 3 retours utilisateurs maquette',
        TaskStatus.inProgress, TaskOrigin.created,
        assigneeId: 'mem_aya', minutes: 90, week: weekStart);
    addTask('t15', 2, 'Documenter les hypothèses à vérifier', TaskStatus.todo,
        TaskOrigin.suggested,
        assigneeId: 'mem_sam', minutes: 30);

    // Stage 4–5 suggested / todo
    addTask('t16', 3, 'Lister 20 producteurs pilotes', TaskStatus.todo,
        TaskOrigin.suggested,
        minutes: 60);
    addTask('t17', 3, 'Rédiger le guide d\'utilisation', TaskStatus.todo,
        TaskOrigin.suggested,
        minutes: 120);
    addTask('t18', 3, 'Planifier la journée d\'onboarding', TaskStatus.todo,
        TaskOrigin.created,
        minutes: 45);
    addTask('t19', 4, 'Choisir un moyen de paiement mobile', TaskStatus.todo,
        TaskOrigin.suggested,
        minutes: 60);
    addTask('t20', 4, 'Rédiger les conditions tarifaires', TaskStatus.todo,
        TaskOrigin.created,
        minutes: 90);

    // Extra variety
    addTask('t21', 2, 'Relancer le designer pour les icônes', TaskStatus.todo,
        TaskOrigin.created,
        assigneeId: 'mem_sam', minutes: 20, week: weekStart);
    addTask('t22', 1, 'Archiver les enregistrements d\'entretiens',
        TaskStatus.done, TaskOrigin.created,
        assigneeId: 'mem_aya', minutes: 30);
    addTask('t23', 2, 'Préparer le budget prototype', TaskStatus.done,
        TaskOrigin.created,
        assigneeId: 'mem_lea', minutes: 60);
    addTask('t24', 0, 'Choisir le nom AgriLink', TaskStatus.done,
        TaskOrigin.created,
        assigneeId: 'mem_lea', minutes: 15);
    addTask('t25', 2, 'Organiser une session de test interne', TaskStatus.todo,
        TaskOrigin.suggested,
        assigneeId: 'mem_lea', minutes: 90, week: weekStart);

    // --- Commitments current week ---
    store.commitments['mem_lea|${weekStart.toIso8601String().substring(0, 10)}'] =
        Commitment(
      id: 'com_lea',
      memberId: 'mem_lea',
      weekStart: weekStart,
      taskIds: const ['t07', 't12', 't25'],
    );
    store.commitments['mem_sam|${weekStart.toIso8601String().substring(0, 10)}'] =
        Commitment(
      id: 'com_sam',
      memberId: 'mem_sam',
      weekStart: weekStart,
      taskIds: const ['t06', 't14', 't21'],
    );
    store.commitments['mem_aya|${weekStart.toIso8601String().substring(0, 10)}'] =
        Commitment(
      id: 'com_aya',
      memberId: 'mem_aya',
      weekStart: weekStart,
      taskIds: const ['t08', 't14'],
    );

    // --- Proofs (12) ---
    final proofData = [
      ('pr01', 't01', ProofKind.phrase, 'Problème validé en une phrase par l\'équipe'),
      ('pr02', 't03', ProofKind.link, 'https://drive.demo/entretiens-synthese'),
      ('pr03', 't03', ProofKind.photo, 'photo_entretien_producteur_1.jpg'),
      ('pr04', 't04', ProofKind.file, 'insights_v1.pdf'),
      ('pr05', 't05', ProofKind.phrase, 'Décision unanime en réunion du 3 oct.'),
      ('pr06', 't06', ProofKind.link, 'https://figma.demo/agrilink-maquettes'),
      ('pr07', 't09', ProofKind.file, 'protocole_test_v1.md'),
      ('pr08', 't22', ProofKind.file, 'archives_audio.zip'),
      ('pr09', 't23', ProofKind.file, 'budget_prototype.xlsx'),
      ('pr10', 't24', ProofKind.phrase, 'Vote interne : AgriLink 4 voix'),
      ('pr11', 't02', ProofKind.file, 'carte_acteurs.png'),
      ('pr12', 't06', ProofKind.phrase, 'Revue design validée par Sam et Léa'),
    ];
    for (final p in proofData) {
      store.proofs[p.$1] = Proof(
        id: p.$1,
        taskId: p.$2,
        kind: p.$3,
        content: p.$4,
        createdAt: now.subtract(Duration(days: 5 + proofData.indexOf(p))),
      );
    }

    // --- Weekly reviews (3 past) ---
    for (var w = 1; w <= 3; w++) {
      final ws = weekStart.subtract(Duration(days: 7 * w));
      store.journal.add(JournalEntry(
        id: 'j_review_$w',
        kind: JournalKind.decision,
        title: 'Point hebdomadaire S-${w}',
        summary: 'Bilan semaine : engagements tenus partiellement.',
        occurredAt: ws.add(const Duration(days: 6)),
      ));
    }

    // --- Documents (8) ---
    final docs = [
      ('doc1', 'Synthèse entretiens', 'document', stageIds[1]),
      ('doc2', 'Maquettes producteur', 'fichier', stageIds[2]),
      ('doc3', 'Protocole de test', 'document', stageIds[2]),
      ('doc4', 'Budget prototype', 'fichier', stageIds[2]),
      ('doc5', 'Canvas problème', 'document', stageIds[0]),
      ('doc6', 'Carte des acteurs', 'fichier', stageIds[0]),
      ('doc7', 'Trame interview', 'document', stageIds[1]),
      ('doc8', 'Lien Figma', 'lien', stageIds[2]),
    ];
    for (final d in docs) {
      store.documents[d.$1] = Document(
        id: d.$1,
        name: d.$2,
        kind: d.$3,
        stageId: d.$4,
        versions: [
          DocumentVersion(
            id: '${d.$1}_v1',
            createdAt: now.subtract(const Duration(days: 20)),
            label: 'v1',
          ),
        ],
        recipients: d.$1 == 'doc1'
            ? [
                DocumentRecipient(
                  name: 'Mentor Incubateur',
                  sentAt: now.subtract(const Duration(days: 15)),
                  note: 'Pour avis',
                ),
              ]
            : const [],
        createdBy: 'mem_sam',
      );
    }

    // --- Initiatives (3) ---
    store.initiatives['ini_1'] = Initiative(
      id: 'ini_1',
      stageId: stageIds[1],
      kind: InitiativeKind.participate,
      title: 'Salon AgriTech Dakar',
      date: now.subtract(const Duration(days: 40)),
      why: 'Rencontrer des producteurs et des partenaires',
      how: 'Stand partagé incubateur',
      expectedBenefit: '10 contacts producteurs',
      status: InitiativeStatus.completed,
      outcomeBenefit: '12 contacts, dont 3 engagés',
      progressImpact: 'A accéléré la validation du problème',
      summary: 'Salon utile, bons contacts terrain.',
    );
    store.initiatives['ini_2'] = Initiative(
      id: 'ini_2',
      stageId: stageIds[2],
      kind: InitiativeKind.organize,
      title: 'Atelier test maquettes',
      date: now.add(const Duration(days: 10)),
      why: 'Valider les écrans avec de vrais utilisateurs',
      status: InitiativeStatus.ready,
      expectedBenefit: 'Retours actionnables sur le prototype',
    );
    store.initiatives['ini_3'] = Initiative(
      id: 'ini_3',
      stageId: stageIds[2],
      kind: InitiativeKind.participate,
      title: 'Challenge startup agri',
      date: now.add(const Duration(days: 45)),
      why: 'Visibilité et éventuel financement',
      status: InitiativeStatus.preparation,
    );

    // --- Contacts (10) ---
    final contactDefs = [
      ('c1', 'Ibrahima Sow', 'Coopérative Thiès', 'Président', ContactStatus.engaged),
      ('c2', 'Fatou Ba', 'Marché Sandaga', 'Commerçante', ContactStatus.discussing),
      ('c3', 'Jean-Pierre Mbaye', 'Incubateur Green', 'Mentor', ContactStatus.engaged),
      ('c4', 'Aïssatou Diallo', 'Ferme Diallo', 'Productrice', ContactStatus.contacted),
      ('c5', 'Ousmane Fall', 'Marché Tilène', 'Commerçant', ContactStatus.toContact),
      ('c6', 'Mariama Cissé', 'Coopérative Kaolack', 'Secrétaire', ContactStatus.contacted),
      ('c7', 'Dr. Ndiaye', 'ISRA', 'Agronome', ContactStatus.toContact),
      ('c8', 'Khadija Sy', 'Fintech PayLocal', 'Partenariats', ContactStatus.discussing),
      ('c9', 'Paul Gomis', 'ONG AgriPlus', 'Chargé de programme', ContactStatus.contacted),
      ('c10', 'Rama Seck', 'Ferme Seck', 'Productrice', ContactStatus.engaged),
    ];
    for (final c in contactDefs) {
      store.contacts[c.$1] = Contact(
        id: c.$1,
        name: c.$2,
        organization: c.$3,
        roleTitle: c.$4,
        status: c.$5,
        channel: 'téléphone',
        sourceInitiativeId: c.$1 == 'c1' || c.$1 == 'c10' ? 'ini_1' : null,
        nextFollowUp: c.$5 == ContactStatus.toContact
            ? now.add(const Duration(days: 3))
            : null,
      );
    }

    // --- BMC versions (2) ---
    List<BmcBlock> blocks(String prefix) => BmcVersion.blockKeys
        .map((k) => BmcBlock(
              key: k,
              text: prefix == 'v1'
                  ? 'Hypothèse initiale pour $k'
                  : 'Version affinée de $k après entretiens',
              status: prefix == 'v2' && k == 'valueProposition'
                  ? BmcBlockStatus.verified
                  : BmcBlockStatus.hypothesis,
            ))
        .toList();

    store.bmcVersions['bmc_v1'] = BmcVersion(
      id: 'bmc_v1',
      projectId: projectId,
      createdAt: now.subtract(const Duration(days: 60)),
      label: 'Version 1',
      blocks: blocks('v1'),
    );
    store.bmcVersions['bmc_v2'] = BmcVersion(
      id: 'bmc_v2',
      projectId: projectId,
      createdAt: now.subtract(const Duration(days: 20)),
      label: 'Version 2',
      blocks: blocks('v2'),
    );

    // --- Journal entries (20 coherent) ---
    final journalItems = <(JournalKind, String, String, int)>[
      (JournalKind.stagePassed, 'Étape 1 franchie', 'Idée formalisée', 85),
      (JournalKind.taskDone, 'Tâche terminée', 'Rédiger le problème en une phrase', 84),
      (JournalKind.taskDone, 'Tâche terminée', 'Cartographier les acteurs', 80),
      (JournalKind.stagePassed, 'Étape 2 franchie', 'Problème validé', 55),
      (JournalKind.taskDone, 'Tâche terminée', '10 entretiens producteurs', 50),
      (JournalKind.initiative, 'Initiative terminée', 'Salon AgriTech Dakar', 40),
      (JournalKind.contact, 'Contact engagé', 'Ibrahima Sow — Coopérative Thiès', 39),
      (JournalKind.document, 'Document ajouté', 'Synthèse entretiens', 35),
      (JournalKind.decision, 'Décision', 'Prioriser le prototype mobile', 30),
      (JournalKind.taskDone, 'Tâche terminée', 'Finaliser les maquettes', 5),
      (JournalKind.taskDone, 'Tâche terminée', 'Protocole de test', 4),
      (JournalKind.pause, 'Pause déclarée', 'Marc Diop en pause jusqu\'au retour', 7),
      (JournalKind.workshop, 'Atelier', 'BMC version 2 créée', 20),
      (JournalKind.document, 'Document ajouté', 'Maquettes producteur', 12),
      (JournalKind.taskDone, 'Tâche terminée', 'Budget prototype', 10),
      (JournalKind.decision, 'Décision', 'Reporter le test incubateur', 3),
      (JournalKind.contact, 'Contact en discussion', 'Fatou Ba — Marché Sandaga', 8),
      (JournalKind.taskDone, 'Tâche terminée', 'Choisir le nom AgriLink', 88),
      (JournalKind.document, 'Document ajouté', 'Canvas problème', 87),
      (JournalKind.initiative, 'Initiative prête', 'Atelier test maquettes planifié', 2),
    ];
    for (var i = 0; i < journalItems.length; i++) {
      final j = journalItems[i];
      store.journal.add(JournalEntry(
        id: 'j_$i',
        kind: j.$1,
        title: j.$2,
        summary: j.$3,
        occurredAt: now.subtract(Duration(days: j.$4)),
      ));
    }

    // Notify
    store.notify('project', projectId);
  }

  Future<void> clear() async {
    store.clear();
    store.notify('project', '');
  }
}
