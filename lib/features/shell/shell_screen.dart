import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../shared/chrome/address_bar.dart';
import '../../shared/chrome/app_command_bar.dart';
import '../../shared/chrome/app_menu_bar.dart';
import '../../shared/chrome/app_status_bar.dart';
import '../../shared/chrome/app_tree_view.dart';
import '../../shared/chrome/document_tabs.dart';
import '../../shared/chrome/resizable_panes.dart';
import '../../shared/feedback/inline_banner.dart';
import '../../shared/feedback/empty_state.dart';
import '../../shared/shared.dart';
import '../home/home_screen.dart';
import '../week/week_screen.dart';
import '../documents/documents_screen.dart';
import '../journal/journal_screen.dart';
import '../initiatives/initiatives_screen.dart';
import '../team/team_screen.dart';
import '../workshops/bmc/bmc_screen.dart';
import '../workshops/five_whys/five_whys_screen.dart';
import '../settings/settings_screen.dart';
import '../pitches/pitches_screen.dart';
import '../dossiers/dossiers_screen.dart';
import '../finances/finances_screen.dart';
import '../workshops/design_thinking/design_thinking_screen.dart';
import '../roadmap/roadmap_screen.dart';

/// Main application shell — Windows-style desktop frame.
class ShellScreen extends ConsumerStatefulWidget {
  const ShellScreen({super.key, this.initialTabId = 'home', this.initialTabLabel = 'Accueil'});

  final String initialTabId;
  final String initialTabLabel;

