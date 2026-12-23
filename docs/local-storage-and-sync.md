# Stockage local et synchronisation — Pilota

## Architecture locale

SQLite via Drift est la source de vérité locale. Le fichier `startpath.sqlite`
est conservé dans le répertoire Application Support du système. Les écrans
utilisent les contrats de `repository_interfaces.dart`; les adaptateurs
`Drift*Repository` assurent la persistance. Les repositories mémoire restent réservés aux tests et aux scénarios sans tentative
SQLite échouée. Si l'ouverture ou la validation de SQLite échoue, les écritures
mémoire sont bloquées : l'application affiche une erreur récupérable au lieu de
présenter un faux catalogue vide ou de confirmer une sauvegarde volatile.

La table `local_records` contient les agrégats JSON et les métadonnées de
persistance : `entity_type`, `id`, `parent_id`, `payload`, `updated_at`,
`sync_state` et `deleted_at`. Les codecs explicites de
`entity_codec.dart` garantissent la compatibilité des données déjà enregistrées.

## Documents

Un document appartient explicitement à un projet et peut contenir :
- un type, une description et des mots-clés ;
- un rattachement à une étape, une tâche ou une initiative ;
- plusieurs versions datées, avec libellé, nom et type MIME, taille,
  empreinte et notes facultatives ;
- les destinataires auxquels il a été transmis ;
- une date d'archivage et une date de dernière modification.

L'archivage conserve le document et son historique. La suppression crée un
tombstone local, afin qu'une future synchronisation puisse répliquer l'action.
Les anciens payloads restent lisibles : les nouveaux champs facultatifs
reçoivent des valeurs par défaut lors du décodage.

Chaque nouvelle version peut importer un fichier (limite actuelle : 50 Mo).
Le contenu est copié dans le répertoire Application Support, sous
`Pilotage/documents/<project>/<document>/`, avec un nom de stockage unique.
Le chemin relatif, le nom original, le type MIME, la taille et l'empreinte
SHA-256 sont conservés dans la version. Le fichier est donc disponible hors
ligne sur cet appareil ; il n'est pas encore répliqué vers un serveur distant.

## File locale et reprises

Chaque écriture métier est persistée avant d'être considérée comme terminée et
reste marquée `pending` jusqu'à un accusé de réception distant explicite.
Les suppressions restent sous forme de tombstones. L'outbox est ordonnée par
date de modification.

Les tentatives et erreurs de synchronisation sont conservées dans des
enregistrements internes `sync_meta`, séparés du JSON métier. Le délai de
reprise augmente exponentiellement (2 s, 4 s, 8 s…), avec un plafond d'une
heure. Une tentative n'est éligible qu'une fois son `nextRetryAt` atteint.
Après confirmation distante, l'enregistrement est marqué synchronisé et ses
métadonnées de tentative sont supprimées ; un tombstone confirmé est supprimé
physiquement.

Le service expose l'état hors ligne et le nombre d'opérations en attente dans
la barre d'état. Il n'invente jamais de succès réseau.

## Intégrité et récupération

- L'ouverture valide la connexion SQLite, exécute `PRAGMA integrity_check` et
  vérifie les colonnes de `local_records` avant de publier la base aux repositories.
- Le catalogue projet relit tous les projets, privilégie le marqueur `current`
  et conserve un repli déterministe sur le projet le plus récent pour les données
  historiques sans marqueur actif.
- L'écran d'accueil du catalogue distingue chargement, catalogue vide et erreur
  SQL ; il affiche des placeholders pendant la lecture et permet de réessayer.
- Une erreur d'intégrité interrompt l'initialisation au lieu d'effacer ou de
  recréer silencieusement les données.
- SQLite utilise WAL, `synchronous=NORMAL` et les clés étrangères.
- `checkpoint()` permet de consolider le journal WAL lors d'une opération de
  maintenance contrôlée.
- Toute évolution structurelle doit incrémenter `schemaVersion` et être
  accompagnée d'une migration testée.

## Limite réseau explicite

Aucun endpoint distant, transport authentifié, compte utilisateur ou politique
de résolution de conflits multi-appareils n'est configuré dans ce dépôt. La
file, les tombstones, le backoff et les accusés de réception sont donc les
fondations locales prêtes à être branchées ; **la réplication entre appareils
n'est pas encore active**. Ne marquez jamais une ligne synchronisée avant une
confirmation du serveur.

Avant d'activer un serveur, il faudra définir l'identité du propriétaire des
données, les autorisations, les versions/révisions serveur, les conflits,
l'idempotence des mutations et la protection des données en transit et au repos.
La base locale n'est pas chiffrée par cette implémentation : ne pas y stocker
de secrets ou de données réglementées sans protection adaptée.

## Validation

La CI exécute la génération de code, l'analyse Flutter, les tests et le build
Windows. Les tests doivent couvrir les codecs anciens/nouveaux, l'isolation par
projet, la persistance après réouverture SQLite, les tombstones et les délais
de reprise.
