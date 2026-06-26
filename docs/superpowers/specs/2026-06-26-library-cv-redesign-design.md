# Refonte Bibliothèque avec CV — Design

Date : 2026-06-26
Statut : validé (design), prêt pour plan d'implémentation

## Objectif

La Bibliothèque actuelle n'affiche que les `LibraryItem` (expériences, formations,
projets) dans une liste unique. Les CV existent côté backend (`cv_documents`,
bucket storage `cv-documents`) et le modèle `CVDocument` + `CVService.fetchAll()`
sont déjà en place, mais **aucun CV n'est visible dans l'app**, et il n'existe
aucune action (import, suppression, statut, partage).

Cette refonte :
1. réorganise la Bibliothèque en deux segments clairs **CV / Éléments** ;
2. fait des CV une vraie fonctionnalité (afficher, importer, prévisualiser,
   partager, changer le statut, supprimer) ;
3. améliore la lisibilité des deux côtés ;
4. relie visuellement les éléments à leur CV source (`sourceCvId`).

Hors scope (volontairement) : édition/CRUD des éléments, builder de CV,
génération PDF, analyse ATS déclenchée depuis cet écran (le score ATS existant
est seulement affiché s'il est présent).

## Contraintes backend (vérifiées)

Backend Supabase partagé avec l'app web (`project ref fcclyjaaaiwaoovxduzj`,
repo web `/Users/maeldupin/Desktop/JobTracker - ADMIN/Jobtracker`). Le design
iOS doit rester cohérent avec le hook web `src/hooks/useCvDocuments.ts`.

- Table `cv_documents` : `user_id` est un **vrai `uuid`** (FK
  `auth.users(id)`, RLS `auth.uid() = user_id`) — le filtre DB
  `.eq("user_id", value: userId)` fonctionne tel quel (pas de lowercasing pour
  la requête, contrairement aux tables legacy `Application`/`Experience`).
- Bucket storage privé `cv-documents`. Chemin de fichier :
  `{userId}/{cvId}/{fileName}`. La **RLS storage compare `auth.uid()::text`**
  (minuscules) au premier segment du chemin → le préfixe du chemin doit être
  `userId.uuidString.lowercased()`, sinon upload/lecture/suppression échouent.
