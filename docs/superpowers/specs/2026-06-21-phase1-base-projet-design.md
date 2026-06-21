# Phase 1 — Base projet JobTracker iOS

Date: 2026-06-21

## Contexte

Le projet JobTracker iOS démarre de zéro (aucun code existant, seul `CLAUDE.md` était présent). `CLAUDE.md` définit déjà une spec produit/design complète. Ce document couvre uniquement la **Phase 1 — Base projet**, telle que listée dans `CLAUDE.md` : scaffold Xcode, architecture de dossiers, design system, models, mock data, TabView, navigation native. Les écrans à contenu réel (Dashboard, Candidatures, etc.) sont hors scope — Phase 2.

## Choix techniques validés

- **Nom de l'app** : JobTracker
- **Bundle identifier** : `com.maeldupin.jobtracker`
- **Cible iOS minimale** : iOS 17+ (permet la macro `@Observable`, NavigationStack mature)
- **Gestion des dépendances** : Swift Package Manager (aucune dépendance externe pour l'instant)
- **Création du projet Xcode** : pas d'XcodeGen/Tuist/Homebrew disponibles sur la machine. Le `.xcodeproj` est créé à la main, en utilisant les **groupes synchronisés au système de fichiers** (`PBXFileSystemSynchronizedRootGroup`, disponible depuis Xcode 16, confirmé disponible ici avec Xcode 26.4). Le projet référence le dossier source `JobTracker-iOS/` comme un groupe synchronisé : tout fichier Swift ajouté dans l'arborescence est automatiquement inclus dans la cible de build, sans édition manuelle du `.pbxproj` à chaque nouvelle feature.
- **Versionnement** : repo git initialisé à la racine, avec `.gitignore` adapté Xcode/SPM.

## Périmètre Phase 1

### 1. Scaffold projet & configuration

- `JobTracker.xcodeproj` (un seul target app iOS, SwiftUI App lifecycle).
- `JobTracker-iOS/App/JobTrackerApp.swift` — point d'entrée `@main`, charge `MainTabView`.
- Info.plist minimal généré par Xcode (pas de clé secrète, conformément à la règle "ne jamais exposer de clés secrètes").

### 2. Architecture de dossiers

Reprend exactement la structure définie dans `CLAUDE.md` (`App/`, `Core/`, `DesignSystem/`, `Models/`, `Services/`, `Features/`, `Shared/`). Pour la Phase 1, seuls les dossiers et fichiers nécessaires au scaffold/design system/models/mock data/navigation sont créés ; les fichiers `Core/API/*`, `Core/Auth/*`, `Services/*` sont créés comme **stubs vides minimaux** (signatures sans implémentation réseau réelle) pour respecter l'arborescence attendue, l'implémentation réelle arrivant en Phase 4.

### 3. DesignSystem (`DesignSystem/`)

- `JTColors.swift` — toutes les couleurs hex listées dans `CLAUDE.md` (bleu nuit `#003D5B`, bleu profond `#004B6E`, bleu accent `#008DB8`, bleu clair `#EAF7FB`, blanc, fond clair `#F6FAFC`, texte principal `#0F172A`, texte secondaire `#64748B`, vert succès `#16A34A`, orange attention `#F59E0B`, rouge urgent `#DC2626`, gris bordure `#E2E8F0`), exposées comme `Color` statiques.
- `JTTypography.swift` — styles de texte pour grand titre (28–34pt bold), titre section (20–24pt semibold), titre carte (16–18pt semibold), texte normal (14–16pt regular), texte secondaire (12–14pt regular), basés sur la police système.
- `JTSpacing.swift` — constantes d'espacement (xs/s/m/l/xl) pour cohérence visuelle.
- `JTGlassCard.swift` — `ViewModifier`/composant carte translucide avec blur léger (`.ultraThinMaterial`), bords très arrondis, ombre douce.
- `JTPrimaryButton.swift` — bouton principal réutilisable, zone tactile ≥44x44pt, feedback visuel au tap.
- `JTChip.swift` — composant chip sélectionnable (utilisé pour les filtres de statut en Phase 2).
- `JTEmptyState.swift` — composant générique (icône + titre + message + CTA optionnel), réutilisé par les stubs d'écran de cette phase et les futurs empty states.

### 4. Models (`Models/`)

Tous codés selon les specs exactes données dans `CLAUDE.md` :

- `JobApplication` (struct, `Identifiable, Codable, Hashable`)
- `ApplicationStatus` (enum, statuts exacts du CLAUDE.md)
- `ApplicationPriority` (enum, priorités exactes du CLAUDE.md)
- `ATSAnalysis` (struct, spec exacte du CLAUDE.md)
- `UserProfile` — nom, prénom, email, préférences de notification (champs simples)
- `Goal` — objectif mensuel candidatures/entretiens/relances, valeur cible, valeur actuelle, période
- `CVDocument` — id, nom, date de création/mise à jour, template utilisé, URL/chemin du fichier
- `LibraryItem` + `LibraryItemType` (enum : expérience, formation, compétence, projet, certification, centre d'intérêt) — modèle générique pour la Bibliothèque

### 5. Mock Data (`Shared/MockData/`)

- `MockJobApplications.swift` — jeu de candidatures réalistes couvrant tous les `ApplicationStatus`, avec les entreprises (SNCF Voyageurs, EssilorLuxottica, Transdev, Keolis, Airbus, Safran, Thales, LVMH) et postes (Chargé de gouvernance de projets innovants, Chef de projet innovation, PMO innovation, etc.) cités en exemple dans `CLAUDE.md`.
- `MockUserProfile.swift` — profil mock pour Maël.
- `MockGoals.swift` — 2-3 objectifs mock du mois en cours.

### 6. Navigation native (`Features/.../MainTabView.swift`)

- `MainTabView` : `TabView` natif avec 5 onglets : Accueil, Candidatures, (bouton central + → sheet "Nouvelle candidature"), Bibliothèque, Profil.
- Effet glass sur la tab bar (matériau translucide natif iOS, pas de hack visuel custom).
- Chaque onglet (sauf le bouton +) encapsule sa propre `NavigationStack`.
- Le bouton central + déclenche une `.sheet` vide (stub) — le vrai formulaire multi-étapes "Nouvelle candidature" est Phase 2.
- Pour cette phase, Accueil/Candidatures/Bibliothèque/Profil affichent un **stub minimal** : titre de l'écran + `JTEmptyState` générique. Pas de logique métier, pas de ViewModel connecté à de vraies données pour l'instant (le ViewModel peut exister vide/minimal si nécessaire pour respecter le MVVM, mais sans comportement réel).
- Pipeline, Objectifs, CV Builder, Analyse ATS, Paramètres : **non inclus** dans cette phase (accès secondaires liés en Phase 2).

## Hors scope (Phase 1)

- Contenu réel des écrans (Dashboard KPIs, liste de candidatures filtrable, détail, formulaire multi-étapes, Kanban Pipeline, etc.) → Phase 2.
- CV Builder, Analyse ATS, Objectifs détaillés → Phase 3.
- APIClient fonctionnel, Auth, Services connectés à un vrai backend → Phase 4.
- Animations avancées, haptics, notifications locales, import/export documents → Phase 5.

## Tests / vérification

- Le projet doit compiler (`xcodebuild build` ou ouverture + build dans Xcode) sans erreur sur simulateur iOS 17+.
- Navigation manuelle : les 5 onglets s'affichent, chaque stub affiche son `JTEmptyState`, le bouton + ouvre une sheet vide.
- Pas de tests unitaires automatisés prévus pour ce scaffold (rien à tester côté logique métier en Phase 1) ; la vérification est visuelle/manuelle dans le simulateur.
