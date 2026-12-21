# Pilota

Pilota est un système de pilotage des organisations et de leurs initiatives : il accompagne une équipe depuis la structuration initiale jusqu'au développement continu de ses activités.

L'application Flutter desktop conserve une expérience sobre et structurée : navigation par espace de travail, vues métier, composants partagés et animations discrètes. Les évolutions fonctionnelles doivent renforcer cette expérience sans en changer l'identité visuelle.

## Principes techniques

- **Local-first** : les données métier sont persistées localement avec Drift/SQLite.
- **Architecture par domaines** : entités, règles métier, repositories et services restent séparés de l'interface.
- **Évolutivité** : la synchronisation distante sera activée après définition de l'API, de l'authentification et de la résolution des conflits.
- **Exports fiables** : les exports PDF sont générés à partir des données métier, indépendamment de la vue affichée.

## Développement

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run -d windows
```

Le dépôt conserve le nom technique `startpath`; le nom du produit dans l'interface est **Pilota**.
