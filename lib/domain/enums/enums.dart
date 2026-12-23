/// Domain enumerations for Pilotage.

enum StageStatus {
  upcoming, // à venir
  inProgress, // en cours
  completed, // terminée
}

enum NeedParentType {
  stage,
  initiative,
}

enum NeedCategory {
  personOrSkill, // personne ou compétence
  contact,
  money, // argent
  material, // matériel
  document,
  authorization, // autorisation
  other,
}

enum NeedStatus {
  available, // disponible
  missing, // manquant
}

enum TaskStatus {
  todo, // à faire
  inProgress, // en cours
  blocked, // bloquée
  done, // terminée
}

enum TaskPriority { low, normal, high, urgent, }

enum TaskOrigin {
  suggested, // proposée par l'application
  created, // créée par l'équipe
}

enum ProofKind {
  file,
  photo,
  link,
  phrase,
}

enum JournalKind {
  taskDone,
  stagePassed,
  decision,
  initiative,
  document,
  workshop,
  pause,
  contact,
}

enum InitiativeKind {
  participate, // participer
  organize, // organiser
}

enum InitiativeStatus {
  preparation,
  ready, // prête
  inProgress, // en cours
  completed, // terminée
  postponed, // reportée
}

enum ContactStatus {
  toContact, // à contacter
  contacted, // contacté
  discussing, // en discussion
  engaged, // engagé
}

enum BmcBlockStatus {
  hypothesis, // hypothèse
  verified, // vérifié
}

enum DesignThinkingPhase {
  empathy,
  definition,
  ideation,
  prototype,
  test,
}

enum PitchKind {
  thirtySeconds,
  jury,
  investor,
  client,
  partner,
}

enum TransactionKind {
  contribution, // cotisation
  expense, // dépense
  income, // recette
}

enum DossierKind {
  callForProjects,
  grant,
  investor,
  contest,
  program,
}

enum SyncState {
  upToDate,
  pending,
  offline,
}

enum WindowType {
  main,
  document,
  form,
  assistant,
  settings,
}

/// Types de sessions d'atelier conservées dans le projet.
enum WorkshopKind { fiveWhys, designThinking }

/// Connaissances durables capitalisées dans la mémoire du projet.
enum ProjectMemoryKind { decision, learning, insight }
