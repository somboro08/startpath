import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class Contact extends Equatable {
  const Contact({
    required this.id,
    required this.name,
    required this.status,
    this.projectId,
    this.organization,
    this.roleTitle,
    this.channel,
    this.sourceInitiativeId,
    this.nextFollowUp,
    this.notes,
  });

  final String id;
  /// Project owning this contact; null only for legacy unassigned records.
  final String? projectId;
  final String name;
  final String? organization;
  final String? roleTitle;
  final String? channel;
  final ContactStatus status;
  final String? sourceInitiativeId;
  final DateTime? nextFollowUp;
  final String? notes;

  Contact copyWith({
    String? id,
    String? name,
    String? projectId,
    String? organization,
    String? roleTitle,
    String? channel,
    ContactStatus? status,
    String? sourceInitiativeId,
    DateTime? nextFollowUp,
    String? notes,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      projectId: projectId ?? this.projectId,
      organization: organization ?? this.organization,
      roleTitle: roleTitle ?? this.roleTitle,
      channel: channel ?? this.channel,
      status: status ?? this.status,
      sourceInitiativeId: sourceInitiativeId ?? this.sourceInitiativeId,
      nextFollowUp: nextFollowUp ?? this.nextFollowUp,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        projectId,
        name,
        organization,
        roleTitle,
        channel,
        status,
        sourceInitiativeId,
        nextFollowUp,
        notes,
      ];
}
