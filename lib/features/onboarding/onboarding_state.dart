import 'package:equatable/equatable.dart';

/// Draft state for the 6-step onboarding assistant. Persisted locally.
class OnboardingDraft extends Equatable {
  const OnboardingDraft({
    this.step = 0,
    this.projectName = '',
    this.problem = '',
    this.targetAudience = '',
    this.currentLevel = 'juste une idée',
    this.members = const [],
    this.stages = const [],
    this.rolesAndShares = '',
    this.decisionRules = 'consensus',
    this.departureRules = '',
    this.pactReviewed = false,
  });

  final int step;
  final String projectName;
  final String problem;
  final String targetAudience;
  final String currentLevel;
  final List<OnboardingMember> members;
  final List<OnboardingStage> stages;
  final String rolesAndShares;
  final String decisionRules;
  final String departureRules;
  final bool pactReviewed;

  OnboardingDraft copyWith({
    int? step,
    String? projectName,
    String? problem,
    String? targetAudience,
    String? currentLevel,
    List<OnboardingMember>? members,
    List<OnboardingStage>? stages,
    String? rolesAndShares,
    String? decisionRules,
    String? departureRules,
    bool? pactReviewed,
  }) {
    return OnboardingDraft(
      step: step ?? this.step,
      projectName: projectName ?? this.projectName,
      problem: problem ?? this.problem,
      targetAudience: targetAudience ?? this.targetAudience,
      currentLevel: currentLevel ?? this.currentLevel,
      members: members ?? this.members,
      stages: stages ?? this.stages,
      rolesAndShares: rolesAndShares ?? this.rolesAndShares,
      decisionRules: decisionRules ?? this.decisionRules,
      departureRules: departureRules ?? this.departureRules,
      pactReviewed: pactReviewed ?? this.pactReviewed,
    );
  }

  /// Inline validation for the current step. Returns null if OK.
  String? validateCurrentStep() {
    switch (step) {
      case 1: // idea
        if (projectName.trim().isEmpty) return 'Le nom du projet est obligatoire.';
        if (problem.trim().isEmpty) return 'Décrivez le problème.';
        return null;
      case 2: // team
        if (members.isEmpty) return 'Ajoutez au moins un membre.';
        return null;
      case 3: // hours
        for (final m in members) {
          if (m.weeklyHours < 1 || m.weeklyHours > 40) {
            return 'Les heures de ${m.name} doivent être entre 1 et 40.';
          }
        }
        return null;
      case 5: // pact
        if (rolesAndShares.trim().isEmpty) {
          return 'Indiquez les rôles et parts (même brièvement).';
        }
        if (decisionRules.trim().isEmpty) {
          return 'Indiquez les règles de décision.';
        }
        if (!pactReviewed) return 'Cochez la case de relecture du pacte.';
        return null;
      default:
        return null;
    }
  }

  @override
  List<Object?> get props => [
        step,
        projectName,
        problem,
        targetAudience,
        currentLevel,
        members,
        stages,
        rolesAndShares,
        decisionRules,
        departureRules,
        pactReviewed,
      ];
}

class OnboardingMember extends Equatable {
  const OnboardingMember({
    required this.name,
    this.email = '',
    this.role = '',
    this.weeklyHours = 5,
  });

  final String name;
  final String email;
  final String role;
  final int weeklyHours;

  OnboardingMember copyWith({
    String? name,
    String? email,
    String? role,
    String? weeklyHours,
  }) {
    return OnboardingMember(
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      weeklyHours: weeklyHours ?? this.weeklyHours,
    );
  }

  @override
  List<Object?> get props => [name, email, role, weeklyHours];
}

class OnboardingStage extends Equatable {
  const OnboardingStage({
    required this.name,
    required this.objective,
  });

  final String name;
  final String objective;

  @override
  List<Object?> get props => [name, objective];
}
