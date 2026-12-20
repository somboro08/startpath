import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class Need extends Equatable {
  const Need({
    required this.id,
    required this.parentType,
    required this.parentId,
    required this.category,
    required this.label,
    required this.status,
    this.ownerId,
    this.howToObtain,
    this.dueDate,
  });

  final String id;
  final NeedParentType parentType;
  final String parentId;
  final NeedCategory category;
  final String label;
  final NeedStatus status;
  final String? ownerId;
  final String? howToObtain;
  final DateTime? dueDate;

  bool get isMissing => status == NeedStatus.missing;
  bool get isAvailable => status == NeedStatus.available;

  Need copyWith({
    String? id,
    NeedParentType? parentType,
    String? parentId,
    NeedCategory? category,
    String? label,
    NeedStatus? status,
    String? ownerId,
    String? howToObtain,
    DateTime? dueDate,
  }) {
    return Need(
      id: id ?? this.id,
      parentType: parentType ?? this.parentType,
      parentId: parentId ?? this.parentId,
      category: category ?? this.category,
      label: label ?? this.label,
      status: status ?? this.status,
      ownerId: ownerId ?? this.ownerId,
      howToObtain: howToObtain ?? this.howToObtain,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        parentType,
        parentId,
        category,
        label,
        status,
        ownerId,
        howToObtain,
        dueDate,
      ];
}
