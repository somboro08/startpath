import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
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
    if (err != null) return; // caller should read validation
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
    list[index] = list[index].copyWith(weeklyHours: hours.clamp(1, 40).toInt());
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
        // Fallback default 6 stages
        return const [
          OnboardingStage(
              name: 'Idée', objective: 'Formaliser le problème.'),
          OnboardingStage(
              name: 'Problème validé',
              objective: 'Valider auprès des utilisateurs.'),
          OnboardingStage(
              name: 'Solution et prototype',
              objective: 'Construire un prototype testable.'),
          OnboardingStage(
              name: 'Premiers utilisateurs',
              objective: 'Onboarder des pilotes.'),
          OnboardingStage(
              name: 'Premiers revenus',
              objective: 'Premières transactions payantes.'),
          OnboardingStage(
              name: 'Structuration et croissance',
              objective: 'Formaliser l\'équipe et les process.'),
        ];
      }
      state = state.copyWith(stages: stages);
      return stages;
    }, fallback: 'La génération de la feuille de route a échoué.');
  }

  /// Persist project, members, stages, pact — returns project id or failure.
  Future<Result<String>> createProject() async {
    final validation = state.validateCurrentStep();
    if (validation != null) {
      return Failure(validation);
    }
    if (state.projectName.trim().isEmpty || state.members.isEmpty) {
      return const Failure('Données incomplètes pour créer le projet.');
    }

    return Result.guard(() async {
      final clock = _ref.read(clockProvider);
      final now = clock.now();
      final projectId = _uuid.v4();
      final stageIds = <String>[];

      // Stages first to know currentStageId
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
      // If no stages generated, create default one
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

      await stageRepo.saveAll(stagesToSave);

      final project = Project(
        id: projectId,
        name: state.projectName.trim(),
        problem: state.problem.trim(),
        targetAudience: state.targetAudience.trim(),
        currentStageId: stageIds.first,
        createdAt: now,
        pactRolesAndShares: state.rolesAndShares.trim(),
        pactDecisionRules: state.decisionRules.trim(),
        pactDepartureRules: state.departureRules.trim(),
        pactReviewed: state.pactReviewed,
      );
      await _ref.read(projectRepositoryProvider).save(project);

      final memberRepo = _ref.read(memberRepositoryProvider);
      for (var i = 0; i < state.members.length; i++) {
        final m = state.members[i];
        await memberRepo.save(Member(
          id: _uuid.v4(),
          projectId: projectId,
          name: m.name.trim(),
          email: m.email.trim(),
          role: m.role.trim().isEmpty ? 'membre' : m.role.trim(),
          weeklyHours: m.weeklyHours,
          avatarColorIndex: i % 3,
        ));
      }

      // Journal entry
      await _ref.read(journalRepositoryProvider).add(JournalEntry(
            id: _uuid.v4(),
            kind: JournalKind.decision,
            title: 'Projet créé',
            summary: '${project.name} — feuille de route initialisée',
            occurredAt: now,
          ));

      return projectId;
    }, fallback: 'La création du projet a échoué. Réessayez.');
  }

  void reset() {
    state = const OnboardingDraft();
  }
}
