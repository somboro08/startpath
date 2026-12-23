import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../shared/shared.dart';
import '../home/home_screen.dart';
import '../week/week_screen.dart';
import '../documents/documents_screen.dart';
import '../journal/journal_screen.dart';
import '../initiatives/initiatives_screen.dart';
import '../team/team_screen.dart';
import '../workshops/bmc/bmc_screen.dart';
import '../workshops/five_whys/five_whys_screen.dart';
import '../workshops/workshop_archive_screen.dart';
import '../memory/project_memory_screen.dart';
import '../settings/settings_screen.dart';
import '../pitches/pitches_screen.dart';
import '../dossiers/dossiers_screen.dart';
import '../finances/finances_screen.dart';
import '../workshops/design_thinking/design_thinking_screen.dart';
import '../roadmap/roadmap_screen.dart';

class ShellScreen extends ConsumerStatefulWidget {
  const ShellScreen({
    super.key,
    this.initialTabId = 'home',
    this.initialTabLabel = 'Accueil',
  });

  final String initialTabId;
  final String initialTabLabel;

  @override
  ConsumerState<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<ShellScreen> {
  String? _selectedNavId;
  final List<DocumentTabData> _tabs = [];
  String? _activeTabId;
  double _navWidth = AppSizes.navDefault;
  bool _navVisible = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _selectedNavId = widget.initialTabId;
    _activeTabId = widget.initialTabId;
    _tabs.add(
        DocumentTabData(id: widget.initialTabId, label: widget.initialTabLabel));
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  /// Empty SQLite is valid — show create-project empty state, not an error.
  Future<void> _bootstrap() async {
    final result = await Result.guard(() async {
      return ref.read(projectRepositoryProvider).getCurrent();
    }, fallback: 'Impossible de lire la base locale.');

    if (!mounted) return;
    result.when(
      success: (_) => setState(() => _loadError = null),
      failure: (msg, _) => setState(() => _loadError = msg),
    );
  }

  void _openTab(String id, String label) {
    setState(() {
      if (!_tabs.any((t) => t.id == id)) {
        _tabs.add(DocumentTabData(id: id, label: label));
      }
      _activeTabId = id;
      _selectedNavId = id;
    });
  }

  void _closeTab(String id) {
    setState(() {
      _tabs.removeWhere((t) => t.id == id);
      if (_activeTabId == id) {
        _activeTabId = _tabs.isNotEmpty ? _tabs.last.id : null;
      }
    });
  }

  List<TreeNode> _buildTree(Project? project, List<Stage> stages) {
    TreeNode stageNode(Stage s) {
      final isCurrent = project?.currentStageId == s.id;
      return TreeNode(
        id: 'stage_${s.id}',
        label: '${s.order}. ${s.name}',
        isCurrent: isCurrent,
        badge: s.status == StageStatus.completed ? '\u2713' : null,
        children: isCurrent
            ? [
                TreeNode(id: 'stage_${s.id}_needs', label: 'Besoins'),
                TreeNode(id: 'stage_${s.id}_tasks', label: 'Taches'),
                TreeNode(id: 'stage_${s.id}_init', label: 'Initiatives'),
              ]
            : const [],
      );
    }

    return [
      TreeNode(id: 'home', label: AppStrings.home, icon: AppIcons.home),
      TreeNode(
        id: 'roadmap',
        label: AppStrings.roadmap,
        icon: AppIcons.roadmap,
        children: stages.map(stageNode).toList(),
      ),
      TreeNode(
        id: 'workshops',
        label: AppStrings.workshops,
        icon: AppIcons.workshops,
        children: [
          TreeNode(id: 'bmc', label: 'Business Model Canvas'),
          TreeNode(id: 'pitches', label: 'Pitchs'),
          TreeNode(id: 'dt', label: 'Design thinking'),
          TreeNode(id: '5w', label: '5 pourquoi'),
          TreeNode(id: 'workshop_archive', label: 'Sessions enregistrées'),
        ],
      ),
      TreeNode(
          id: 'documents', label: AppStrings.documents, icon: AppIcons.documents),
      TreeNode(id: 'dossiers', label: 'Dossiers', icon: AppIcons.documents),
      TreeNode(id: 'journal', label: AppStrings.journal, icon: AppIcons.journal),
      TreeNode(id: 'memory', label: 'Mémoire du projet', icon: AppIcons.idea),
      TreeNode(
        id: 'team',
        label: AppStrings.team,
        icon: AppIcons.team,
        children: [
          TreeNode(id: 'members', label: 'Membres'),
          TreeNode(id: 'pact', label: 'Pacte'),
          TreeNode(id: 'decisions', label: 'Decisions'),
          TreeNode(id: 'network', label: 'Reseau'),
        ],
      ),
      TreeNode(
          id: 'finances', label: AppStrings.finances, icon: AppIcons.finances),
      TreeNode(id: 'settings', label: AppStrings.settings, icon: AppIcons.settings),
    ];
  }

  List<MenuBarItem> get _menus => [
        MenuBarItem(
          label: 'Fichier',
          accelerator: 'F',
          items: [
            MenuEntry(
              label: 'Nouveau projet',
              shortcut: 'Ctrl+Shift+N',
              onPressed: () => context.go('/onboarding'),
            ),
            MenuEntry(
              label: 'Exporter le parcours (PDF)',
              onPressed: () => _openTab('dossiers', 'Dossiers'),
            ),
            MenuEntry.separator,
            MenuEntry(
              label: 'Parametres',
              onPressed: () => _openTab('settings', AppStrings.settings),
            ),
            MenuEntry(
              label: 'Quitter',
              shortcut: 'Alt+F4',
              onPressed: () => AppToast.show(
                context,
                message: 'Fermez la fenetre pour quitter',
              ),
            ),
          ],
        ),
        MenuBarItem(
          label: 'Projet',
          accelerator: 'P',
          items: [
            MenuEntry(
              label: 'Nouvelle tache',
              shortcut: 'Ctrl+N',
              onPressed: _newTask,
            ),
            MenuEntry(
              label: 'Planifier la semaine',
              onPressed: () => _openTab('week', 'Ma semaine'),
            ),
            MenuEntry(
              label: 'Point hebdomadaire',
              onPressed: () => _openTab('week', 'Ma semaine'),
            ),
          ],
        ),
        MenuBarItem(
          label: 'Ateliers',
          items: [
            MenuEntry(
                label: 'Business Model Canvas',
                onPressed: () => _openTab('bmc', 'BMC')),
            MenuEntry(
                label: 'Pitchs',
                onPressed: () => _openTab('pitches', 'Pitchs')),
            MenuEntry(
                label: '5 pourquoi',
                onPressed: () => _openTab('5w', '5 pourquoi')),
            MenuEntry(
                label: 'Design thinking',
                onPressed: () => _openTab('dt', 'Design thinking')),
          ],
        ),
        MenuBarItem(
          label: 'Aide',
          accelerator: 'H',
          items: [
            MenuEntry(label: 'Raccourcis', onPressed: _showShortcuts),
            MenuEntry(label: 'A propos', onPressed: _showAbout),
          ],
        ),
      ];

  Future<void> _newTask() async {
    final project = await ref.read(projectRepositoryProvider).getCurrent();
    if (project == null) {
      if (mounted) context.go('/onboarding');
      return;
    }
    final titleCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouvelle tache'),
        content: TextField(
          controller: titleCtrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Titre'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Creer')),
        ],
      ),
    );
    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
      final result = await Result.guard(() async {
        await ref.read(taskRepositoryProvider).save(Task(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              stageId: project.currentStageId,
              title: titleCtrl.text.trim(),
              status: TaskStatus.todo,
              origin: TaskOrigin.created,
            ));
      }, fallback: 'Creation impossible');
      if (mounted) {
        result.when(
          success: (_) {
            AppToast.show(context, message: 'Tache enregistree');
            _openTab('roadmap', AppStrings.roadmap);
          },
          failure: (m, _) => AppToast.show(context, message: m),
        );
      }
    }
    titleCtrl.dispose();
  }

  void _showShortcuts() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Raccourcis'),
        content: const Text(
            'Ctrl+N \u2014 Nouvelle tache\nCtrl+Shift+N \u2014 Nouveau projet'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pilotage'),
        content: const Text(
            'Stockage local SQLite (startpath.sqlite).\nVersion 0.1.0'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final syncService = ref.watch(syncServiceProvider);
    final projectAsync = ref.watch(projectRepositoryProvider).watchCurrent();

    return StreamBuilder<Project?>(
      stream: projectAsync,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: InlineBanner(
                isError: true,
                message: 'Erreur base locale : ${snapshot.error}',
                actions: [
                  AppButton(
                    label: AppStrings.retry,
                    variant: AppButtonVariant.secondary,
                    onPressed: _bootstrap,
                  ),
                ],
              ),
            ),
          );
        }

        final project = snapshot.data;
        final stagesStream = project != null
            ? ref.watch(stageRepositoryProvider).watchByProject(project.id)
            : Stream<List<Stage>>.value(const []);

        return StreamBuilder<List<Stage>>(
          stream: stagesStream,
          builder: (context, stageSnap) {
            final stages = stageSnap.data ?? const [];
            final tree = _buildTree(project, stages);

            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final navMode = width < 900
                    ? _NavMode.drawer
                    : (width < 1100 ? _NavMode.icons : _NavMode.full);
                final showNav = _navVisible;

                final navPane = Container(
                  color: AppColors.chromeSurface,
                  width:
                      navMode == _NavMode.icons ? AppSizes.navCollapsed : null,
                  child: AppTreeView(
                    nodes: tree,
                    selectedId: _selectedNavId,
                    onSelect: (node) => _openTab(node.id, node.label),
                    initiallyExpanded: {
                      'roadmap',
                      for (final s in stages)
                        if (project?.currentStageId == s.id) 'stage_${s.id}',
                    },
                  ),
                );

                final content = Column(
                  children: [
                    DocumentTabs(
                      tabs: _tabs,
                      activeId: _activeTabId,
                      onSelect: (id) => setState(() {
                        _activeTabId = id;
                        _selectedNavId = id;
                      }),
                      onClose: _closeTab,
                    ),
                    if (_loadError != null)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: InlineBanner(
                          isError: true,
                          message: _loadError!,
                          actions: [
                            AppButton(
                              label: AppStrings.retry,
                              variant: AppButtonVariant.discrete,
                              onPressed: _bootstrap,
                            ),
                          ],
                        ),
                      ),
                    Expanded(child: _buildContent(project, stages)),
                  ],
                );

                return Scaffold(
                  backgroundColor: AppColors.contentSurface,
                  body: Column(
                    children: [
                      AppMenuBar(menus: _menus),
                      AppCommandBar(
                        leading: AddressBar(
                          segments: [
                            BreadcrumbSegment(
                              label: project?.name ?? 'Projet',
                              onTap: () => _openTab('home', AppStrings.home),
                            ),
                            if (_activeTabId != null && _activeTabId != 'home')
                              BreadcrumbSegment(
                                label: _tabs
                                    .firstWhere(
                                      (t) => t.id == _activeTabId,
                                      orElse: () => DocumentTabData(
                                          id: '', label: _activeTabId ?? ''),
                                    )
                                    .label,
                              ),
                          ],
                          canBack: false,
                          canForward: false,
                        ),
                        commands: [
                          CommandBarItem(
                            id: 'new_task',
                            label: 'Nouvelle tache',
                            icon: AppIcons.add,
                            onPressed: _newTask,
                          ),
                          CommandBarItem(
                            id: 'plan',
                            label: 'Planifier',
                            icon: AppIcons.calendar,
                            onPressed: () => _openTab('week', 'Ma semaine'),
                          ),
                          CommandBarItem(
                            id: 'refresh',
                            label: 'Actualiser',
                            icon: AppIcons.search,
                            onPressed: _bootstrap,
                          ),
                        ],
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIconButton(
                              icon: AppIcons.search,
                              tooltip: 'Journal',
                              onPressed: () => _openTab('journal', 'Journal'),
                            ),
                            AppIconButton(
                              icon: AppIcons.user,
                              tooltip: 'Parametres',
                              onPressed: () =>
                                  _openTab('settings', AppStrings.settings),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: showNav && navMode == _NavMode.full
                            ? ResizablePanes(
                                initialLeftWidth: _navWidth,
                                minLeft: AppSizes.navMin,
                                maxLeft: AppSizes.navMax,
                                minRight: 480,
                                onLeftWidthChanged: (w) => _navWidth = w,
                                left: navPane,
                                right: content,
                              )
                            : Row(
                                children: [
                                  if (showNav && navMode == _NavMode.icons)
                                    SizedBox(
                                      width: AppSizes.navCollapsed,
                                      child: navPane,
                                    ),
                                  Expanded(child: content),
                                ],
                              ),
                      ),
                      StreamBuilder<SyncState>(
                        stream: syncService.state,
                        initialData: syncService.current,
                        builder: (context, syncSnapshot) {
                          final syncState = syncSnapshot.data ?? syncService.current;
                          final status = syncState == SyncState.offline
                              ? 'Hors ligne · ${syncService.pendingCount} en attente'
                              : syncService.pendingCount > 0
                                  ? '${syncService.pendingCount} opération(s) en attente'
                                  : 'Données locales à jour';
                          return AppStatusBar(
                            left: Text(project == null ? 'SQLite local · aucun projet' : status),
                            center: Text(
                              project == null
                                  ? '\u2014'
                                  : 'Etape ${_stageNumber(project, stages)} / ${stages.length}',
                            ),
                            right: const Text('local'),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildContent(Project? project, List<Stage> stages) {
    if (project == null) {
      return EmptyState(
        title: 'Aucun projet',
        message:
            'Creez votre projet. Les donnees sont enregistrees en local (SQLite).',
        actionLabel: 'Creer mon projet',
        onAction: () => context.go('/onboarding'),
      );
    }

    final id = _activeTabId ?? 'home';
    if (id == 'home') return const HomeScreen();
    if (id == 'roadmap' || id.startsWith('stage_')) {
      return const RoadmapScreen();
    }
    if (id == 'week' || id == 'ma_semaine') return const WeekScreen();
    if (id == 'documents') return const DocumentsScreen();
    if (id == 'journal') return const JournalScreen();
    if (id == 'memory') return const ProjectMemoryScreen();
    if (id == 'workshop_archive') return const WorkshopArchiveScreen();
    if (id == 'team' ||
        id == 'members' ||
        id == 'pact' ||
        id == 'decisions' ||
        id == 'network') {
      final tab = switch (id) {
        'members' => 0,
        'pact' => 2,
        'decisions' => 2,
        'network' => 3,
        _ => 0,
      };
      return TeamScreen(initialTab: tab);
    }
    if (id == 'initiatives' || id.contains('_init')) {
      return const InitiativesScreen();
    }
    if (id == 'workshops') return WorkshopsHubScreen(onOpen: _openTab);
    if (id == 'settings') return const SettingsScreen();
    if (id == 'bmc') return const BmcScreen();
    if (id == '5w') return const FiveWhysScreen();
    if (id == 'pitches') return const PitchesScreen();
    if (id == 'dossiers' || id == 'export') return const DossiersScreen();
    if (id == 'finances') return const FinancesScreen();
    if (id == 'dt') return const DesignThinkingScreen();

    return Center(child: Text('Ecran: $id', style: AppText.ui));
  }

  int _stageNumber(Project project, List<Stage> stages) {
    final idx = stages.indexWhere((s) => s.id == project.currentStageId);
    return idx >= 0 ? stages[idx].order : 0;
  }
}

enum _NavMode { full, icons, drawer }