- Statut CV : `active` / `to_review` / `archived` (default `to_review` à
  l'upload). Colonne `ats_score` nullable (0–100).
- Validation fichier (miroir web `validateCvFile`) : PDF ou DOCX uniquement,
  **taille max 5 Mo** (`CV_MAX_SIZE_BYTES = 5 * 1024 * 1024`).
- Ton du score (miroir web `scoreTone`) : ≥ 75 succès (vert), ≥ 50 attention
  (orange), sinon urgent (rouge).
- `SessionManager.userId` est de type `UUID?`.

## Architecture (fichiers)

Pour garder des Views légères et des fichiers focalisés, on scinde l'actuel
`LibraryView` (qui mélange aujourd'hui conteneur + contenu éléments) :

| Fichier | Rôle |
|---------|------|
| `Features/Library/LibraryView.swift` | Conteneur : `NavigationStack`, `JTPageHeader`, Picker segmenté, `JTSearchBar`. Héberge les deux sous-vues et expose un `@State` segment sélectionné. |
| `Features/Library/CVSectionView.swift` *(nouveau)* | Onglet CV : liste des cartes CV, bouton Importer, preview, swipe/menu, états. |
| `Features/Library/CVListViewModel.swift` *(nouveau)* | `@Observable @MainActor` — charge les CV, import/delete/updateStatus, URL signée, états. |
| `Features/Library/ElementsSectionView.swift` *(nouveau, extrait de l'actuel `LibraryView`)* | Onglet Éléments : résumé chiffré, sections groupées par type, cartes (lecture seule), badge source CV. |
| `Features/Library/LibraryViewModel.swift` *(existant, étendu)* | Éléments : ajoute un regroupement par type et un index `cvId → fileName` pour résoudre les badges « Extrait de … ». |
| `Models/CVDocument+UI.swift` *(nouveau)* | Helpers UI purs : taille formatée (`ByteCountFormatter`, locale fr), icône SF Symbol par type (pdf/docx), libellé + couleur de statut, ton de score ATS. |
| `Services/CVService.swift` *(existant, étendu)* | Ajoute `upload`, `delete`, `updateStatus`, `signedURL`. |

La recherche (`JTSearchBar`) vit dans le conteneur ; le texte est transmis au
segment actif. CV filtré par `fileName`, Éléments par `title` + `organization`
(comportement existant conservé).

## Couche service — `CVService`

Extension en miroir de `useCvDocuments` (bucket `cv-documents`) :

```
func upload(fileURL: URL) async throws -> CVDocument
func delete(_ cv: CVDocument) async throws
func updateStatus(_ cv: CVDocument, to status: CVStatus) async throws -> CVDocument
func signedURL(for cv: CVDocument) async throws -> URL   // expiration 5 min
```

- **upload** : valider (extension `.pdf`/`.docx` + taille ≤ 5 Mo), sinon throw
  une erreur explicite (réutiliser/introduire un `ServiceError` parlant). Lire
  les bytes (accès security-scoped au `fileURL` du `fileImporter`). Générer
  `cvId = UUID()`, `fileType` selon l'extension, chemin
  `"\(userId.uuidString.lowercased())/\(cvId.uuidString.lowercased())/\(fileName)"`.
  Upload storage → insert ligne (`status: to_review`). Si l'insert échoue,
  **rollback** : `storage.remove([path])`.
- **delete** : delete ligne `cv_documents` puis `storage.remove` best-effort
  (l'absence du fichier ne doit pas bloquer).
- **updateStatus** : `update({ status, updated_at: now })` + `select().single()`.
- **signedURL** : `storage.from("cv-documents").createSignedURL(path:, expiresIn: 300)`.

`user_id` natif `uuid` → pas de lowercasing pour les requêtes table ;
lowercasing **uniquement** pour le chemin storage.

## Onglet CV (`CVSectionView`)

- **Carte CV** (`JTGlassCard`) :
  - icône type (SF Symbol : `doc.richtext` PDF / `doc.text` DOCX) ;
  - nom de fichier (titre carte, tronqué proprement) ;
  - ligne secondaire : taille formatée · date de création (formatter fr,
    réutiliser le style existant) ;
  - **pill de statut** colorée (Actif vert / À vérifier orange / Archivé gris) ;
  - **badge score ATS** si `atsScore != nil`, coloré selon le ton.
- **Tap sur la carte** → sheet de **preview plein écran** :
  - télécharger le fichier via l'URL signée vers un fichier temporaire ;
  - PDF → PDFKit `PDFView` ; DOCX → QuickLook `QLPreviewController`
    (les deux peuvent passer par QuickLook pour simplifier — au choix à
    l'implémentation, QuickLook gère pdf+docx nativement) ;
  - état de chargement pendant le download, état d'erreur si échec.
- **Bouton « Importer »** dans la zone CV (toolbar ou bouton proéminent en tête
  de liste) → `.fileImporter(allowedContentTypes: [.pdf, .docx])`
  (`UTType.pdf`, et UTType DOCX
  `com.microsoft.word.openxml.document` / `UTType(filenameExtension:"docx")`).
  Au succès : haptique de succès, refresh de la liste.
- **Swipe actions + menu contextuel** sur chaque carte :
  Prévisualiser · Partager (ShareSheet sur le fichier téléchargé) ·
  Changer le statut (actif / à vérifier / archivé) · Supprimer (avec
  `confirmationDialog`).
- **Empty state** (`JTEmptyState`) : icône `doc.badge.plus`, titre « Aucun CV »,
  message « Importe ton premier CV pour le retrouver ici. », action « Importer ».

## Onglet Éléments (`ElementsSectionView`)

- Conserve le **résumé chiffré** (Expériences / Formations / Compétences).
- Liste **regroupée par type** (`LibraryItemType`) en sections avec en-tête +
  compteur, au lieu d'une liste plate unique. Ordre : Expérience pro,
  Formation, Projet, Bénévolat, Autre. Le filtre chip existant peut être
  conservé ou remplacé par les sections ; par défaut on garde les sections et
  on retire les chips redondants (à trancher en implémentation, sections
  prioritaires).
- Chaque carte dont `sourceCvId != nil` affiche un **badge « Extrait de
  {fileName} »** (résolu via l'index `cvId → fileName` exposé par le
  ViewModel ; si le CV source n'est plus présent, masquer le badge).
- Lecture seule — pas d'ajout/édition/suppression dans cette refonte.

## États (chaque segment)

`loading` / `loaded` / `empty` / `error` / `refreshing`. Pull-to-refresh
existant conservé (`.refreshable`). Erreurs via `UserFacingError.message(for:)`
comme l'existant. Les actions CV (import/delete/status) mettent à jour l'état
de manière optimiste puis se réconcilient sur la réponse serveur, ou rechargent
en cas d'échec.

## Critères de réussite

- L'onglet CV liste les CV de l'utilisateur, permet d'en importer un PDF/DOCX
  (≤ 5 Mo), de le prévisualiser plein écran, de le partager, d'en changer le
  statut et de le supprimer — le tout persisté dans le backend partagé et
  visible aussi côté web.
- L'onglet Éléments reste lisible, regroupé par type, avec le rattachement au
  CV source visible.
- Aucune régression sur le chargement/recherche existant.
- Fichiers Swift focalisés (conteneur / CV / Éléments séparés), Views légères,
  logique dans les ViewModels.
