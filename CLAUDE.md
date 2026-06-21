# CLAUDE.md — JobTracker iOS Native

## Contexte projet

JobTracker est une application de suivi de candidatures. L’application web existe déjà et sert de référence fonctionnelle. L’objectif de ce projet est de créer une vraie application iOS native en SwiftUI, construite de zéro, tout en se connectant au même backend / à la même base de données que l’application web.

L’app iOS ne doit pas être une WebView, ni une version responsive du site web. Elle doit ressembler à une vraie application iPhone premium, fluide, tactile, lisible et adaptée aux standards iOS.

## Objectif principal

Créer une application iOS native JobTracker avec :

- SwiftUI
- Architecture MVVM
- Navigation native iOS
- Design premium type liquid glass
- Connexion sécurisée au backend existant
- Données mockées dans un premier temps si le backend n’est pas encore prêt
- Structure claire, maintenable et évolutive

## Règles importantes

### À faire

- Construire une vraie interface iOS native.
- Utiliser SwiftUI, NavigationStack, TabView, Sheets et composants natifs iOS.
- Respecter les safe areas iPhone.
- Créer des composants réutilisables.
- Séparer clairement les Models, Views, ViewModels, Services et DesignSystem.
- Prévoir une couche API propre.
- Utiliser des données mockées tant que les endpoints ne sont pas raccordés.
- Garder une UX simple, claire et efficace.
- Prioriser la lisibilité, la fluidité et la cohérence visuelle.

### À éviter absolument

- Ne pas utiliser de WebView pour l’app principale.
- Ne pas copier-coller le rendu web.
- Ne pas créer de sidebar desktop.
- Ne pas utiliser de tableaux desktop.
- Ne pas créer de formulaires trop longs sur un seul écran.
- Ne pas connecter directement l’application iOS à une base de données sans couche de sécurité.
- Ne pas exposer de clés secrètes dans l’application.
- Ne pas créer un design trop chargé ou trop “dashboard web compressé”.

## Architecture attendue

```txt
JobTracker-iOS/
├── App/
│   └── JobTrackerApp.swift
├── Core/
│   ├── API/
│   │   ├── APIClient.swift
│   │   ├── APIEndpoint.swift
│   │   └── APIError.swift
│   ├── Auth/
│   │   ├── AuthManager.swift
│   │   └── SessionManager.swift
│   ├── Storage/
│   │   └── SecureStorage.swift
│   └── Extensions/
├── DesignSystem/
│   ├── JTColors.swift
│   ├── JTSpacing.swift
│   ├── JTTypography.swift
│   ├── JTGlassCard.swift
│   ├── JTPrimaryButton.swift
│   ├── JTChip.swift
│   └── JTEmptyState.swift
├── Models/
│   ├── UserProfile.swift
│   ├── JobApplication.swift
│   ├── ApplicationStatus.swift
│   ├── ApplicationPriority.swift
│   ├── Goal.swift
│   ├── CVDocument.swift
│   ├── ATSAnalysis.swift
│   └── LibraryItem.swift
├── Services/
│   ├── ApplicationService.swift
│   ├── GoalService.swift
│   ├── LibraryService.swift
│   ├── CVService.swift
│   └── ATSService.swift
├── Features/
│   ├── Dashboard/
│   │   ├── DashboardView.swift
│   │   └── DashboardViewModel.swift
│   ├── Applications/
│   │   ├── ApplicationsListView.swift
│   │   ├── ApplicationDetailView.swift
│   │   ├── NewApplicationView.swift
│   │   └── ApplicationsViewModel.swift
│   ├── Pipeline/
│   │   ├── PipelineView.swift
│   │   └── PipelineViewModel.swift
│   ├── Library/
│   │   ├── LibraryView.swift
│   │   └── LibraryViewModel.swift
│   ├── CVBuilder/
│   │   ├── CVBuilderView.swift
│   │   └── CVBuilderViewModel.swift
│   ├── ATSAnalysis/
│   │   ├── ATSAnalysisView.swift
│   │   └── ATSAnalysisViewModel.swift
│   ├── Goals/
│   │   ├── GoalsView.swift
│   │   └── GoalsViewModel.swift
│   └── Profile/
│       ├── ProfileView.swift
│       └── ProfileViewModel.swift
└── Shared/
    ├── Components/
    ├── MockData/
    └── Utilities/
```

