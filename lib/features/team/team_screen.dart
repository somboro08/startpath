import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/clock.dart';
import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../domain/rules/business_rules.dart';
import '../../shared/shared.dart';
import '../../shared/scaffolds/form_window_scaffold.dart';

const _uuid = Uuid();

class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> {
  late int _tab;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  Future<void> _invite() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final hoursCtrl = TextEditingController(text: '5');
    var hours = 5;

    final project = await ref.read(projectRepositoryProvider).getCurrent();
    if (!mounted) return;
    if (project == null) {
      setState(() => _error = 'Aucun projet.');
      return;
    }

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return Dialog(
              child: FormWindowScaffold(
                title: 'Ajouter un membre',
                submitLabel: 'Ajouter le membre',
                onSubmit: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) {
                    return const Failure('Le nom est obligatoire.');
                  }
                  return Result.guard(() async {
                    await ref.read(memberRepositoryProvider).save(Member(
                          id: _uuid.v4(),
                          projectId: project.id,
                          name: name,
                          email: emailCtrl.text.trim(),
                          role: roleCtrl.text.trim().isEmpty
                              ? 'membre'
                              : roleCtrl.text.trim(),
                          weeklyHours: hours,
                          avatarColorIndex:
                              DateTime.now().millisecond % 3,
                        ));
                  }, fallback: 'Ajout du membre impossible.');
                },
                child: Column(
                  children: [
                    AppTextField(
                        controller: nameCtrl, label: 'Nom', hint: 'Prénom Nom'),
                    const SizedBox(height: 12),
                    AppTextField(
                        controller: emailCtrl,
                        label: 'E-mail',
                        hint: 'optionnel'),
                    const SizedBox(height: 12),
                    AppTextField(
                        controller: roleCtrl,
                        label: 'Rôle',
                        hint: 'produit, tech…'),
                    const SizedBox(height: 12),
                    Text(
                      'Le membre sera enregistré dans l’équipe locale de ce projet.',
                      style: AppText.caption.copyWith(color: AppColors.ink500),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Heures / semaine',
                      controller: hoursCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        hours = (int.tryParse(v) ?? 5).clamp(1, 40).toInt();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    emailCtrl.dispose();
    roleCtrl.dispose();
    hoursCtrl.dispose();

    if (result != null && mounted) {
      result.when(
        success: (_) {
          setState(() => _error = null);
          AppToast.show(context, message: 'Membre ajouté à l’équipe');
        },
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  Future<void> _editMember(Member member) async {
    final nameCtrl = TextEditingController(text: member.name);
    final emailCtrl = TextEditingController(text: member.email);
    final roleCtrl = TextEditingController(text: member.role);
    final hoursCtrl = TextEditingController(text: '${member.weeklyHours}');
    var hours = member.weeklyHours;

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) => Dialog(
        child: FormWindowScaffold(
          title: 'Modifier le membre',
          submitLabel: 'Enregistrer',
          onSubmit: () async {
            final name = nameCtrl.text.trim();
            if (name.isEmpty) return const Failure('Le nom est obligatoire.');
            return Result.guard(() async {
              await ref.read(memberRepositoryProvider).save(member.copyWith(
                    name: name,
                    email: emailCtrl.text.trim(),
                    role: roleCtrl.text.trim().isEmpty
                        ? 'membre'
                        : roleCtrl.text.trim(),
                    weeklyHours: hours,
                  ));
            }, fallback: 'Modification impossible.');
          },
          child: Column(
            children: [
              AppTextField(controller: nameCtrl, label: 'Nom'),
              const SizedBox(height: 12),
              AppTextField(
                controller: emailCtrl,
                label: 'E-mail',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              AppTextField(controller: roleCtrl, label: 'Rôle'),
              const SizedBox(height: 12),
              AppTextField(
                controller: hoursCtrl,
                label: 'Heures / semaine',
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  hours = (int.tryParse(value) ?? member.weeklyHours)
                      .clamp(1, 40)
                      .toInt();
                },
              ),
            ],
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    emailCtrl.dispose();
    roleCtrl.dispose();
    hoursCtrl.dispose();

    if (result != null && mounted) {
      result.when(
        success: (_) => AppToast.show(context, message: 'Membre mis à jour'),
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  Future<void> _deleteMember(Member member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Retirer ce membre ?'),
        content: Text(
          '« ${member.name} » sera retiré de l’équipe. Ses tâches seront conservées sans responsable ; le journal restera intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final result = await Result.guard(() async {
      final taskRepository = ref.read(taskRepositoryProvider);
      final assignedTasks = (await taskRepository.listAll())
          .where((task) => task.assigneeId == member.id);
      for (final task in assignedTasks) {
        await taskRepository.save(task.copyWith(clearAssignee: true));
      }
      await ref.read(memberRepositoryProvider).delete(member.id);
    }, fallback: 'Retrait du membre impossible.');
    if (!mounted) return;
    result.when(
      success: (_) => AppToast.show(context, message: 'Membre retiré'),
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _addContact() async {
    final nameCtrl = TextEditingController();
    final orgCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    var status = ContactStatus.toContact;

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return Dialog(
              child: FormWindowScaffold(
                title: 'Nouveau contact',
                submitLabel: 'Créer',
                onSubmit: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) {
                    return const Failure('Le nom est obligatoire.');
                  }
                  return Result.guard(() async {
                    await ref.read(contactRepositoryProvider).save(Contact(
                          id: _uuid.v4(),
                          name: name,
                          organization: orgCtrl.text.trim().isEmpty
                              ? null
                              : orgCtrl.text.trim(),
                          roleTitle: roleCtrl.text.trim().isEmpty
                              ? null
                              : roleCtrl.text.trim(),
                          status: status,
                          channel: 'téléphone',
                        ));
                  }, fallback: 'Création du contact impossible.');
                },
                child: Column(
                  children: [
                    AppTextField(controller: nameCtrl, label: 'Nom'),
                    const SizedBox(height: 12),
                    AppTextField(
                        controller: orgCtrl, label: 'Organisation'),
                    const SizedBox(height: 12),
                    AppTextField(controller: roleCtrl, label: 'Rôle'),
                    const SizedBox(height: 12),
                    AppSelect<ContactStatus>(
                      label: 'Statut',
                      value: status,
                      items: ContactStatus.values,
                      itemLabel: _contactStatusLabel,
                      onChanged: (v) {
                        if (v != null) setLocal(() => status = v);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    orgCtrl.dispose();
    roleCtrl.dispose();

    if (result != null && mounted) {
      result.when(
        success: (_) {
          setState(() => _error = null);
          AppToast.show(context, message: 'Contact créé');
        },
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: AppTabs(
            tabs: const ['Membres', 'Charge', 'Pacte', 'Réseau'],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: InlineBanner(isError: true, message: _error!),
          ),
        Expanded(
          child: switch (_tab) {
            0 => _MembersTab(
              onInvite: _invite,
              onEdit: _editMember,
              onDelete: _deleteMember,
            ),
            1 => const _LoadTab(),
            2 => const _PactTab(),
            _ => _NetworkTab(onAdd: _addContact),
          },
        ),
      ],
    );
  }
}

String _contactStatusLabel(ContactStatus s) => switch (s) {
      ContactStatus.toContact => 'À contacter',
      ContactStatus.contacted => 'Contacté',
      ContactStatus.discussing => 'En discussion',
      ContactStatus.engaged => 'Engagé',
    };

class _MembersTab extends ConsumerWidget {
  const _MembersTab({
    required this.onInvite,
    required this.onEdit,
    required this.onDelete,
  });
  final VoidCallback onInvite;
  final ValueChanged<Member> onEdit;
  final ValueChanged<Member> onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<Project?>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent(),
      builder: (context, projectSnap) {
        final project = projectSnap.data;
        if (project == null) {
          return const EmptyState(
            title: 'Aucun projet',
            message: 'Chargez un projet.',
          );
        }
        return StreamBuilder<List<Member>>(
          stream: ref
              .watch(memberRepositoryProvider)
              .watchByProject(project.id),
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(
                child: InlineBanner(
                  isError: true,
                  message: 'Membres indisponibles.',
                ),
              );
            }
            final members = snap.data;
            if (members == null) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: AppSkeletonText(lines: 3),
              );
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: AppButton(
                      label: 'Inviter un membre',
                      variant: AppButtonVariant.dark,
                      icon: AppIcons.add,
                      onPressed: onInvite,
                    ),
                  ),
                ),
                Expanded(
                  child: members.isEmpty
                      ? EmptyState(
                          title: 'Aucun membre',
                          message: 'Invitez le premier coéquipier.',
                          actionLabel: 'Inviter',
                          onAction: onInvite,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: members.length,
                          itemBuilder: (context, i) {
                            final m = members[i];
                            return AppCard(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  AppAvatar(
                                    name: m.name,
                                    colorIndex: m.avatarColorIndex,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(m.name, style: AppText.uiStrong),
                                        Text(
                                          '${m.role} · ${m.weeklyHours} h/sem'
                                          '${m.isOnPause ? ' · en pause' : ''}',
                                          style: AppText.caption.copyWith(
                                              color: AppColors.ink500),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Modifier le membre',
                                    onPressed: () => onEdit(m),
                                    icon: const Icon(Icons.edit_outlined, size: 18),
                                  ),
                                  IconButton(
                                    tooltip: 'Retirer le membre',
                                    onPressed: () => onDelete(m),
                                    icon: const Icon(Icons.person_remove_outlined, size: 18),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _LoadTab extends ConsumerWidget {
  const _LoadTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<Project?>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent(),
      builder: (context, projectSnap) {
        final project = projectSnap.data;
        if (project == null) {
          return const SizedBox.shrink();
        }
        return StreamBuilder<List<Member>>(
          stream: ref
              .watch(memberRepositoryProvider)
              .watchByProject(project.id),
          builder: (context, memberSnap) {
            final members = memberSnap.data ?? const [];
            return StreamBuilder<List<Task>>(
              stream: Stream.fromFuture(
                ref.read(taskRepositoryProvider).listAll(),
              ),
              builder: (context, taskSnap) {
                final tasks = taskSnap.data ?? const [];
                final weekStart = startOfWeek(DateTime.now());

                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text('Charge de la semaine', style: AppText.heading),
                    const SizedBox(height: 12),
                    for (final m in members) ...[
                      Builder(builder: (context) {
                        final committed = tasks
                            .where((t) =>
                                t.assigneeId == m.id &&
                                t.weekStart != null &&
                                t.weekStart!
                                        .difference(weekStart)
                                        .inDays
                                        .abs() <
                                    2)
                            .toList();
                        final load = computeWeeklyLoad(
                          member: m,
                          committedTasks: committed,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${m.name} — ${load.engagedHours.toStringAsFixed(1)} / ${load.availableHours.toStringAsFixed(0)} h'
                                '${load.isOverloaded ? ' (surcharge)' : ''}',
                                style: AppText.ui,
                              ),
                              const SizedBox(height: 4),
                              AppProgressBar(
                                value: load.ratio.clamp(0.0, 1.0),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

class _PactTab extends ConsumerStatefulWidget {
  const _PactTab();

  @override
  ConsumerState<_PactTab> createState() => _PactTabState();
}

class _PactTabState extends ConsumerState<_PactTab> {
  final _rolesCtrl = TextEditingController();
  final _decisionsCtrl = TextEditingController();
  final _departureCtrl = TextEditingController();
  String? _loadedProjectId;
  bool _reviewed = false;
  bool _saving = false;

  @override
  void dispose() {
    _rolesCtrl.dispose();
    _decisionsCtrl.dispose();
    _departureCtrl.dispose();
    super.dispose();
  }

  void _loadProject(Project project) {
    if (_loadedProjectId == project.id) return;
    _loadedProjectId = project.id;
    _rolesCtrl.text = project.pactRolesAndShares;
    _decisionsCtrl.text = project.pactDecisionRules;
    _departureCtrl.text = project.pactDepartureRules;
    _reviewed = project.pactReviewed;
  }

  Future<void> _save(Project project) async {
    setState(() => _saving = true);
    final result = await Result.guard(() async {
      final updated = project.copyWith(
        pactRolesAndShares: _rolesCtrl.text.trim(),
        pactDecisionRules: _decisionsCtrl.text.trim(),
        pactDepartureRules: _departureCtrl.text.trim(),
        pactReviewed: _reviewed,
      );
      await ref.read(projectRepositoryProvider).save(updated);
      await ref.read(journalRepositoryProvider).add(JournalEntry(
            id: _uuid.v4(),
            kind: JournalKind.decision,
            title: 'Pacte d\'équipe mis à jour',
            summary: 'Rôles, règles de décision et règles de départ',
            linkedEntityType: 'project',
            linkedEntityId: project.id,
            occurredAt: ref.read(clockProvider).now(),
          ));
    }, fallback: 'Enregistrement du pacte impossible.');
    if (!mounted) return;
    setState(() => _saving = false);
    result.when(
      success: (_) => AppToast.show(context, message: 'Pacte enregistré'),
      failure: (msg, _) => AppToast.show(context, message: msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Project?>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: InlineBanner(
              isError: true,
              message: 'Pacte indisponible.',
            ),
          );
        }
        final project = snapshot.data;
        if (project == null) {
          return const EmptyState(
            title: 'Aucun projet',
            message: 'Chargez un projet pour consulter son pacte.',
          );
        }
        _loadProject(project);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Pacte d\'équipe', style: AppText.title),
                const SizedBox(height: 8),
                Text(
                  'Un cadre de collaboration à relire et mettre à jour ensemble. Ce document n\'a pas de valeur juridique ; faites-le valider si nécessaire.',
                  style: AppText.caption.copyWith(color: AppColors.ink500),
                ),
                const SizedBox(height: 20),
                AppTextArea(
                  controller: _rolesCtrl,
                  label: '1. Rôles et parts',
                  hint: 'Responsabilités, périmètres, répartition éventuelle des parts…',
                  minLines: 3,
                  maxLines: 7,
                ),
                const SizedBox(height: 16),
                AppTextArea(
                  controller: _decisionsCtrl,
                  label: '2. Règles de décision',
                  hint: 'Consensus, majorité, arbitrage, décisions réservées…',
                  minLines: 2,
                  maxLines: 5,
                ),
                const SizedBox(height: 16),
                AppTextArea(
                  controller: _departureCtrl,
                  label: '3. Départ ou indisponibilité d’un membre',
                  hint: 'Préavis, transfert des responsabilités, accès et continuité…',
                  minLines: 2,
                  maxLines: 5,
                ),
                const SizedBox(height: 12),
                AppCheckbox(
                  value: _reviewed,
                  label: 'Le pacte a été relu par les membres concernés',
                  onChanged: (value) => setState(() => _reviewed = value ?? false),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton(
                    label: 'Enregistrer le pacte',
                    variant: AppButtonVariant.primary,
                    loading: _saving,
                    onPressed: _saving ? null : () => _save(project),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NetworkTab extends ConsumerStatefulWidget {
  const _NetworkTab({required this.onAdd});
  final VoidCallback onAdd;

  @override
  ConsumerState<_NetworkTab> createState() => _NetworkTabState();
}

class _NetworkTabState extends ConsumerState<_NetworkTab> {
  String? _selectedId;

  Future<void> _setStatus(Contact c, ContactStatus status) async {
    final result = await Result.guard(() async {
      await ref.read(contactRepositoryProvider).save(
            c.copyWith(status: status),
          );
    }, fallback: 'Mise à jour impossible.');
    if (!mounted) return;
    result.when(
      success: (_) {},
      failure: (msg, _) {
        AppToast.show(context, message: msg);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Contact>>(
      stream: ref.watch(contactRepositoryProvider).watchAll(),
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(
            child: InlineBanner(
              isError: true,
              message: 'Contacts indisponibles.',
            ),
          );
        }
        final contacts = snap.data;
        if (contacts == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: AppSkeletonText(lines: 3),
          );
        }

        final selected = contacts.cast<Contact?>().firstWhere(
              (c) => c?.id == _selectedId,
              orElse: () => contacts.isNotEmpty ? contacts.first : null,
            );

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerRight,
                child: AppButton(
                  label: 'Nouveau contact',
                  variant: AppButtonVariant.dark,
                  icon: AppIcons.add,
                  onPressed: widget.onAdd,
                ),
              ),
            ),
            Expanded(
              child: contacts.isEmpty
                  ? EmptyState(
                      title: 'Aucun contact',
                      message: 'Les personnes rencontrées apparaîtront ici.',
                      actionLabel: 'Nouveau contact',
                      onAction: widget.onAdd,
                    )
                  : SplitListDetail(
                      list: AppListView<Contact>(
                        items: contacts,
                        selectedId: selected?.id,
                        idOf: (c) => c.id,
                        onSelect: (c) =>
                            setState(() => _selectedId = c.id),
                        itemBuilder: (context, c, sel) {
                          return Row(
                            children: [
                              Expanded(
                                child: Text(c.name,
                                    style: AppText.ui,
                                    overflow: TextOverflow.ellipsis),
                              ),
                              Text(
                                _contactStatusLabel(c.status),
                                style: AppText.caption
                                    .copyWith(color: AppColors.ink500),
                              ),
                            ],
                          );
                        },
                      ),
                      detail: selected == null
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(selected.name, style: AppText.title),
                                  if (selected.organization != null)
                                    Text(selected.organization!,
                                        style: AppText.ui),
                                  if (selected.roleTitle != null)
                                    Text(selected.roleTitle!,
                                        style: AppText.caption),
                                  const SizedBox(height: 16),
                                  Text('Statut', style: AppText.heading),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    children: [
                                      for (final s in ContactStatus.values)
                                        AppChip(
                                          label: _contactStatusLabel(s),
                                          selected: selected.status == s,
                                          onTap: () =>
                                              _setStatus(selected, s),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
