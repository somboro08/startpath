# Stockage local et synchronisation — StartPath

## Architecture actuelle

StartPath utilise SQLite via Drift comme source de vérité locale. Le fichier
`startpath.sqlite` est créé dans le répertoire Application Support du système,
et non dans le dossier d'installation du logiciel.

Les écrans continuent d'utiliser les contrats définis dans
`lib/data/repositories/repository_interfaces.dart`. Les implémentations de
production sont les adaptateurs `Drift*Repository` de
`lib/data/local/drift_repositories.dart`. Les repositories mémoire restent
disponibles pour les scénarios de démonstration/tests qui les utilisent.

## Modèle de stockage

La table `local_records` conserve les entités sous forme de payload JSON
versionnable, avec des colonnes indexables :
- `entity_type` et `id` : clé primaire composite ;
- `parent_id` : filtre de rattachement (projet, étape, membre, tâche) ;
- `payload` : représentation JSON explicite de l'entité ;
- `updated_at` : date UTC de dernière écriture ;
- `sync_state` : `pending` ou `synced` ;
- `deleted_at` : tombstone pour propager ultérieurement les suppressions.

Les conversions JSON sont explicites dans `entity_codec.dart`. Ne pas utiliser
de sérialisation par réflexion : chaque nouveau type doit disposer d'un mapping
aller-retour et d'un test.

## Garanties locales

- Une écriture n'est considérée terminée qu'après son commit SQLite.
- Les abonnements des repositories reposent sur les requêtes Drift réactives.
- Les suppressions sont conservées comme tombstones et ne sont plus visibles
  dans les requêtes normales.
- Les écritures sont ajoutées à l'outbox locale avec l'état `pending`.
- Les transactions multi-enregistrements utilisent `db.transaction`.
- La base utilise WAL et les clés étrangères SQLite.

## Synchronisation distante

La synchronisation distante n'est volontairement pas activée : aucun endpoint
d'API, mécanisme d'authentification ou politique de résolution de conflits n'est
configuré dans ce dépôt. `LocalSyncService` expose donc l'état `offline` et
observe le nombre d'opérations en attente, sans simuler un succès réseau.

Pour brancher un serveur ultérieurement :
1. Lire les lignes en attente avec `LocalDatabase.pendingRecords()`.
2. Envoyer chaque mutation avec son type, son identifiant, son payload et sa
   date de modification.
3. Utiliser les tombstones pour répliquer les suppressions.
4. Marquer une ligne `synced` uniquement après confirmation distante.
5. Définir une stratégie de conflit (version serveur, horodatage et/ou révision)
   avant d'autoriser les écritures multi-appareils.
6. Réessayer les opérations après perte de réseau sans bloquer l'interface.

## Migrations et validation

Le schéma est versionné dans `LocalDatabase.schemaVersion`. Toute évolution
structurelle doit incrémenter cette version et ajouter une migration testée.
La CI exécute `build_runner`, `flutter analyze` et les tests Flutter ; les tests
sont bloquants avant le build Windows.

## Limites à connaître

- Les données sont persistées localement mais ne sont pas encore synchronisées
  entre plusieurs appareils.
- La base locale n'est pas chiffrée par cette implémentation. Ne pas y stocker
  de secrets d'authentification ou de données réglementées sans ajouter une
  protection adaptée au modèle de menace.
- La première version crée une nouvelle base locale ; les anciennes données
  issues du `MemoryStore` étaient volatiles et ne peuvent pas être récupérées
  après fermeture de l'ancienne application.
