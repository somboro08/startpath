import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/features/onboarding/onboarding_state.dart';

void main() {
  group('OnboardingDraft validation', () {
    test('step 1 requires name and problem', () {
      const d = OnboardingDraft(step: 1);
      expect(d.validateCurrentStep(), isNotNull);

      final ok = d.copyWith(
        projectName: 'AgriLink',
        problem: 'Accès marché',
      );
      expect(ok.validateCurrentStep(), isNull);
    });

    test('step 2 requires at least one member', () {
      const d = OnboardingDraft(step: 2);
      expect(d.validateCurrentStep(), isNotNull);

      final ok = d.copyWith(
        members: [const OnboardingMember(name: 'Léa')],
      );
      expect(ok.validateCurrentStep(), isNull);
    });

    test('step 3 hours between 1 and 40', () {
      final d = OnboardingDraft(
        step: 3,
        members: [const OnboardingMember(name: 'A', weeklyHours: 0)],
      );
      expect(d.validateCurrentStep(), isNotNull);

      final ok = d.copyWith(
        members: [const OnboardingMember(name: 'A', weeklyHours: 5)],
      );
      expect(ok.validateCurrentStep(), isNull);
    });

    test('step 5 requires pact review', () {
      const d = OnboardingDraft(step: 5, pactReviewed: false);
      expect(d.validateCurrentStep(), isNotNull);
      final reviewed = d.copyWith(
        rolesAndShares: 'Coordination : Léa ; technique : Marc',
        decisionRules: 'consensus',
        pactReviewed: true,
      );
      expect(reviewed.validateCurrentStep(), isNull);
    });
  });
}
