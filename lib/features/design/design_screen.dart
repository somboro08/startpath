import 'package:flutter/material.dart';

import '../../design/design.dart';

/// Debug screen that displays all design tokens.
class DesignScreen extends StatelessWidget {
  const DesignScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.contentSurface,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Design system', style: AppText.display),
              const SizedBox(height: AppSpace.sm),
              Text(
                'Jetons de couleur, typographie, dimensions et icônes.',
                style: AppText.body.copyWith(color: AppColors.ink500),
              ),
              const SizedBox(height: AppSpace.xxl),
              _sectionTitle('Couleurs — ink'),
              const SizedBox(height: AppSpace.md),
              _colorGrid(const [
                ('ink950', AppColors.ink950),
                ('ink900', AppColors.ink900),
                ('ink800', AppColors.ink800),
                ('ink700', AppColors.ink700),
                ('ink600', AppColors.ink600),
                ('ink500', AppColors.ink500),
                ('ink400', AppColors.ink400),
                ('ink300', AppColors.ink300),
                ('ink200', AppColors.ink200),
                ('ink100', AppColors.ink100),
                ('ink50', AppColors.ink50),
                ('paper', AppColors.paper),
              ]),
              const SizedBox(height: AppSpace.xl),
              _sectionTitle('Couleurs — blue & danger'),
              const SizedBox(height: AppSpace.md),
              _colorGrid(const [
                ('blue600', AppColors.blue600),
                ('blue700', AppColors.blue700),
                ('blue800', AppColors.blue800),
                ('blue50', AppColors.blue50),
                ('danger600', AppColors.danger600),
              ]),
              const SizedBox(height: AppSpace.xxl),
              _sectionTitle('Typographie'),
              const SizedBox(height: AppSpace.md),
              _typeSample('display', AppText.display, 'Display 28/36 · 600'),
              _typeSample('title', AppText.title, 'Title 20/28 · 600'),
              _typeSample('heading', AppText.heading, 'Heading 15/22 · 600'),
              _typeSample('body', AppText.body, 'Body 14/22 · 400'),
              _typeSample('ui', AppText.ui, 'UI 13/18 · 400'),
              _typeSample('uiStrong', AppText.uiStrong, 'UI Strong 13/18 · 600'),
              _typeSample('chrome', AppText.chrome, 'Chrome 12/16 · 400'),
              _typeSample('caption', AppText.caption, 'Caption 11/15 · 500'),
              const SizedBox(height: AppSpace.xxl),
              _sectionTitle('Dimensions'),
              const SizedBox(height: AppSpace.md),
              Text(
                'Grille : 4 · 8 · 12 · 16 · 24 · 32 · 48\n'
                'Barre de menus : ${AppSizes.menuBar}  ·  Commandes : ${AppSizes.commandBar}\n'
                'Onglets : ${AppSizes.documentTab}  ·  Ligne : ${AppSizes.listRow}\n'
                'Barre d\'état : ${AppSizes.statusBar}  ·  Bouton : ${AppSizes.button}\n'
                'Volet nav : ${AppSizes.navDefault} (min ${AppSizes.navMin}, max ${AppSizes.navMax})\n'
                'Largeur de lecture max : ${AppSizes.maxReadingWidth}',
                style: AppText.ui,
              ),
              const SizedBox(height: AppSpace.xxl),
              _sectionTitle('Icônes (Iconsax)'),
              const SizedBox(height: AppSpace.md),
              Wrap(
                spacing: AppSpace.md,
                runSpacing: AppSpace.md,
                children: const [
                  AppIcon(AppIcons.home, size: 20),
                  AppIcon(AppIcons.roadmap, size: 20),
                  AppIcon(AppIcons.workshops, size: 20),
                  AppIcon(AppIcons.documents, size: 20),
                  AppIcon(AppIcons.journal, size: 20),
                  AppIcon(AppIcons.team, size: 20),
                  AppIcon(AppIcons.finances, size: 20),
                  AppIcon(AppIcons.task, size: 20),
                  AppIcon(AppIcons.check, size: 20),
                  AppIcon(AppIcons.add, size: 20),
                  AppIcon(AppIcons.search, size: 20),
                  AppIcon(AppIcons.settings, size: 20),
                  AppIcon(AppIcons.notification, size: 20),
                  AppIcon(AppIcons.trash, size: 20),
                  AppIcon(AppIcons.edit, size: 20),
                  AppIcon(AppIcons.export, size: 20),
                  AppIcon(AppIcons.calendar, size: 20),
                  AppIcon(AppIcons.flag, size: 20),
                  AppIcon(AppIcons.idea, size: 20),
                  AppIcon(AppIcons.warning, size: 20),
                ],
              ),
              const SizedBox(height: AppSpace.xxl),
              _sectionTitle('Surface chrome (exemple)'),
              const SizedBox(height: AppSpace.md),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.chromeSurface,
                  border: Border.all(color: AppColors.ink200, width: AppBorder.thin),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Barre de commandes / volet navigation', style: AppText.chrome),
                    const SizedBox(height: AppSpace.sm),
                    Container(
                      height: AppSizes.button,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.paper,
                        border: Border.all(color: AppColors.ink200),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Text('Zone de contenu (paper)', style: AppText.ui),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xxl),
              _sectionTitle('Boutons (un seul bleu par fenêtre)'),
              const SizedBox(height: AppSpace.md),
              Wrap(
                spacing: AppSpace.md,
                runSpacing: AppSpace.md,
                children: [
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text('Valider'),
                  ),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('Secondaire'),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Discret'),
                  ),
                  // Dark primary-like
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ink950,
                      foregroundColor: AppColors.paper,
                    ),
                    onPressed: () {},
                    child: const Text('Foncé'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(text, style: AppText.heading);
  }

  Widget _colorGrid(List<(String, Color)> items) {
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: items.map((e) {
        final (name, color) = e;
        final isLight = color.computeLuminance() > 0.7;
        return Container(
          width: 100,
          height: 56,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: AppColors.ink200, width: AppBorder.thin),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          alignment: Alignment.bottomLeft,
          padding: const EdgeInsets.all(6),
          child: Text(
            name,
            style: AppText.caption.copyWith(
              color: isLight ? AppColors.ink900 : AppColors.paper,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _typeSample(String name, TextStyle style, String sample) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(
            width: 90,
            child: Text(name, style: AppText.caption),
          ),
          Expanded(child: Text(sample, style: style)),
        ],
      ),
    );
  }
}
