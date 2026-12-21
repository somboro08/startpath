import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../design/branding.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../shared/shared.dart';

/// Startup: liste des projets SQLite + bouton créer.
class ProjectHomeScreen extends ConsumerWidget {
  const ProjectHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stream = ref.watch(projectRepositoryProvider).watchAll();

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: StreamBuilder<List<Project>>(
              stream: stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return InlineBanner(
                    isError: true,
                    message: 'Erreur lecture SQLite : ${snap.error}',
                  );
                }
                final projects = snap.data;
                final loading = projects == null && !snap.hasError;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(AppBranding.appName, style: AppText.display),
                    const SizedBox(height: 4),
                    Text(
                      'Choisissez un projet ou créez-en un nouveau.\n'
                      'Données locales (startpath.sqlite).',
                      style: AppText.body.copyWith(color: AppColors.ink500),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Nouveau projet',
                      variant: AppButtonVariant.primary,
                      icon: AppIcons.add,
                      expanded: true,
                      onPressed: () => context.go('/onboarding'),
                    ),
                    const SizedBox(height: 24),
                    Text('Projets disponibles', style: AppText.heading),
                    const SizedBox(height: 12),
                    if (loading)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (projects!.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'Aucun projet pour le moment.\n'
                          'Cliquez sur « Nouveau projet » pour démarrer.',
                          style: AppText.ui.copyWith(color: AppColors.ink500),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.separated(
                          itemCount: projects.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final p = projects[i];
                            final date = DateFormat.yMMMd('fr')
                                .format(p.createdAt.toLocal());
                            return Material(
                              color: AppColors.chromeSurface,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.sm),
                              child: InkWell(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                                onTap: () async {
                                  try {
                                    await ref
                                        .read(projectRepositoryProvider)
                                        .setCurrent(p.id);
                                    if (context.mounted) {
                                      context.go('/shell');
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      AppToast.show(context,
                                          message: 'Ouverture impossible: $e');
                                    }
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.ink950,
                                          borderRadius: BorderRadius.circular(
                                              AppRadius.sm),
                                        ),
                                        child: Text(
                                          p.name.isNotEmpty
                                              ? p.name[0].toUpperCase()
                                              : 'P',
                                          style: AppText.uiStrong.copyWith(
                                              color: AppColors.paper),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(p.name,
                                                style: AppText.uiStrong),
                                            if (p.problem.isNotEmpty)
                                              Text(
                                                p.problem,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppText.caption.copyWith(
                                                    color: AppColors.ink500),
                                              ),
                                            Text(
                                              'Créé le $date',
                                              style: AppText.caption.copyWith(
                                                  color: AppColors.ink400),
                                            ),
                                          ],
                                        ),
                                      ),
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
    );
  }
}