## Navigation principale

Utiliser une TabView native avec les onglets suivants :

1. Accueil
2. Candidatures
3. Nouvelle candidature, via un bouton central + ou une sheet
4. Bibliothèque
5. Profil

Prévoir aussi des accès secondaires vers :

- Pipeline
- Objectifs
- CV Builder
- Analyse ATS
- Paramètres

## Design direction

L’app doit avoir un style iOS premium, inspiré d’un design “liquid glass”.

### Style visuel

- Fond clair, propre, élégant.
- Cartes translucides avec blur léger.
- Ombres douces.
- Bords très arrondis.
- Hiérarchie claire.
- Espacement généreux.
- Animations fluides.
- Boutons tactiles avec feedback.
- Bottom tab bar avec effet glass.

### Couleurs principales

```txt
Bleu nuit : #003D5B
Bleu profond : #004B6E
Bleu accent : #008DB8
Bleu clair : #EAF7FB
Blanc : #FFFFFF
Fond clair : #F6FAFC
Texte principal : #0F172A
Texte secondaire : #64748B
Vert succès : #16A34A
Orange attention : #F59E0B
Rouge urgent : #DC2626
Gris bordure : #E2E8F0
```

### Typographie

Utiliser la police système iOS par défaut, proche de SF Pro. Garder une hiérarchie simple :

- Grand titre : 28–34 pt, bold
- Titre section : 20–24 pt, semibold
- Titre carte : 16–18 pt, semibold
- Texte normal : 14–16 pt, regular
- Texte secondaire : 12–14 pt, regular

### Contraintes tactiles

- Taille minimum des zones tactiles : 44x44 pt.
- Pas d’actions uniquement au hover.
- Actions importantes accessibles au tap.
- Prévoir des gestures iOS quand utile : swipe, pull to refresh, sheet drag, long press.

## Écrans à construire

### 1. Dashboard / Accueil

Objectif : donner une vision rapide et actionnable de la recherche d’emploi.

Contenu attendu :

- Header : “Bonjour Maël 👋”
- Date du jour
- Avatar ou accès profil
- KPI cards :
  - Candidatures
  - En cours
  - Entretiens
  - Offres
  - Taux de conversion
- Carte “Prochaine meilleure action”
- Objectif du mois
- Mini pipeline
- Activité récente

UX attendue :

- Écran très lisible.
- Pas trop dense.
- L’utilisateur doit comprendre en 5 secondes ce qu’il doit faire ensuite.

### 2. Candidatures

Objectif : consulter et gérer les candidatures.

Contenu attendu :

- Barre de recherche
- Filtres en chips : Tout, À postuler, Postulée, Entretien, Offre, Refusée
- Liste de cards mobiles
- Chaque card affiche :
  - Entreprise
  - Poste
  - Statut
  - Priorité
  - Date de candidature
  - Prochaine relance
  - Dernière action
- Swipe actions si possible : relancer, modifier, archiver

### 3. Détail candidature

Objectif : centraliser toutes les informations d’une candidature.

Contenu attendu :

- Entreprise
- Poste
- Statut
- Priorité
- Localisation
- Type de contrat
- Salaire si disponible
- Lien de l’offre
- Notes personnelles
- Documents liés : CV, lettre, offre
- Timeline des actions
- Boutons : modifier, relancer, changer le statut, archiver

### 4. Nouvelle candidature

Objectif : ajouter rapidement une candidature.

UX attendue :

Créer un formulaire en étapes plutôt qu’un long formulaire unique.

Étapes recommandées :

