import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/clock.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../shared/shared.dart';
import '../../shared/scaffolds/form_window_scaffold.dart';

const _uuid = Uuid();

String _txKindLabel(TransactionKind k) => switch (k) {
      TransactionKind.contribution => 'Cotisation',
      TransactionKind.expense => 'Dépense',
      TransactionKind.income => 'Recette',
    };

/// Signed balance in major units (e.g. euros).
double balanceFrom(List<Transaction> txs) {
  var minor = 0;
  for (final t in txs) {
    switch (t.kind) {
      case TransactionKind.income:
      case TransactionKind.contribution:
        minor += t.amountMinor;
      case TransactionKind.expense:
        minor -= t.amountMinor;
    }
  }
  return minor / 100.0;
}

class FinancesScreen extends ConsumerStatefulWidget {
  const FinancesScreen({super.key});

  @override
  ConsumerState<FinancesScreen> createState() => _FinancesScreenState();
}

class _FinancesScreenState extends ConsumerState<FinancesScreen> {
  String? _error;
  TransactionKind? _filter;

  Future<void> _addTransaction() async {
    var kind = TransactionKind.expense;
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var currency = 'XOF';

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return Dialog(
              child: FormWindowScaffold(
                title: 'Nouveau mouvement',
                submitLabel: 'Enregistrer',
                onSubmit: () async {
                  final raw = amountCtrl.text.trim().replaceAll(',', '.');
                  final major = double.tryParse(raw);
                  if (major == null || major <= 0) {
                    return const Failure('Montant invalide (strictement positif).');
                  }
                  if (major > 1e9) {
                    return const Failure('Montant trop élevé.');
                  }
                  return Result.guard(() async {
                    final clock = ref.read(clockProvider);
                    final project =
                        await ref.read(projectRepositoryProvider).getCurrent();
                    if (project == null) {
                      throw StateError('Aucun projet actif.');
                    }
                    final minor = (major * 100).round();
                    await ref.read(transactionRepositoryProvider).save(
                          Transaction(
                            id: _uuid.v4(),
                            kind: kind,
                            amountMinor: minor,
                            currency: currency,
                            projectId: project.id,
                            note: noteCtrl.text.trim().isEmpty
                                ? null
                                : noteCtrl.text.trim(),
                            occurredAt: clock.now(),
                          ),
                        );
                    await ref.read(journalRepositoryProvider).add(JournalEntry(
                          id: _uuid.v4(),
                          kind: JournalKind.decision,
                          title: _txKindLabel(kind),
                          summary:
                              '${major.toStringAsFixed(0)} $currency${noteCtrl.text.trim().isEmpty ? '' : ' — ${noteCtrl.text.trim()}'}',
                          linkedEntityType: 'transaction',
                          occurredAt: clock.now(),
                        ));
                  }, fallback: 'Enregistrement du mouvement impossible.');
                },
                child: Column(
                  children: [
                    AppSelect<TransactionKind>(
                      label: 'Type',
                      value: kind,
                      items: TransactionKind.values,
                      itemLabel: _txKindLabel,
                      onChanged: (v) {
                        if (v != null) setLocal(() => kind = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: amountCtrl,
                      label: 'Montant',
                      hint: 'Ex. 25000',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 12),
                    AppSelect<String>(
                      label: 'Devise',
                      value: currency,
                      items: const ['XOF', 'EUR', 'USD'],
                      onChanged: (v) {
                        if (v != null) setLocal(() => currency = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: noteCtrl,
                      label: 'Note',
                      hint: 'Optionnel',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    amountCtrl.dispose();
    noteCtrl.dispose();

    if (result != null && mounted) {
      result.when(
        success: (_) {
          setState(() => _error = null);
          AppToast.show(context, message: 'Mouvement enregistré');
        },
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  Future<void> _delete(Transaction tx) async {
    final confirmed = await showAppDialog<bool>(
      context: context,
      title: 'Supprimer ce mouvement ?',
      content: Text(
        '${_txKindLabel(tx.kind)} — ${(tx.amountMinor / 100).toStringAsFixed(0)} ${tx.currency}',
        style: AppText.ui,
      ),
      primaryLabel: 'Supprimer',
      secondaryLabel: AppStrings.cancel,
      onPrimary: () {},
    );
    if (confirmed != true) return;

    final result = await Result.guard(() async {
      await ref.read(transactionRepositoryProvider).delete(tx.id);
    }, fallback: 'Suppression impossible.');

    if (!mounted) return;
    result.when(
      success: (_) => AppToast.show(context, message: 'Mouvement supprimé'),
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat.yMMMd('fr');

    return StreamBuilder<Project?>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent(),
      builder: (context, projectSnap) {
        if (!projectSnap.hasData) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: AppSkeletonText(lines: 4),
          );
        }
        final project = projectSnap.data;
        if (project == null) {
          return const EmptyState(
            title: 'Aucun projet actif',
            message: 'Sélectionnez un projet pour consulter ses finances.',
          );
        }
        return StreamBuilder<List<Transaction>>(
          stream: ref
              .watch(transactionRepositoryProvider)
              .watchByProject(project.id),
          builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: InlineBanner(
                isError: true,
                message: 'Finances indisponibles.',
                actions: [
                  AppButton(
                    label: AppStrings.retry,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => setState(() {}),
                  ),
                ],
              ),
            );
          }
          if (!snap.hasData) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: AppSkeletonText(lines: 4),
            );
          }
  
          var txs = snap.data!;
          final balance = balanceFrom(txs);
          final currency = txs.isNotEmpty ? txs.first.currency : 'XOF';
  
          if (_filter != null) {
            txs = txs.where((t) => t.kind == _filter).toList();
          }
  
          final income = snap.data!
              .where((t) =>
                  t.kind == TransactionKind.income ||
                  t.kind == TransactionKind.contribution)
              .fold<int>(0, (s, t) => s + t.amountMinor);
          final expenses = snap.data!
              .where((t) => t.kind == TransactionKind.expense)
              .fold<int>(0, (s, t) => s + t.amountMinor);
  
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Row(
                  children: [
                    Text(AppStrings.finances, style: AppText.title),
                    const Spacer(),
                    AppButton(
                      label: 'Nouveau mouvement',
                      variant: AppButtonVariant.dark,
                      icon: AppIcons.add,
                      onPressed: _addTransaction,
                    ),
                  ],
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: InlineBanner(isError: true, message: _error!),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Wrap(
                  spacing: AppSpace.md,
                  runSpacing: AppSpace.md,
                  children: [
                    SizedBox(
                      width: 180,
                      child: MetricTile(
                        value: balance,
                        label: 'Solde ($currency)',
                        suffix: '',
                      ),
                    ),
                    SizedBox(
                      width: 160,
                      child: MetricTile(
                        value: income / 100.0,
                        label: 'Entrées',
                      ),
                    ),
                    SizedBox(
                      width: 160,
                      child: MetricTile(
                        value: expenses / 100.0,
                        label: 'Dépenses',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    AppChip(
                      label: 'Tous',
                      selected: _filter == null,
                      onTap: () => setState(() => _filter = null),
                    ),
                    const SizedBox(width: 6),
                    for (final k in TransactionKind.values) ...[
                      AppChip(
                        label: _txKindLabel(k),
                        selected: _filter == k,
                        onTap: () => setState(() => _filter = k),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: snap.data!.isEmpty
                    ? EmptyState(
                        title: 'Aucun mouvement',
                        message:
                            'Enregistrez cotisations, dépenses et recettes de l\'équipe.',
                        actionLabel: 'Nouveau mouvement',
                        onAction: _addTransaction,
                      )
                    : txs.isEmpty
                        ? const EmptyState(
                            title: 'Aucun résultat',
                            message: 'Changez le filtre pour voir d\'autres mouvements.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                            itemCount: txs.length,
                            itemBuilder: (context, i) {
                              final t = txs[i];
                              final sign =
                                  t.kind == TransactionKind.expense ? '−' : '+';
                              final amount =
                                  '${sign}${(t.amountMinor / 100).toStringAsFixed(0)} ${t.currency}';
                              return AppCard(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _txKindLabel(t.kind),
                                            style: AppText.uiStrong,
                                          ),
                                          Text(
                                            [
                                              dateFmt.format(t.occurredAt),
                                              if (t.note != null) t.note!,
                                            ].join(' · '),
                                            style: AppText.caption.copyWith(
                                                color: AppColors.ink500),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(amount, style: AppText.uiStrong),
                                    const SizedBox(width: 8),
                                    AppIconButton(
                                      icon: AppIcons.trash,
                                      tooltip: 'Supprimer',
                                      onPressed: () => _delete(t),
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
