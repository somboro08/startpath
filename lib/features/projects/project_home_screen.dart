import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../design/branding.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../shared/shared.dart';

/// Startup project catalog backed by the persistent SQLite database.
class ProjectHomeScreen extends ConsumerStatefulWidget {
  const ProjectHomeScreen({super.key});

  @override
  ConsumerState<ProjectHomeScreen> createState() => _ProjectHomeScreenState();
}

class _ProjectHomeScreenState extends ConsumerState<ProjectHomeScreen> {
  bool _retrying = false;
  String? _openingProjectId;

  Future<void> _retryDatabase() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    try {
      await initLocalDatabase();
      ref.invalidate(projectRepositoryProvider);
    } catch (error) {
      if (mounted) {
        AppToast.show(context, message: 'Base SQLite indisponible : $error');
      }
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  Future<void> _openProject(Project project) async {
    if (_openingProjectId != null) return;
    setState(() => _openingProjectId = project.id);
    try {
      await ref.read(projectRepositoryProvider).setCurrent(project.id);
      if (mounted) context.go('/shell');
    } catch (error) {
      if (mounted) {
        AppToast.show(context, message: 'Ouverture impossible : $error');
      }
    } finally {
      if (mounted) setState(() => _openingProjectId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final databaseError = databaseInitializationError;
    if (appDatabaseOrNull == null && databaseError != null) {
      return Scaffold(
        backgroundColor: AppColors.contentSurface,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(AppBranding.appName, style: AppText.display),
                  const SizedBox(height: AppSpace.lg),
                  InlineBanner(
                    isError: true,
                    message: 'Impossible d’ouvrir la base SQLite. '
                        'Aucune donnée ne sera enregistrée en mémoire temporaire. '
                        'Vérifiez le stockage de l’application puis réessayez. '
                        '$databaseError',
                  ),
                  const SizedBox(height: AppSpace.lg),
                  AppButton(
                    label: _retrying ? 'Vérification…' : 'Réessayer',
                    loading: _retrying,
                    expanded: true,
                    onPressed: _retrying ? null : _retryDatabase,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final stream = ref.watch(projectRepositoryProvider).watchAll();
    return Scaffold(
      backgroundColor: AppColors.contentSurface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.xl),
              child: StreamBuilder<List<Project>>(
                stream: stream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(AppBranding.appName, style: AppText.display),
                        const SizedBox(height: AppSpace.lg),
                        InlineBanner(
                          isError: true,
                          message: 'Erreur lors de la lecture des projets : '
                              '${snapshot.error}',
                        ),
                        const SizedBox(height: AppSpace.md),
                        AppButton(
                          label: 'Réessayer la lecture',
                          onPressed: () {
                            ref.invalidate(projectRepositoryProvider);
                            setState(() {});
                          },
                        ),
                      ],
                    );
                  }

                  if (!snapshot.hasData) {
                    return _buildLoading();
                  }

                  final projects = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(AppBranding.appName, style: AppText.display),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        'Retrouvez vos espaces de travail ou créez un nouveau projet.',
                        style: AppText.body.copyWith(color: AppColors.ink500),
                      ),
                      const SizedBox(height: AppSpace.xl),
                      AppButton(
                        label: 'Nouveau projet',
                        variant: AppButtonVariant.primary,
                        icon: AppIcons.add,
                        expanded: true,
                        onPressed: () => context.go('/onboarding'),
                      ),
                      const SizedBox(height: AppSpace.xl),
                      Row(
                        children: [
                          Expanded(
                            child: Text('Projets disponibles',
                                style: AppText.heading),
                          ),
                          Text(
                            projects.length.toString(),
                            style: AppText.caption.copyWith(
                                color: AppColors.ink500),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.md),
                      if (projects.isEmpty)
                        Expanded(
                          child: Center(
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(AppSpace.xl),
                              decoration: BoxDecoration(
                                color: AppColors.paper,
                                border: Border.all(color: AppColors.ink200),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.folder_open_outlined,
                                      size: 34, color: AppColors.ink400),
                                  const SizedBox(height: AppSpace.md),
                                  Text('Aucun projet enregistré',
                                      style: AppText.title),
                                  const SizedBox(height: AppSpace.sm),
                                  Text(
                                    'Les projets créés sur cet appareil '
                                    'apparaîtront ici.',
                                    textAlign: TextAlign.center,
                                    style: AppText.body.copyWith(
                                        color: AppColors.ink500),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: ListView.separated(
                            itemCount: projects.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpace.sm),
                            itemBuilder: (context, index) {
                              final project = projects[index];
                              final date = DateFormat.yMMMd('fr')
                                  .format(project.createdAt.toLocal());
                              final opening =
                                  _openingProjectId == project.id;
                              return Material(
                                color: AppColors.paper,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                child: InkWell(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  onTap: _openingProjectId == null
                                      ? () => _openProject(project)
                                      : null,
                                  child: Container(
                                    padding:
                                        const EdgeInsets.all(AppSpace.lg),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: AppColors.ink200),
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.md),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: AppColors.ink950,
                                            borderRadius:
                                                BorderRadius.circular(
                                                    AppRadius.sm),
                                          ),
                                          child: Text(
                                            project.name.isNotEmpty
                                                ? project.name[0].toUpperCase()
                                                : 'P',
                                            style: AppText.uiStrong.copyWith(
                                                color: AppColors.paper),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpace.md),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(project.name,
                                                  style: AppText.uiStrong),
                                              if (project.problem.isNotEmpty)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 2),
                                                  child: Text(
                                                    project.problem,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: AppText.caption
                                                        .copyWith(
                                                            color: AppColors
                                                                .ink500),
                                                  ),
                                                ),
                                              const SizedBox(height: 4),
                                              Text('Créé le $date',
                                                  style: AppText.caption
                                                      .copyWith(
                                                          color: AppColors
                                                              .ink400)),
                                            ],
                                          ),
                                        ),
                                        if (opening)
                                          const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2),
                                          )
                                        else
                                          const Icon(Icons.chevron_right,
                                              color: AppColors.ink400),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AppBranding.appName, style: AppText.display),
        const SizedBox(height: AppSpace.xs),
        Text(
          'Chargement de vos espaces de travail…',
          style: AppText.body.copyWith(color: AppColors.ink500),
        ),
        const SizedBox(height: AppSpace.xl),
        const LinearProgressIndicator(minHeight: 2),
        const SizedBox(height: AppSpace.xl),
        Text('Projets disponibles', style: AppText.heading),
        const SizedBox(height: AppSpace.md),
        for (var i = 0; i < 3; i++) ...[
          const _ProjectSkeleton(),
          if (i < 2) const SizedBox(height: AppSpace.sm),
        ],
      ],
    );
  }
}

class _ProjectSkeleton extends StatelessWidget {
  const _ProjectSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border.all(color: AppColors.ink100),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.ink100,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    height: 12,
                    width: 180,
                    decoration: BoxDecoration(
                        color: AppColors.ink100,
                        borderRadius: BorderRadius.circular(6))),
                const SizedBox(height: AppSpace.sm),
                Container(
                    height: 9,
                    width: 260,
                    decoration: BoxDecoration(
                        color: AppColors.ink50,
                        borderRadius: BorderRadius.circular(5))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
