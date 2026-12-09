# PLAN

Feuille de route pour l'extension de Sveltia CMS aux pages non-blog/guide.

## Objectif

Permettre l'édition visuelle via `/admin` d'un maximum de contenu éditorial sans exposer le code Quarto/R aux contributeurs.

## Mécanisme

Ajouter des collections de type `files` dans `admin/config.yml` (contrairement aux collections `folder` actuelles `blog` et `guide`, qui itèrent sur un dossier). `files` cible un ensemble fixe de fichiers avec un schéma par entrée.

## Étapes (par ordre de ROI décroissant)

### 1. `bureau.qmd` — opérationnel

- Données dans `_resources/bureau.yml` (clé `bureau:`), cartes émises par le shortcode Lua `_lua/bureau-cards.lua`. Collection CMS `bureau` (type `files`) sur ce fichier ; `media_folder: _resources/img/bureau`, `public_folder: /_resources/img/bureau`.
- Clos le 2026-10-23 : R a quitté le site, `freeze` et `_freeze/` ont disparu, et une édition de `_resources/bureau.yml` suivie d'un `quarto render` change bien `_site/bureau.html`. Décision, mesures et voies écartées dans `.agents/design/DESIGN-LUA-BUREAU.md`.
- Chemins de photos absolus (`/_resources/img/bureau/<fichier>`), ce qu'écrit de toute façon le `public_folder` de la collection à l'upload. Quarto les réécrit en relatif à la page au render, y compris depuis un `RawBlock` Lua.

### 2. `_variables.yml` : non fait, non prioritaire

- Tenté : collection `files` avec exposition sélective des champs métier.
- Le blocage qui l'avait fait écarter (champs non déclarés écrasés au save) n'existe pas. Mesuré le 2026-12-04 sur Sveltia 5.4.1, mode dépôt local, avec une collection partielle (`year`, `social.mail.href`) : aucune clé perdue, seule la valeur éditée change, les shortcodes de `social.*.text` restent intacts. Aucun refactor préalable n'est requis.
- Coût réel d'un save : le fichier est réécrit (champs déclarés en tête, le reste trié par ordre alphabétique, lignes vides supprimées) et les commentaires disparaissent, dont `# map_alt` et le chemin commenté derrière `docs.trombi`.
- Non priorité pour l'instant.

### 3. `formulaire.qmd` — priorité basse

- Contenu minimal + iframe Airtable (anciennement `aide.qmd`, renommé).
- Faisable mais rarement modifié.
- À faire seulement si demande explicite.

### 4. `index.qmd` — à exclure

- HTML custom (bloc logo, icônes sociales en dur avec `{{< var social.*.href >}}`).
- Aucun champ structuré exposable proprement.
- Reste en édition code.

## Pièges

- **Widget `markdown`** : Sveltia reformate le markdown au save (ré-indentation, normalisation). Peut casser :
  - Shortcodes Quarto `{{< var ... >}}`, `{{< iconify ... >}}`
  - Divs custom `::: {.classe}`
  - **Solution** : pour tout body contenant du Quarto non-trivial, utiliser `widget: text` (raw, pas de parsing).
  - Dégât constaté le 2026-10-22 et toujours ouvert, les collections `blog` et `guide` étant toujours en `widget: markdown` : le tableau de `guide/06-autres-activités.qmd` privé de sa ligne de séparation avec des `\n\n` littéraux dans les cellules, donc rendu en une ligne de texte agglutinée.
- **Schéma frontmatter** : toute modif du frontmatter dans le code est répliquée dans `admin/config.yml` pour que le formulaire reste complet. Un champ non déclaré survit au save, mais le frontmatter est réordonné et ses commentaires disparaissent (`AGENTS.md` § Sveltia CMS).
- **Chemins médias** : Sveltia écrit les uploads dans `media_folder`. Configurer par collection pour éviter que tout atterrisse au `media_folder` global (`_resources/sveltia/`, dossier supprimé du disque le 2026-10-23 après six mois vide ; les lignes de `admin/config.yml` restent, les docs Decap donnant le `media_folder` de premier niveau comme requis, mais plus aucune collection ne peut le recréer depuis la suppression de `todo` le 2026-10-23 : les trois restantes portent toutes un override). Conventions actuelles : `blog` colocate (`media_folder: ""`), `guide` écrit dans `guide/_resources/`, et les images chargées hors CMS suivent la répartition de `AGENTS.md` § Architecture, puce « `_resources/` splits three ways » (`_resources/img/` servi, `_resources/assets/` sources de design, `_resources/docs/` documents publiés).
- **Noms de fichiers téléversés** : slugifiés depuis le 2026-10-23 via `media_libraries.all.slugify_filename: true`, option que Sveltia laisse à `false` par défaut (https://sveltiacms.app/en/docs/media). Sans elle, un nom accentué ou porteur d'une apostrophe arrivait tel quel dans le dépôt, et le lecteur Markdown inline du shortcode bureau le réécrivait en chemin mort ; `.agents/design/DESIGN-LUA-BUREAU.md` § « Contributor text reaches the page as raw HTML » porte la mesure et la seconde couche, côté Lua.
- **Editorial workflow** : `publish_mode: editorial_workflow` est ignoré par Sveltia CMS (non implémenté, prévu avant 1.0). Les saves vont directement sur `main`.

## Statut

- [x] Étape 1 — `bureau.qmd` collection `files` : opérationnelle, un save CMS sur `_resources/bureau.yml` atteint le site (2026-10-23)
- [~] Étape 2 — `_variables.yml` non fait : plus de blocage technique (2026-12-04), non prioritaire
- [ ] Étape 3 — `formulaire.qmd` (optionnel, sur demande)
- [ ] `guide.qmd` cover page in the CMS: deferred 2026-11-21, design and test-save checks in `PLAN-DEFERRED.md` (row "Make `guide.qmd`")
- [x] Documenter les conventions CMS dans `AGENTS.md` une fois stabilisé
