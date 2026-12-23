import 'dart:convert';

import '../../core/windows/ui_state.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';

String _iso(DateTime? value) => value?.toIso8601String() ?? '';
DateTime? _date(Object? value) =>
    value == null || value == '' ? null : DateTime.parse(value.toString());
T _enum<T extends Enum>(List<T> values, Object? value, T fallback) =>
    values.firstWhere((item) => item.name == value, orElse: () => fallback);
List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).map((e) => e.toString()).toList();
Map<String, String> _stringMap(Object? value) =>
    (value as Map<String, dynamic>? ?? const {})
        .map((k, v) => MapEntry(k, v.toString()));

/// Explicit, versionable JSON mapping for domain objects. No reflection and no
/// reliance on generated serializers: payloads remain stable across restarts.
Map<String, dynamic> encodeEntity(Object value) {
  if (value is Project) {
    return {'id': value.id, 'name': value.name, 'problem': value.problem,
      'targetAudience': value.targetAudience, 'currentStageId': value.currentStageId,
      'createdAt': _iso(value.createdAt),
      'pactRolesAndShares': value.pactRolesAndShares,
      'pactDecisionRules': value.pactDecisionRules,
      'pactDepartureRules': value.pactDepartureRules,
      'pactReviewed': value.pactReviewed};
  }
  if (value is Member) {
    return {'id': value.id, 'projectId': value.projectId, 'name': value.name,
      'email': value.email, 'role': value.role, 'weeklyHours': value.weeklyHours,
      'avatarColorIndex': value.avatarColorIndex, 'pause': value.pause == null ? null : {
        'start': _iso(value.pause!.start), 'expectedReturn': _iso(value.pause!.expectedReturn),
        'reason': value.pause!.reason}};
  }
  if (value is Stage) {
    return {'id': value.id, 'projectId': value.projectId, 'order': value.order,
      'name': value.name, 'objective': value.objective, 'status': value.status.name,
      'passCondition': value.passCondition};
  }
  if (value is Need) {
    return {'id': value.id, 'parentType': value.parentType.name, 'parentId': value.parentId,
      'category': value.category.name, 'label': value.label, 'status': value.status.name,
      'ownerId': value.ownerId, 'howToObtain': value.howToObtain, 'dueDate': _iso(value.dueDate)};
  }
  if (value is Task) {
    return {'id': value.id, 'stageId': value.stageId, 'initiativeId': value.initiativeId,
      'assigneeId': value.assigneeId, 'title': value.title, 'note': value.note,
      'status': value.status.name, 'origin': value.origin.name,
      'estimateMinutes': value.estimateMinutes, 'weekStart': _iso(value.weekStart),
      'blockedReason': value.blockedReason, 'priority': value.priority.name,
      'dueDate': _iso(value.dueDate), 'dependsOnTaskIds': value.dependsOnTaskIds};
  }
  if (value is Commitment) {
    return {'id': value.id, 'memberId': value.memberId, 'weekStart': _iso(value.weekStart),
      'taskIds': value.taskIds};
  }
  if (value is Proof) {
    return {'id': value.id, 'taskId': value.taskId, 'kind': value.kind.name,
      'content': value.content, 'createdAt': _iso(value.createdAt)};
  }
  if (value is JournalEntry) {
    return {'id': value.id, 'kind': value.kind.name, 'title': value.title,
      'summary': value.summary, 'projectId': value.projectId, 'linkedEntityType': value.linkedEntityType,
      'linkedEntityId': value.linkedEntityId, 'occurredAt': _iso(value.occurredAt)};
  }
  if (value is Initiative) {
    return {'id': value.id, 'stageId': value.stageId, 'kind': value.kind.name,
      'title': value.title, 'date': _iso(value.date), 'why': value.why, 'how': value.how,
      'expectedBenefit': value.expectedBenefit, 'status': value.status.name,
      'outcomeBenefit': value.outcomeBenefit, 'progressImpact': value.progressImpact,
      'summary': value.summary, 'objective': value.objective,
      'targetValue': value.targetValue, 'actualValue': value.actualValue,
      'metricUnit': value.metricUnit, 'priorityScore': value.priorityScore,
      'strategicFitScore': value.strategicFitScore, 'effortScore': value.effortScore};
  }
  if (value is Contact) {
    return {'id': value.id, 'projectId': value.projectId, 'name': value.name, 'organization': value.organization,
      'roleTitle': value.roleTitle, 'channel': value.channel, 'status': value.status.name,
      'sourceInitiativeId': value.sourceInitiativeId, 'nextFollowUp': _iso(value.nextFollowUp),
      'notes': value.notes};
  }
  if (value is Document) {
    return {'id': value.id, 'stageId': value.stageId, 'projectId': value.projectId, 'name': value.name, 'kind': value.kind,
      'createdBy': value.createdBy, 'description': value.description, 'tags': value.tags,
      'linkedTaskId': value.linkedTaskId, 'linkedInitiativeId': value.linkedInitiativeId,
      'updatedAt': _iso(value.updatedAt), 'archivedAt': _iso(value.archivedAt),
      'versions': value.versions.map((v) => {'id': v.id, 'createdAt': _iso(v.createdAt),
        'label': v.label, 'contentPath': v.contentPath, 'fileName': v.fileName,
        'mimeType': v.mimeType, 'sizeBytes': v.sizeBytes, 'checksum': v.checksum,
        'notes': v.notes}).toList(),
      'recipients': value.recipients.map((r) => {'name': r.name, 'sentAt': _iso(r.sentAt),
        'note': r.note}).toList()};
  }
  if (value is BmcVersion) {
    return {'id': value.id, 'projectId': value.projectId, 'createdAt': _iso(value.createdAt),
      'label': value.label, 'blocks': value.blocks.map((b) =>
        {'key': b.key, 'text': b.text, 'status': b.status.name}).toList()};
  }
  if (value is Pitch) {
    return {'id': value.id, 'projectId': value.projectId, 'kind': value.kind.name, 'durationSeconds': value.durationSeconds,
      'versions': value.versions.map((v) => {'id': v.id, 'text': v.text,
        'slidePlan': v.slidePlan, 'createdAt': _iso(v.createdAt)}).toList()};
  }
  if (value is WorkshopSession) {
    return {'id': value.id, 'projectId': value.projectId, 'kind': value.kind.name,
      'title': value.title, 'summary': value.summary, 'content': value.content,
      'createdAt': _iso(value.createdAt), 'linkedTaskId': value.linkedTaskId};
  }
  if (value is ProjectMemoryEntry) {
    return {'id': value.id, 'projectId': value.projectId, 'kind': value.kind.name,
      'title': value.title, 'content': value.content, 'context': value.context,
      'tags': value.tags, 'relatedEntityType': value.relatedEntityType,
      'relatedEntityId': value.relatedEntityId, 'createdAt': _iso(value.createdAt),
      'updatedAt': _iso(value.updatedAt)};
  }
  if (value is Dossier) {
    return {'id': value.id, 'projectId': value.projectId, 'kind': value.kind.name, 'targetName': value.targetName,
      'deadline': _iso(value.deadline), 'sections': value.sections,
      'sourceEntries': value.sourceEntries};
  }
  if (value is Transaction) {
    return {'id': value.id, 'kind': value.kind.name, 'amountMinor': value.amountMinor,
      'currency': value.currency, 'stageId': value.stageId, 'memberId': value.memberId,
      'projectId': value.projectId, 'note': value.note, 'occurredAt': _iso(value.occurredAt)};
  }
  if (value is UiState) return value.toJson();
  throw ArgumentError('Unsupported local entity: ${value.runtimeType}');
}

