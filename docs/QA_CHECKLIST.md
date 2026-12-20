# Pilotage — Assemblage & QA (P20)

## 1. Parcours critiques E2E (manuel)

| # | Parcours | Critère de succès |
|---|----------|-------------------|
| 1 | Onboarding complet → shell Accueil | Projet créé, étapes visibles, Accueil affiche le prénom |
| 2 | Accueil → cocher une tâche | Toast + entrée journal |
| 3 | Feuille de route → bascule besoin | Statut disponible/manquant persisté |
| 4 | Feuille de route → étape suivante | Étape courante mise à jour, journal |
| 5 | Ma semaine → engagements → preuve | Commitment + preuve + tâche done |
| 6 | Ma semaine → bloquer | Motif obligatoire, statut blocked |
| 7 | Documents → ajouter | Liste + journal |
| 8 | Journal → filtre parcours | Timeline filtrée |
| 9 | Initiatives → créer → lancer → bilan | Statuts et journal cohérents |
| 10 | BMC → éditer case → nouvelle version | Texte persisté, versions listées |
| 11 | 5 pourquoi → enregistrer + tâches | Journal + tâche proposée |
| 12 | Équipe → inviter + contact | Membres / réseau à jour |
| 13 | Paramètres → zoom / réduire animations | `UiState` persisté (mémoire) |
| 14 | Paramètres → recharger démo | Projet AgriLink restauré |
| 15 | Navigation arbre + onglets | Onglets multi-ouverts, fermeture OK |
| 16 | Finances → mouvement | Solde cohérent, journal |
| 17 | Design thinking → 5 phases | Session + journal (+ tâche optionnelle) |
| 18 | Pitchs → générer / répéter / export | Brouillon + timer |
| 19 | Dossiers → section + pack mentor | Export simulé |

## 2. Design system

- [ ] Aucun `Color(0x` hors `lib/design/colors.dart`
- [ ] Aucune ombre / elevation Material hors thème flat
- [ ] Au plus **un** `AppButtonVariant.primary` (bleu) par fenêtre de validation
- [ ] Textes via `AppText` / métriques via `AppSpace` / `AppRadius`
- [ ] Animations respectent `reduceAnimations` / `effectiveDuration`

## 3. Architecture

- [ ] Écrans → repositories / services uniquement (pas de SQL dans UI)
- [ ] Mutations via `Result.guard` + message FR
- [ ] États loading / empty / error sur les listes
- [ ] Fenêtres : unicité `WindowRoute.key` (registry)

## 4. Responsive desktop

| Largeur | Comportement attendu |
|---------|----------------------|
| < 900 | Nav icônes / empilement list-detail |
| 900–1100 | Nav compacte |
| ≥ 1100 | Nav pleine + ResizablePanes |
| 960 / 1366 / 1600 / 2560 | Pas de overflow horizontal critique |
| Scale 125 % / 150 % | Texte lisible, boutons cliquables |

## 5. Accessibilité

- [ ] Focus visible sur champs et boutons
- [ ] Échap ferme les dialogues
- [ ] Contraste texte encre sur papier
- [ ] Option « Réduire les animations »

## 6. Tests automatisés (existants)

```bash
flutter test test/design/
flutter test test/core/
flutter test test/domain/
flutter test test/data/
flutter test test/shared/
flutter test test/services/
flutter test test/features/
flutter analyze
```

## 7. Packaging (cible)

```bash
flutter config --enable-windows-desktop
flutter build windows
# macOS / Linux selon besoin
```

## 8. Dettes connues (V2+)

- `desktop_multi_window` OS natif (actuellement registry + présentation in-app)
- Drift SQLite + isolate partagé
- Pitchs, finances, dossiers mentor, PDF réels
- Design thinking atelier complet
- Sync multi-appareils
