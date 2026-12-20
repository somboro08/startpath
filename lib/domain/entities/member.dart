import 'package:equatable/equatable.dart';

class MemberPause extends Equatable {
  const MemberPause({
    required this.start,
    required this.expectedReturn,
    this.reason,
  });

  final DateTime start;
  final DateTime expectedReturn;
  final String? reason;

  @override
  List<Object?> get props => [start, expectedReturn, reason];
}

class Member extends Equatable {
  const Member({
    required this.id,
    required this.projectId,
    required this.name,
    required this.email,
    required this.role,
    required this.weeklyHours,
    this.pause,
    this.avatarColorIndex = 0,
  });

  final String id;
  final String projectId;
  final String name;
  final String email;
  final String role;
  final int weeklyHours;
  final MemberPause? pause;
  final int avatarColorIndex;

  bool get isOnPause => pause != null;

  Member copyWith({
    String? id,
    String? projectId,
    String? name,
    String? email,
    String? role,
    int? weeklyHours,
    MemberPause? pause,
    bool clearPause = false,
    int? avatarColorIndex,
  }) {
    return Member(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      weeklyHours: weeklyHours ?? this.weeklyHours,
      pause: clearPause ? null : (pause ?? this.pause),
      avatarColorIndex: avatarColorIndex ?? this.avatarColorIndex,
    );
  }

  @override
  List<Object?> get props =>
      [id, projectId, name, email, role, weeklyHours, pause, avatarColorIndex];
}
