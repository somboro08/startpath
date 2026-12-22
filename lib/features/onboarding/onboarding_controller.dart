import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/clock.dart';
import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../services/generation_service.dart';
import 'onboarding_state.dart';

final onboardingDraftProvider =
    StateNotifierProvider<OnboardingController, OnboardingDraft>((ref) {
  return OnboardingController(ref);
});

class OnboardingController extends StateNotifier<OnboardingDraft> {
  OnboardingController(this._ref) : super(const OnboardingDraft());

  final Ref _ref;
  static const _uuid = Uuid();

  void goTo(int step) {
    state = state.copyWith(step: step.clamp(0, 5));
  }

  void next() {
    final err = state.validateCurrentStep();
    if (err != null) return;
    if (state.step < 5) state = state.copyWith(step: state.step + 1);
  }

  void back() {
    if (state.step > 0) state = state.copyWith(step: state.step - 1);
  }

  String? validate() => state.validateCurrentStep();

  void updateIdea({
    String? name,
    String? problem,
    String? target,
    String? level,
  }) {
    state = state.copyWith(
      projectName: name,
      problem: problem,
      targetAudience: target,
      currentLevel: level,
    );
  }

  void setMembers(List<OnboardingMember> members) {
    state = state.copyWith(members: members);
  }

  void updateMemberHours(int index, int hours) {
    final list = [...state.members];
    if (index < 0 || index >= list.length) return;
    list[index] = list[index].copyWith(weeklyHours: hours.clamp(1, 40));
    state = state.copyWith(members: list);
  }

  void setStages(List<OnboardingStage> stages) {
    state = state.copyWith(stages: stages);
  }

  void updatePact({
    String? roles,
    String? decisions,
    String? departure,
    bool? reviewed,
  }) {
    state = state.copyWith(
      rolesAndShares: roles,
      decisionRules: decisions,
      departureRules: departure,
      pactReviewed: reviewed,
    );
  }

