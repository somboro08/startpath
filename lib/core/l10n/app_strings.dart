/// French UI strings — single file, ready for i18n extraction later.
/// Widgets must never hard-code user-visible French text.
abstract final class AppStrings {
  // App
  static const appName = 'Pilotage';
  static const appTagline =
      'Savoir quoi faire cette semaine, et garder la preuve de tout ce que l\'on a fait.';

  // Common actions
  static const cancel = 'Annuler';
  static const save = 'Enregistrer';
  static const validate = 'Valider';
  static const delete = 'Supprimer';
  static const close = 'Fermer';
  static const continueLabel = 'Continuer';
  static const back = 'Retour';
  static const search = 'Rechercher';
  static const retry = 'Réessayer';
  static const undo = 'Annuler';
  static const create = 'Créer';
  static const edit = 'Modifier';
  static const open = 'Ouvrir';
  static const export = 'Exporter';
  static const print = 'Imprimer';

  // Navigation spaces
  static const home = 'Accueil';
  static const roadmap = 'Feuille de route';
  static const workshops = 'Ateliers';
  static const documents = 'Documents';
  static const journal = 'Journal';
  static const team = 'Équipe';
  static const finances = 'Finances';
  static const settings = 'Paramètres';

  // States
  static const loading = 'Chargement…';
  static const empty = 'Aucun élément';
  static const errorGeneric = 'Une erreur est survenue.';
  static const offline = 'Hors ligne';
  static const syncUpToDate = 'À jour';
  static const syncPending = 'modifications en attente';

  // Task statuses
  static const taskTodo = 'À faire';
  static const taskInProgress = 'En cours';
  static const taskBlocked = 'Bloquée';
  static const taskDone = 'Terminée';
  static const taskSuggested = 'Proposée';

  // Need statuses
  static const needAvailable = 'Disponible';
  static const needMissing = 'Manquant';

  // Errors
  static const errorNotFound = 'Élément introuvable.';
  static const errorValidation = 'Veuillez corriger les champs indiqués.';

  // Onboarding
  static const welcomeTitle = 'Bienvenue';
  static const createProject = 'Créer le projet';
  static const joinWithCode = 'Rejoindre une équipe avec un code';

  /// Resolve a message key to French text.
  static String resolve(String key) {
    return switch (key) {
      'error.notFound' => errorNotFound,
      'error.validation' => errorValidation,
      'error.generic' => errorGeneric,
      _ => key,
    };
  }
}
