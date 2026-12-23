import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class FiveWhysSession extends Equatable {
  const FiveWhysSession({
    required this.id,
    required this.problem,
    required this.whys,
    this.rootCause,
    this.generatedTaskId,
  });

  final String id;
  final String problem;
  final List<String> whys;
  final String? rootCause;
  final String? generatedTaskId;

  @override
  List<Object?> get props => [id, problem, whys, rootCause, generatedTaskId];
}

class DesignThinkingSession extends Equatable {
  const DesignThinkingSession({
    required this.id,
    required this.phase,
    required this.contentByPhase,
  });

  final String id;
  final DesignThinkingPhase phase;
  final Map<String, String> contentByPhase;

  @override
  List<Object?> get props => [id, phase, contentByPhase];
}

class PitchVersion extends Equatable {
  const PitchVersion({
    required this.id,
    required this.text,
    required this.slidePlan,
    required this.createdAt,
  });

  final String id;
  final String text;
  final List<String> slidePlan;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, text, slidePlan, createdAt];
}

class Pitch extends Equatable {
  const Pitch({
    required this.id,
    required this.kind,
    required this.durationSeconds,
    required this.versions,
    this.projectId,
  });

  final String id;
  /// Project owning this pitch; null for unassigned legacy records.
  final String? projectId;
  final PitchKind kind;
  final int durationSeconds;
  final List<PitchVersion> versions;

  @override
  List<Object?> get props => [id, projectId, kind, durationSeconds, versions];
}