  @override
  ConsumerState<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<ShellScreen> {
  String? _selectedNavId = 'home';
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
    _tabs.add(DocumentTabData(id: widget.initialTabId, label: widget.initialTabLabel));
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final result = await Result.guard(() async {
      final project = await ref.read(projectRepositoryProvider).getCurrent();
      if (project == null) {
        // Attempt to leave empty state — demo seed may not have run
        throw const AppException('error.notFound',
            details: 'Aucun projet chargé. Utilisez « Recharger les données ».');
      }
      return project;
    }, fallback: 'Impossible de charger le projet.');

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
        badge: s.status == StageStatus.completed ? '✓' : null,
        children: isCurrent
            ? [
                TreeNode(id: 'stage_${s.id}_needs', label: 'Besoins'),
                TreeNode(id: 'stage_${s.id}_tasks', label: 'Tâches'),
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
        ],
      ),
      TreeNode(
          id: 'documents',
          label: AppStrings.documents,
          icon: AppIcons.documents),
      TreeNode(
          id: 'dossiers',
          label: 'Dossiers',
          icon: AppIcons.documents),
      TreeNode(id: 'journal', label: AppStrings.journal, icon: AppIcons.journal),
      TreeNode(
        id: 'team',
        label: AppStrings.team,
        icon: AppIcons.team,
        children: [
          TreeNode(id: 'members', label: 'Membres'),
          TreeNode(id: 'pact', label: 'Pacte'),
          TreeNode(id: 'decisions', label: 'Décisions'),
          TreeNode(id: 'network', label: 'Réseau'),
        ],
      ),
      TreeNode(
          id: 'finances',
          label: AppStrings.finances,
          icon: AppIcons.finances),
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
                onPressed: () => _safeAction('Nouveau projet')),
            MenuEntry(
                label: 'Exporter le parcours (PDF)',
                onPressed: () => _safeAction('Export PDF')),
            MenuEntry.separator,
            MenuEntry(
                label: 'Paramètres',
                onPressed: () => _openTab('settings', AppStrings.settings)),
            MenuEntry(
                label: 'Quitter',
                shortcut: 'Alt+F4',
                onPressed: () => _safeAction('Quitter')),
          ],
        ),
        MenuBarItem(
          label: 'Édition',
          accelerator: 'E',
          items: const [
            MenuEntry(label: 'Annuler', shortcut: 'Ctrl+Z'),
            MenuEntry(label: 'Rétablir', shortcut: 'Ctrl+Y'),
            MenuEntry.separator,
            MenuEntry(label: 'Rechercher', shortcut: 'Ctrl+F'),
          ],
        ),
        MenuBarItem(
          label: 'Affichage',
          accelerator: 'A',
          items: [
            MenuEntry(
              label: 'Volet de navigation',
              shortcut: 'Ctrl+B',
              checked: _navVisible,
              onPressed: () => setState(() => _navVisible = !_navVisible),
            ),
            MenuEntry(label: 'Barre d\'état', checked: true),
            MenuEntry.separator,
            MenuEntry(label: 'Zoom avant', shortcut: 'Ctrl+='),
            MenuEntry(label: 'Zoom arrière', shortcut: 'Ctrl+-'),
            MenuEntry(label: 'Zoom normal', shortcut: 'Ctrl+0'),
          ],
        ),
        MenuBarItem(
          label: 'Projet',
          accelerator: 'P',
          items: [
            MenuEntry(
                label: 'Nouvelle tâche',
                shortcut: 'Ctrl+N',
                onPressed: () => _safeAction('Nouvelle tâche')),
            MenuEntry(
                label: 'Planifier la semaine',
                onPressed: () => _safeAction('Planifier')),
            MenuEntry(
                label: 'Point hebdomadaire',
                onPressed: () => _safeAction('Point hebdo')),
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
          ],
        ),
        MenuBarItem(
          label: 'Aide',
          accelerator: 'H',
          items: const [
            MenuEntry(label: 'Raccourcis clavier', shortcut: 'F1'),
            MenuEntry(label: 'À propos'),
          ],
        ),
      ];

  void _safeAction(String name) {
    try {
      AppToast.show(context, message: '$name — bientôt disponible');
    } catch (e) {
      // Overlay may be unavailable during teardown
      debugPrint('Toast failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectRepositoryProvider).watchCurrent();

    return StreamBuilder<Project?>(
      stream: projectAsync,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: InlineBanner(
                isError: true,
                message: 'Erreur de chargement : ${snapshot.error}',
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
                // Adaptive nav: icons only below 900, drawer mental model below
                final navMode = width < 900
                    ? _NavMode.drawer
                    : (width < 1100 ? _NavMode.icons : _NavMode.full);
                final showNav =
                    _navVisible && navMode != _NavMode.drawer ||
                        (_navVisible && navMode == _NavMode.drawer);

                final navPane = Container(
                  color: AppColors.chromeSurface,
                  width: navMode == _NavMode.icons
                      ? AppSizes.navCollapsed
                      : null,
                  child: AppTreeView(
                    nodes: tree,
                    selectedId: _selectedNavId,
                    onSelect: (node) {
                      _openTab(node.id, node.label);
                    },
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
                            if (_activeTabId != null &&
                                _activeTabId != 'home')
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
                            label: 'Nouvelle tâche',
                            icon: AppIcons.add,
                            onPressed: () => _safeAction('Nouvelle tâche'),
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
                              tooltip: 'Rechercher (Ctrl+K)',
                              onPressed: () => _safeAction('Recherche'),
                            ),
                            AppIconButton(
                              icon: AppIcons.notification,
                              tooltip: 'Notifications',
                              onPressed: () => _safeAction('Notifications'),
                            ),
                            AppIconButton(
                              icon: AppIcons.user,
                              tooltip: 'Profil',
                              onPressed: () => _safeAction('Profil'),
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
                                  if (showNav &&
                                      navMode == _NavMode.icons)
                                    SizedBox(
                                      width: AppSizes.navCollapsed,
                                      child: navPane,
                                    ),
                                  Expanded(child: content),
                                ],
                              ),
                      ),
                      AppStatusBar(
                        left: Text(
                          project == null
                              ? AppStrings.offline
                              : AppStrings.syncUpToDate,
                        ),
                        center: Text(
                          project == null
                              ? '—'
                              : 'Étape ${_stageNumber(project, stages)} sur ${stages.length} · Semaine ${_weekNumber()}',
                        ),
                        right: const Text('100 %'),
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
            'Créez votre premier projet pour commencer à organiser votre feuille de route et votre équipe.',
        actionLabel: 'Créer mon projet',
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
    if (id == 'team' || id == 'members' || id == 'pact' || id == 'decisions' || id == 'network') {
      final tab = switch (id) {
        'members' => 0,
        'pact' => 2,
        'network' => 3,
        'decisions' => 2,
        _ => 0,
      };
      return TeamScreen(initialTab: tab);
    }
    if (id == 'initiatives' || id.contains('_init')) {
      return const InitiativesScreen();
    }
    if (id == 'workshops') {
      return WorkshopsHubScreen(onOpen: _openTab);
    }
    if (id == 'settings') return const SettingsScreen();
    if (id == 'bmc') return const BmcScreen();
    if (id == '5w') return const FiveWhysScreen();
    if (id == 'pitches') return const PitchesScreen();
    if (id == 'dossiers' || id == 'export') return const DossiersScreen();
    if (id == 'finances') return const FinancesScreen();
    if (id == 'dt') return const DesignThinkingScreen();


    final label = _tabs
        .firstWhere(
          (t) => t.id == id,
          orElse: () => DocumentTabData(id: id, label: id),
        )
        .label;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.title),
              const SizedBox(height: AppSpace.sm),
              Text(
                '${project.name} — ${project.problem}',
                style: AppText.body.copyWith(color: AppColors.ink600),
              ),
              const SizedBox(height: AppSpace.xl),
              Text(
                'Contenu de l\'espace « $label » (prompt suivant).',
                style: AppText.ui.copyWith(color: AppColors.ink500),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _stageNumber(Project project, List<Stage> stages) {
    final idx =
        stages.indexWhere((s) => s.id == project.currentStageId);
    return idx >= 0 ? stages[idx].order : 0;
  }

  int _weekNumber() {
    final now = DateTime.now();
    final start = DateTime(now.year);
    return ((now.difference(start).inDays) / 7).floor() + 1;
  }
}

enum _NavMode { full, icons, drawer }