Object decodeEntity(String type, String payload) {
  final j = jsonDecode(payload) as Map<String, dynamic>;
  switch (type) {
    case 'project':
      return Project(id: j['id'] as String, name: j['name'] as String,
        problem: j['problem'] as String, targetAudience: j['targetAudience'] as String,
        currentStageId: j['currentStageId'] as String, createdAt: _date(j['createdAt'])!,
        pactRolesAndShares: j['pactRolesAndShares'] as String? ?? '',
        pactDecisionRules: j['pactDecisionRules'] as String? ?? 'consensus',
        pactDepartureRules: j['pactDepartureRules'] as String? ?? '',
        pactReviewed: j['pactReviewed'] as bool? ?? false);
    case 'member':
      final pause = j['pause'] as Map<String, dynamic>?;
      return Member(id: j['id'] as String, projectId: j['projectId'] as String,
        name: j['name'] as String, email: j['email'] as String, role: j['role'] as String,
        weeklyHours: j['weeklyHours'] as int, avatarColorIndex: j['avatarColorIndex'] as int? ?? 0,
        pause: pause == null ? null : MemberPause(start: _date(pause['start'])!,
          expectedReturn: _date(pause['expectedReturn'])!, reason: pause['reason'] as String?));
    case 'stage':
      return Stage(id: j['id'] as String, projectId: j['projectId'] as String,
        order: j['order'] as int, name: j['name'] as String, objective: j['objective'] as String,
        status: _enum(StageStatus.values, j['status'], StageStatus.upcoming),
        passCondition: j['passCondition'] as String? ?? '');
    case 'need':
      return Need(id: j['id'] as String,
        parentType: _enum(NeedParentType.values, j['parentType'], NeedParentType.stage),
        parentId: j['parentId'] as String,
        category: _enum(NeedCategory.values, j['category'], NeedCategory.other),
        label: j['label'] as String,
        status: _enum(NeedStatus.values, j['status'], NeedStatus.missing),
        ownerId: j['ownerId'] as String?, howToObtain: j['howToObtain'] as String?,
        dueDate: _date(j['dueDate']));
    case 'task':
      return Task(id: j['id'] as String, stageId: j['stageId'] as String,
        initiativeId: j['initiativeId'] as String?, assigneeId: j['assigneeId'] as String?,
        title: j['title'] as String, note: j['note'] as String?,
        status: _enum(TaskStatus.values, j['status'], TaskStatus.todo),
        origin: _enum(TaskOrigin.values, j['origin'], TaskOrigin.created),
        estimateMinutes: j['estimateMinutes'] as int?, weekStart: _date(j['weekStart']),
        blockedReason: j['blockedReason'] as String?,
        priority: _enum(TaskPriority.values, j['priority'], TaskPriority.normal),
        dueDate: _date(j['dueDate']),
        dependsOnTaskIds: _strings(j['dependsOnTaskIds']));
    case 'commitment':
      return Commitment(id: j['id'] as String, memberId: j['memberId'] as String,
        weekStart: _date(j['weekStart'])!, taskIds: _strings(j['taskIds']));
    case 'proof':
      return Proof(id: j['id'] as String, taskId: j['taskId'] as String,
        kind: _enum(ProofKind.values, j['kind'], ProofKind.phrase),
        content: j['content'] as String, createdAt: _date(j['createdAt'])!);
    case 'journal':
      return JournalEntry(id: j['id'] as String,
        kind: _enum(JournalKind.values, j['kind'], JournalKind.decision),
        title: j['title'] as String, summary: j['summary'] as String,
        projectId: j['projectId'] as String?,
        linkedEntityType: j['linkedEntityType'] as String?,
        linkedEntityId: j['linkedEntityId'] as String?,
        occurredAt: _date(j['occurredAt'])!);
    case 'initiative':
      return Initiative(id: j['id'] as String, stageId: j['stageId'] as String,
        kind: _enum(InitiativeKind.values, j['kind'], InitiativeKind.organize),
        title: j['title'] as String, date: _date(j['date']), why: j['why'] as String?,
        how: j['how'] as String?, expectedBenefit: j['expectedBenefit'] as String?,
        status: _enum(InitiativeStatus.values, j['status'], InitiativeStatus.preparation),
        outcomeBenefit: j['outcomeBenefit'] as String?, progressImpact: j['progressImpact'] as String?,
        summary: j['summary'] as String?, objective: j['objective'] as String?,
        targetValue: (j['targetValue'] as num?)?.toDouble(),
        actualValue: (j['actualValue'] as num?)?.toDouble(),
        metricUnit: j['metricUnit'] as String?,
        priorityScore: j['priorityScore'] as int? ?? 3,
        strategicFitScore: j['strategicFitScore'] as int? ?? 3,
        effortScore: j['effortScore'] as int? ?? 3);
    case 'contact':
      return Contact(id: j['id'] as String, projectId: j['projectId'] as String?, name: j['name'] as String,
        organization: j['organization'] as String?, roleTitle: j['roleTitle'] as String?,
        channel: j['channel'] as String?,
        status: _enum(ContactStatus.values, j['status'], ContactStatus.toContact),
        sourceInitiativeId: j['sourceInitiativeId'] as String?,
        nextFollowUp: _date(j['nextFollowUp']), notes: j['notes'] as String?);
    case 'document':
      return Document(id: j['id'] as String, stageId: j['stageId'] as String?, projectId: j['projectId'] as String?,
        name: j['name'] as String, kind: j['kind'] as String, createdBy: j['createdBy'] as String,
        description: j['description'] as String? ?? '', tags: _strings(j['tags']),
        linkedTaskId: j['linkedTaskId'] as String?, linkedInitiativeId: j['linkedInitiativeId'] as String?,
        updatedAt: _date(j['updatedAt']), archivedAt: _date(j['archivedAt']),
        versions: (j['versions'] as List<dynamic>).map((v) {
          final m = v as Map<String, dynamic>;
          return DocumentVersion(id: m['id'] as String, createdAt: _date(m['createdAt'])!,
            label: m['label'] as String, contentPath: m['contentPath'] as String?,
            fileName: m['fileName'] as String?, mimeType: m['mimeType'] as String?,
            sizeBytes: m['sizeBytes'] as int?, checksum: m['checksum'] as String?,
            notes: m['notes'] as String?);
        }).toList(),
        recipients: (j['recipients'] as List<dynamic>).map((v) {
          final m = v as Map<String, dynamic>;
          return DocumentRecipient(name: m['name'] as String, sentAt: _date(m['sentAt'])!,
            note: m['note'] as String?);
        }).toList());
    case 'bmc':
      return BmcVersion(id: j['id'] as String, projectId: j['projectId'] as String,
        createdAt: _date(j['createdAt'])!, label: j['label'] as String,
        blocks: (j['blocks'] as List<dynamic>).map((v) {
          final m = v as Map<String, dynamic>;
          return BmcBlock(key: m['key'] as String, text: m['text'] as String,
            status: _enum(BmcBlockStatus.values, m['status'], BmcBlockStatus.hypothesis));
        }).toList());
    case 'pitch':
      return Pitch(id: j['id'] as String, projectId: j['projectId'] as String?,
        kind: _enum(PitchKind.values, j['kind'], PitchKind.thirtySeconds),
        durationSeconds: j['durationSeconds'] as int,
        versions: (j['versions'] as List<dynamic>).map((v) {
          final m = v as Map<String, dynamic>;
          return PitchVersion(id: m['id'] as String, text: m['text'] as String,
            slidePlan: _strings(m['slidePlan']), createdAt: _date(m['createdAt'])!);
        }).toList());
    case 'workshop':
      return WorkshopSession(id: j['id'] as String, projectId: j['projectId'] as String,
        kind: _enum(WorkshopKind.values, j['kind'], WorkshopKind.fiveWhys),
        title: j['title'] as String, summary: j['summary'] as String,
        content: _stringMap(j['content']), createdAt: _date(j['createdAt'])!,
        linkedTaskId: j['linkedTaskId'] as String?);
    case 'project_memory':
      return ProjectMemoryEntry(id: j['id'] as String, projectId: j['projectId'] as String,
        kind: _enum(ProjectMemoryKind.values, j['kind'], ProjectMemoryKind.learning),
        title: j['title'] as String, content: j['content'] as String,
        context: j['context'] as String?, tags: _strings(j['tags']),
        relatedEntityType: j['relatedEntityType'] as String?,
        relatedEntityId: j['relatedEntityId'] as String?,
        createdAt: _date(j['createdAt'])!, updatedAt: _date(j['updatedAt'])!);
    case 'dossier':
      return Dossier(id: j['id'] as String, projectId: j['projectId'] as String?,
        kind: _enum(DossierKind.values, j['kind'], DossierKind.program),
        targetName: j['targetName'] as String, deadline: _date(j['deadline'])!,
        sections: _stringMap(j['sections']), sourceEntries: _strings(j['sourceEntries']));
    case 'transaction':
      return Transaction(id: j['id'] as String,
        kind: _enum(TransactionKind.values, j['kind'], TransactionKind.expense),
        amountMinor: j['amountMinor'] as int, currency: j['currency'] as String,
        stageId: j['stageId'] as String?, memberId: j['memberId'] as String?,
        projectId: j['projectId'] as String?, note: j['note'] as String?, occurredAt: _date(j['occurredAt'])!);
    case 'ui_state':
      return UiState.fromJson(j);
    default:
      throw FormatException('Unknown local entity type: $type');
  }
}

String encodePayload(Object value) => jsonEncode(encodeEntity(value));
