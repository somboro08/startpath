# Pilotage

Application Flutter desktop pour équipes fondatrices : feuille de route, semaine, ateliers, documents, équipe.

## Stack

- Flutter (Windows prioritaire)
- Riverpod, go_router
- Design system plat (style Windows)
- Couche données mémoire (préparation Drift)
- `Result` pour les mutations

## Lancer

```bash
cd pilotage
flutter pub get
flutter run -d windows   # ou macos / linux / chrome
```

Hub debug : route `/dev` (design, motion, shell, onboarding, rechargement démo).

## Structure

```
lib/
  core/          clock, errors, result, router, windows
  design/        colors, typography, metrics, motion, theme
  domain/        entities, enums, business rules
  data/          memory repositories, demo seed, providers
  services/      generation / sync / export mocks, window service
  shared/        boutons, inputs, chrome, scaffolds
  features/      shell, onboarding, home, roadmap, week, …
```

## Modules livrés (MVP)

| Module | Accès |
|--------|--------|
| Design system | `/design` |
| Motion | `/motion` |
| Shell | `/shell` |
| Onboarding | `/onboarding` |
| Accueil | onglet Accueil |
| Feuille de route | Feuille de route |
| Ma semaine | Planifier |
| Documents / Journal | onglets |
| Initiatives | Initiatives |
| BMC / 5 pourquoi | Ateliers |
| Équipe | Équipe |
| Paramètres | Paramètres / `/settings` |
| Finances | Finances |
| Design thinking | Ateliers → Design thinking |
| Pitchs | Ateliers → Pitchs |
| Dossiers | Dossiers |

## QA

Voir [docs/QA_CHECKLIST.md](docs/QA_CHECKLIST.md).
