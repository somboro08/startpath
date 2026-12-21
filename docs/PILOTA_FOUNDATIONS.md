# Fondations et principes d'évolution de Pilota

## Identité et expérience

Le système visuel existant est conservé : palette, typographie, métriques, composants, densité, navigation et langage d'animation. Les évolutions sont additives et doivent réutiliser les tokens et composants de `lib/design` et `lib/shared`.

Aucune refonte de couleurs ou de thème n'est prévue. Les améliorations autorisées portent sur les états manquants (chargement, vide, erreur, succès, désactivé), l'accessibilité, les retours d'interaction, la cohérence et les transitions nécessaires aux nouveaux parcours.

## Principes produit

1. Une organisation peut poursuivre plusieurs initiatives au fil du temps, sans être enfermée dans une phase de création.
2. Une initiative représente un effort temporaire structuré, lié à des objectifs, des tâches, des personnes, des ressources, des décisions, des documents, des dépenses et des résultats.
3. Les tâches sont des objets métier uniques, présentés dans plusieurs vues de planification sans duplication.
4. Les ateliers produisent des éléments exploitables : hypothèses, décisions, tâches ou initiatives.
5. Les données, leurs historiques et leurs relations doivent rester consultables après clôture.
6. Les fonctions annoncées doivent être réelles ; les simulations doivent être identifiées comme telles.

## Architecture et fiabilité

- Les repositories sont l'accès unique aux données métier.
- Les services portent les opérations transversales comme les exports.
- Les écrans ne doivent pas contenir de logique de persistance dupliquée.
- Toute mutation doit gérer les erreurs et fournir un retour explicite.
- La persistance locale reste la source de travail hors ligne ; la synchronisation distante nécessite un contrat serveur et une stratégie de conflits.
- Les exports PDF doivent être produits à partir des données métier et testés sur leurs octets réels, sans capture d'écran de l'interface.

## Ordre d'implémentation

1. Identité Pilota et fondations transversales (exports, navigation, état et interactions).
2. Modèle Initiative et relations avec objectifs, tâches, membres, documents et finances.
3. Planification multi-vues à partir des mêmes tâches.
4. Collaboration réelle : invitations, rôles, permissions et activité.
5. Ateliers structurés et interconnectés.
6. Synchronisation distante, sécurité, sauvegarde et résolution des conflits.