  Future<Result<List<OnboardingStage>>> generateRoadmap() async {
    return Result.guard(() async {
      final gen = _ref.read(generationServiceProvider);
      final draft = await gen.generateRoadmap(
        projectName: state.projectName,
        problem: state.problem,
        targetAudience: state.targetAudience,
        currentLevel: state.currentLevel,
      );
      final lines = draft.content
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty && RegExp(r'^\d+\.').hasMatch(l))
          .toList();
      final stages = lines.map((line) {
        final cleaned = line.replaceFirst(RegExp(r'^\d+\.\s*'), '');
        final parts = cleaned.split('—');
        return OnboardingStage(
          name: parts.first.trim(),
          objective: parts.length > 1 ? parts.sublist(1).join('—').trim() : '',
        );
      }).toList();
      if (stages.isEmpty) {
        return const [
          OnboardingStage(name: 'Idée', objective: 'Formaliser le problème.'),
          OnboardingStage(name: 'Problème validé', objective: 'Valider auprès des utilisateurs.'),
          OnboardingStage(name: 'Solution et prototype', objective: 'Construire un prototype testable.'),
          OnboardingStage(name: 'Premiers utilisateurs', objective: 'Onboarder des pilotes.'),
          OnboardingStage(name: 'Premiers revenus', objective: 'Premières transactions payantes.'),
          OnboardingStage(name: 'Structuration et croissance', objective: "Formaliser l'équipe et les process."),
        ];
      }
      state = state.copyWith(stages: stages);
      return stages;
    }, fallback: 'La génération de la feuille de route a échoué.');
  }

  Future<Result<String>> createProject() async {
    final validation = state.validateCurrentStep();
    if (validation != null) return Failure(validation);
    if (state.projectName.trim().isEmpty || state.members.isEmpty) {
      return const Failure('Données incomplètes pour créer le projet.');
    }
    return Result.guard(() async {
      final clock = _ref.read(clockProvider);
      final now = clock.now();
      final projectId = _uuid.v4();
      final stageIds = <String>[];
      final stageRepo = _ref.read(stageRepositoryProvider);
      final stagesToSave = <Stage>[];
      for (var i = 0; i < state.stages.length; i++) {
        final id = _uuid.v4();
        stageIds.add(id);
        stagesToSave.add(Stage(
          id: id,
          projectId: projectId,
          order: i + 1,
          name: state.stages[i].name,
          objective: state.stages[i].objective,
          status: i == 0 ? StageStatus.inProgress : StageStatus.upcoming,
        ));
      }
      if (stagesToSave.isEmpty) {
        final id = _uuid.v4();
        stageIds.add(id);
        stagesToSave.add(Stage(
          id: id,
          projectId: projectId,
          order: 1,
          name: 'Idée',
          objective: state.problem,
          status: StageStatus.inProgress,
        ));
      }
      const defaultPass = [
        "Problème et cible décrits, besoins de l'étape listés",
        'Entretiens réalisés et résumés',
        'Prototype montré à des utilisateurs',
        'Usage réel observé et retours notés',
        'Première vente enregistrée',
        'Entreprise formalisée, objectifs et budget suivis',
      ];
      for (var i = 0; i < stagesToSave.length; i++) {
        final pass = i < defaultPass.length ? defaultPass[i] : '';
        stagesToSave[i] = stagesToSave[i].copyWith(passCondition: pass);
      }
      await stageRepo.saveAll(stagesToSave);
      final project = Project(
        id: projectId,
        name: state.projectName.trim(),
        problem: state.problem.trim(),
        targetAudience: state.targetAudience.trim(),
        currentStageId: stageIds.first,
        createdAt: now,
      );
      await _ref.read(projectRepositoryProvider).save(project);
      final memberRepo = _ref.read(memberRepositoryProvider);
      final memberIds = <String>[];
      for (var i = 0; i < state.members.length; i++) {
        final m = state.members[i];
        final mid = _uuid.v4();
        memberIds.add(mid);
        await memberRepo.save(Member(
          id: mid,
          projectId: projectId,
          name: m.name.trim(),
          email: m.email.trim(),
          role: m.role.trim().isEmpty ? 'membre' : m.role.trim(),
          weeklyHours: m.weeklyHours,
          avatarColorIndex: i % 3,
        ));
      }
      final firstStageId = stageIds.first;
      final needRepo = _ref.read(needRepositoryProvider);
      final starterNeeds = <Need>[
        Need(
          id: _uuid.v4(),
          parentType: NeedParentType.stage,
          parentId: firstStageId,
          category: NeedCategory.document,
          label: 'Problème écrit en une phrase claire',
          status: state.problem.trim().isEmpty ? NeedStatus.missing : NeedStatus.available,
        ),
        Need(
          id: _uuid.v4(),
          parentType: NeedParentType.stage,
          parentId: firstStageId,
          category: NeedCategory.document,
          label: 'Cible (qui souffre du problème) décrite',
          status: state.targetAudience.trim().isEmpty ? NeedStatus.missing : NeedStatus.available,
        ),
        Need(
          id: _uuid.v4(),
          parentType: NeedParentType.stage,
          parentId: firstStageId,
          category: NeedCategory.personOrSkill,
          label: 'Au moins 2 membres avec heures déclarées',
          status: state.members.length >= 2 ? NeedStatus.available : NeedStatus.missing,
        ),
        Need(
          id: _uuid.v4(),
          parentType: NeedParentType.stage,
          parentId: firstStageId,
          category: NeedCategory.contact,
          label: '3 personnes de la cible à contacter',
          status: NeedStatus.missing,
          howToObtain: 'Réseau, associations, marchés locaux',
        ),
      ];
      for (final n in starterNeeds) {
        await needRepo.save(n);
      }
      final pactSummary = StringBuffer()
        ..writeln('Rôles et parts: ${state.rolesAndShares.trim()}')
        ..writeln('Décisions: ${state.decisionRules.trim()}')
        ..writeln('Départ: ${state.departureRules.trim()}')
        ..writeln('Relu par: ${state.members.map((m) => m.name.trim()).join(', ')}');
      await _ref.read(journalRepositoryProvider).add(JournalEntry(
            id: _uuid.v4(),
            kind: JournalKind.decision,
            title: "Pacte d'équipe",
            summary: pactSummary.toString(),
            linkedEntityType: 'pact',
            linkedEntityId: projectId,
            occurredAt: now,
          ));
      await _ref.read(journalRepositoryProvider).add(JournalEntry(
            id: _uuid.v4(),
            kind: JournalKind.decision,
            title: 'Projet créé',
            summary: '${project.name} — feuille de route (${stagesToSave.length} étapes), ${memberIds.length} membre(s), besoins initiaux sur l\'étape 1',
            occurredAt: now,
          ));
      return projectId;
    }, fallback: 'La création du projet a échoué. Réessayez.');
  }

  void reset() {
    state = const OnboardingDraft();
  }
}