1. Informations principales
   - Entreprise
   - Poste
   - Lien de l’offre
   - Statut
2. Détails
   - Localisation
   - Contrat
   - Priorité
   - Date limite
3. Documents et notes
   - CV utilisé
   - Lettre utilisée
   - Notes

Peut être affiché en sheet native ou en écran plein.

### 5. Pipeline

Objectif : visualiser les candidatures par étape.

Contenu attendu :

Colonnes :

- À postuler
- Postulée
- Entretien
- Offre
- Refusée

UX attendue :

- Kanban horizontal scrollable.
- Cards compactes.
- Filtres et tri en haut.
- Prévoir une vue liste alternative si le kanban devient trop dense.

### 6. Bibliothèque

Objectif : gérer les éléments utilisés pour les CV, lettres et candidatures.

Contenu attendu :

- Bouton “Importer un CV”
- Bouton “Ajouter une entrée”
- Résumé : Expériences, Formations, Compétences, Centres d’intérêt
- Recherche
- Filtres en chips
- Cards pour les expériences, formations et compétences

Types d’entrées :

- Expérience professionnelle
- Formation
- Compétence
- Projet
- Certification
- Centre d’intérêt

### 7. CV Builder

Objectif : permettre à l’utilisateur de créer, gérer et améliorer ses CV.

Contenu attendu :

- Liste des CV
- Aperçu d’un CV
- Modification des sections
- Sélection de template
- Export PDF
- Duplication d’un CV
- Association d’un CV à une candidature

Important :
Si l’éditeur CV complet est trop complexe en SwiftUI au début, créer d’abord une version simple native, puis prévoir une amélioration progressive.

### 8. Analyse ATS

Objectif : créer une vraie valeur ajoutée dans l’app.

Contenu attendu :

- Score ATS global
- Score par catégorie
- Mots-clés détectés
- Mots-clés manquants
- Forces du CV
- Suggestions d’amélioration
- Bouton “Optimiser ce CV”
- Bouton “Générer une nouvelle version”

Catégories d’analyse recommandées :

- Cohérence avec l’offre
- Mots-clés métier
- Expérience pertinente
- Compétences
- Lisibilité ATS
- Résultats chiffrés
- Clarté du profil

### 9. Objectifs

Objectif : suivre la progression de la recherche d’emploi.

Contenu attendu :

- Objectif mensuel de candidatures
- Objectif d’entretiens
- Objectif de relances
- Progress bars
- Historique par semaine
- Conseils automatiques

### 10. Profil

Objectif : gérer les informations du compte.

Contenu attendu :

- Nom
- Prénom
- Email
- Changement de mot de passe
- Préférences de notification
- Suppression du compte
- Déconnexion

## Modèles de données minimum

### JobApplication

```swift
struct JobApplication: Identifiable, Codable, Hashable {
    let id: UUID
    var companyName: String
    var jobTitle: String
    var status: ApplicationStatus
    var priority: ApplicationPriority
    var location: String?
    var contractType: String?
    var salary: String?
    var offerURL: String?
    var appliedAt: Date?
    var nextFollowUpAt: Date?
    var notes: String?
    var createdAt: Date
    var updatedAt: Date
}
```

### ApplicationStatus

```swift
enum ApplicationStatus: String, Codable, CaseIterable, Identifiable {
    case toApply = "À postuler"
    case applied = "Postulée"
    case interview = "Entretien"
    case offer = "Offre"
    case rejected = "Refusée"
    case archived = "Archivée"

    var id: String { rawValue }
}
```

### ApplicationPriority

```swift
enum ApplicationPriority: String, Codable, CaseIterable, Identifiable {
    case low = "Faible"
    case medium = "Moyenne"
    case high = "Haute"

    var id: String { rawValue }
}
```

### ATSAnalysis

```swift
struct ATSAnalysis: Identifiable, Codable, Hashable {
    let id: UUID
    var cvId: UUID
    var applicationId: UUID?
    var globalScore: Int
    var detectedKeywords: [String]
    var missingKeywords: [String]
    var strengths: [String]
    var suggestions: [String]
    var createdAt: Date
}
```

