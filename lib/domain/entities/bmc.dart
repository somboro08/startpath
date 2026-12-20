import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class BmcBlock extends Equatable {
  const BmcBlock({
    required this.key,
    required this.text,
    required this.status,
  });

  /// One of the nine BMC block keys.
  final String key;
  final String text;
  final BmcBlockStatus status;

  BmcBlock copyWith({String? key, String? text, BmcBlockStatus? status}) {
    return BmcBlock(
      key: key ?? this.key,
      text: text ?? this.text,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [key, text, status];
}

class BmcVersion extends Equatable {
  const BmcVersion({
    required this.id,
    required this.projectId,
    required this.createdAt,
    required this.label,
    required this.blocks,
  });

  final String id;
  final String projectId;
  final DateTime createdAt;
  final String label;
  final List<BmcBlock> blocks;

  static const List<String> blockKeys = [
    'keyPartners',
    'keyActivities',
    'keyResources',
    'valueProposition',
    'customerRelationships',
    'channels',
    'customerSegments',
    'costStructure',
    'revenueStreams',
  ];

  @override
  List<Object?> get props => [id, projectId, createdAt, label, blocks];
}