## Couche API

Créer un APIClient centralisé. Les appels doivent passer par une couche Service.

Exemple attendu :

```swift
final class APIClient {
    static let shared = APIClient()

    private init() {}

    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        // Construire URLRequest
        // Ajouter headers auth
        // Exécuter URLSession
        // Décoder JSON
        // Gérer erreurs
        fatalError("To implement")
    }
}
```

Ne jamais mettre de clés secrètes directement dans le code iOS.

## Gestion des états

Chaque écran doit gérer :

- Loading
- Loaded
- Empty
- Error
- Refreshing

Créer des empty states propres et utiles. Exemple :

- “Aucune candidature pour le moment”
- “Ajoutez votre première candidature pour commencer votre suivi.”
- Bouton : “Ajouter une candidature”

## Données mockées

Créer des mock data réalistes pour construire l’interface avant le raccordement API.

Exemples de sociétés :

- SNCF Voyageurs
- EssilorLuxottica
- Transdev
- Keolis
- Airbus
- Safran
- Thales
- LVMH

Exemples de postes :

- Chargé de gouvernance de projets innovants
- Chef de projet innovation
- PMO innovation
- Chargé de mission transformation
- Graduate Program Exploitation
- Responsable amélioration continue

## Fonctionnalités natives à prévoir

### V1

- Haptic feedback sur les actions importantes
- Pull to refresh
- Import de documents via DocumentPicker
- ShareSheet pour exporter ou partager un CV
- Notifications locales pour les relances

### V2

- Face ID / Touch ID
- Widgets iOS
- Raccourcis Siri
- Mode offline
- Synchronisation intelligente
- Recherche globale Spotlight

## Priorités de développement

### Phase 1 — Base projet

1. Créer le projet SwiftUI.
2. Créer l’architecture de dossiers.
3. Créer le DesignSystem.
4. Créer les Models.
5. Créer les MockData.
6. Créer la TabView principale.
7. Créer la navigation native.

### Phase 2 — Écrans principaux mockés

1. Dashboard
2. Candidatures
3. Détail candidature
4. Nouvelle candidature
5. Pipeline
6. Bibliothèque
7. Profil

### Phase 3 — Valeur ajoutée

1. CV Builder simple
2. Analyse ATS
3. Objectifs
4. Suggestions IA mockées

### Phase 4 — Raccordement backend

1. APIClient
2. Auth
3. Services
4. Sync candidatures
5. Sync bibliothèque
6. Sync CV
7. Gestion erreurs réseau

### Phase 5 — Finition iOS premium

1. Animations
2. Haptics
3. Notifications
4. Import/export documents
5. Polish UI
6. Tests sur vrais iPhone

## Critères de qualité

L’app est réussie si :

- Elle ne ressemble pas à une web app.
- Elle donne une impression premium dès l’accueil.
- Les écrans sont simples et lisibles.
- La navigation est fluide.
- Les actions principales sont accessibles en moins de 2 taps.
- L’utilisateur comprend immédiatement quoi faire.
- Le design est cohérent sur tous les écrans.
- Le code est maintenable et organisé.

## Style de code

- Utiliser SwiftUI moderne.
- Utiliser async/await.
- Garder les Views légères.
- Mettre la logique dans les ViewModels.
- Utiliser des composants réutilisables.
- Nommer clairement les fichiers.
- Éviter les énormes fichiers Swift.
- Ajouter des commentaires uniquement quand ils apportent une vraie valeur.

## Instruction finale pour Claude Code

Avant de coder, commence par analyser la structure existante du projet si elle existe. Ensuite, propose un plan d’implémentation court. Puis commence par créer la base native SwiftUI avec l’architecture, le design system, les modèles, les mock data et les premiers écrans.

Ne cherche pas à tout faire en une seule réponse. Avance par étapes propres, testables et maintenables.
