# AGENTS.md

This file provides guidance to coding agents working in this repository.
It is the single source of the project instructions: the root `CLAUDE.md` only imports it for Claude Code.

## Project

Quarto website for the ALISP (Association Lilloise des Internes de Santé Publique), published at [alisp.fr](https://alisp.fr).
Production host is Netlify, and `_publish.yml` holds that target alone (the quarto-pub and Posit Connect Cloud mirrors were dropped 2026-10-22).

Language is French (`lang: fr` in `_quarto.yml`).
Content is mostly editorial (blog, guide), not an app.

Before touching DNS, mail, or anything OVH-side, read `.agents/plan/PLAN-INCIDENT-OVH.md`.

## Tracking notes

The notes live in `.agents/<type>/` (`plan/`, `design/`, `handoff/`) and are tracked by this repository, which is public: every note and every commit message is published at the next push (user's ruling, 2026-12-09).
Four paths stay out, named in the root `.gitignore`:

- `/.agents/handoff/`: transient handoff buffers.
- `/.agents/screenshots/`: verification captures.
- `/.agents/plan/PLAN-INCIDENT-OVH.md` and `/.agents/plan/PLAN-SECURITY.md`: live security matters.

Every other note is published by default, so a new note is checked against this list before the commit that adds it.

Every security finding (a weakness of the site, the CMS, its sign-in, the accounts or the hosting, whatever its severity) goes to `.agents/plan/PLAN-SECURITY.md`, never to `.agents/plan/PLAN-DEFERRED.md`, the published backlog, and none of its detail goes into this file, a published note or a commit message.
A finding written to a published file is public from the next push, and only a rewrite of public history removes it.
No mechanism enforces this: it rests on reading this section.
Rationale in `.agents/design/DESIGN-AGENTS-MIGRATION.md`.

## Commands

```bash
quarto preview                       # live preview with auto-reload
quarto render                        # build full site to _site/
quarto render path/to/file.qmd       # render a single page
```

Production deploys automatically via Netlify CI on every push to `main`, with the Quarto release pinned by the plugin input `version` in `netlify.toml`: it is bumped deliberately after a local render and layout check, and takes the GitHub release tag with its leading `v` (the plugin resolves it by exact tag, so `1.11.9` fails).
A `QUARTO_VERSION` build variable in Netlify would override it.
No npm lockfile is tracked, on purpose: `^0.0.5` already holds the plugin itself to that version.
`quarto publish netlify` still works as a manual fallback.

No computation engine runs: the site holds no R or Python chunk since 2026-10-23, so there is no `freeze` and no `_freeze/`, and a render needs nothing but Quarto.
A full `quarto render` is usually required after structural YAML changes (per-page renders can miss inherited config from `_quarto.yml`).

## Architecture

Pages root → navbar (`_quarto.yml`): `index.qmd`, `bureau.qmd`, `blog.qmd`, `guide.qmd`, `formulaire.qmd`, `404.qmd`.

Non-obvious structural points:
- The member cards of `bureau.qmd` take one line, `{{< bureau-cards >}}`; the rest of the page is markup of its own, including a map iframe fed by `links.map` and a trombinoscope iframe fed by `docs.trombi`.
Member data lives in `_resources/bureau.yml` (key `bureau:`), and the `_lua/bureau-cards.lua` shortcode emits the whole `.bureau-grid` div, so the cards have no markup in the page.
The shortcode is registered under the project-level `shortcodes:` key of `_quarto.yml`.
Rationale, measurements and rejected placements in `.agents/design/DESIGN-LUA-BUREAU.md`.
- `blog.qmd` and `guide.qmd` live at root: they duplicate frontmatter config from the corresponding `_metadata.yml` (which only applies to files in the same directory).
- `guide/*.qmd` carries an `NN-` numeric prefix, which is what orders the sidebar (`contents: guide` in `_quarto.yml`).
The set is a mix: `04-stages-gardes.qmd` is finished content, `02-structure.qmd` still holds placeholders (`XXXXXX` email, editorial notes).
Check for placeholder markers before reviewing a guide page as final.
- `_resources/` splits three ways: `img/` holds the site-wide assets pages reference (kebab-case names), `assets/` the design sources (`.odp`, `.odg`, `.xcf`, intermediate PNG and SVG), and `docs/` the published documents.
Quarto copies into `_site/` only what a page references, so `assets/` never reaches the published site, which is the point of the split.
A section's own images sit beside its pages instead, in `guide/_resources/` for the guide and in each post's folder for the blog, which is what the matching CMS collection's `media_folder` writes to.
- The theme lives in `_theme/` (`theme-*.scss`, `fonts.css` and the Luciole files of `fonts/`), declared under `format: html:` in `_quarto.yml`, which also sets `title-block-banner: false` (opt in explicitly per page).
It left the local extension `_extensions/hebstr-template/` on 2026-12-09 (user's decision): the theme is specific to this site, and with a custom format a page writing `format: html:` silently loses the whole theme.
Every page and `_metadata.yml` therefore nests its options under `html:`.
`fonts.css` keeps page-relative `url("fonts/...")`: Quarto serves it at `_site/_theme/fonts.css` with its fonts beside it (measured 2026-12-09, Quarto 1.11.9).

### Sveltia CMS (`admin/`)

Served at `/admin`.
CMS saves commit directly to `main`.
Collections: `blog`, `guide`, `bureau`.
`TODO.md` is the user's personal scratchpad, untracked and git-ignored since 2026-10-23, so the `todo` single-file collection that edited it is gone; every remaining collection carries its own `media_folder` override, which leaves the top-level `media_folder` unreachable.

Rule: any frontmatter schema change must be mirrored in `admin/config.yml`, which is what the editing form shows.
An undeclared key is not editable there but survives a save, nested keys, list-item keys and an undeclared body included.
A save rewrites the whole YAML file or frontmatter: declared fields first in schema order, the others sorted alphabetically, quoting normalized, comments and blank lines gone (measured 2026-12-04 on Sveltia 5.4.1 in local repository mode, on `_variables.yml`, `bureau.qmd` and a blog post).

Before changing `backend.auth_scope`, the CMS sign-in or the repository's visibility, read `.agents/plan/PLAN-SECURITY.md`.

`media_libraries.all.transformations` re-encodes AVIF, GIF, HEIC, JPEG, PNG and WebP uploads of the CMS to WebP, which drops their EXIF metadata (GPS included) before they reach a public repository.
Other formats, animated GIF, PNG and WebP, an upload whose re-encoding fails (HEIC excepted, which raises an error) and any file added outside the CMS keep their metadata (read in the Sveltia 5.0.6 bundle).

`admin/index.html` loads Sveltia unpinned from unpkg on purpose (accepted risk, user's decision 2026-11-29): Sveltia discourages pinning, a pinned CMS would not get fixes in a volunteer association, and an `integrity` hash on the entry script would not cover the chunks and libraries it then imports from the CDN.

### Selective build skipping (`netlify.toml` `ignore`)

`netlify.toml` sets `ignore = "bash _netlify/ignore-build.sh"`.
Netlify runs this command before every CI build: exit 0 skips the deploy, exit 1 builds.
The script diffs `CACHED_COMMIT_REF..COMMIT_REF` and skips the deploy when a push touches **only** repo-internal files that don't affect the rendered site (currently `README.md`, the notes of `.agents/`, `AGENTS.md` and the root `CLAUDE.md`).
The commit is still pushed to `main`; only the Netlify deploy is cancelled.
A mixed commit (ignored file plus anything else) builds normally, and a missing `CACHED_COMMIT_REF` (first build, cleared cache) always builds.

Every other doubt builds too, and the exit code is always 0 or 1, never a raw git error code: the decision defaults to "build" and only a confident "nothing but ignored files changed" flips it to "skip".
Two more guards build: `CACHED_COMMIT_REF` equal to `COMMIT_REF` (a re-deploy, or an amend or force-push to the same tip), where the empty range would otherwise read as "no changes", and a `CACHED_COMMIT_REF` that is not reachable in the clone, where the two commits cannot be compared safely.
The skip itself rests on `git diff --quiet`, which exits 0 when the range holds no change outside `ignored_paths`.

Checked 2026-12-06 against the real history: no cached ref, the same ref twice and an unreachable ref each exit 1, a README-only commit exits 0, a range with other files exits 1.

To exclude another internal path from deploys, add a git pathspec line to `ignored_paths` in `_netlify/ignore-build.sh` (e.g. `":!_tmp/**"`).
This only affects CI builds triggered by push; manual `quarto publish netlify` is unaffected.

## Conventions specific to this project

- Commit messages are written in French in this repository (user's decision, 2026-10-22), overriding the global English rule.
  The Conventional Commits `type(scope):` prefix stays as it is.
- Variables: never hardcode social URLs, contact info, or document paths: add them to `_variables.yml` and reference via `{{< var ... >}}`.
- No code chunk and no computation engine: generated markup comes from Lua.
  `_lua/` holds the project's shortcodes, `rules/lua.md` governs them, and the gate tooling it requires (`stylua.toml`, a hand-managed `.luarc.json`, a vendored `.luals/`) sits at the repository root.
  Reintroducing R would also bring back a `freeze`, which `.agents/design/DESIGN-LUA-BUREAU.md` records as what kept a CMS save from reaching the site.
- `html-math-method: mathml` in `_quarto.yml` keeps third-party math scripts off the site: the default loads polyfill and MathJax from two CDNs without integrity, on the same origin as `/admin`, whose sign-in token sits in `localStorage`.
  Any new third-party script on a page shares that exposure.
- Both image-path forms resolve and Quarto rewrites each page-relative at render: root-absolute in Markdown and in YAML, which is what the CMS collections' `public_folder` writes at upload, and page-relative beside the page.
  `_resources/bureau.yml` holds the root-absolute form and the bureau cards come out as `./_resources/img/bureau/...`, so Quarto's rewriting reaches inside a Lua `RawBlock` too (measured 2026-10-23); the `guide/01-lille.qmd` figure holds the page-relative form (`_resources/guide-transport.jpg`).
- Theme changes go in `_theme/theme-*.scss`, not inline styles.
- A movement triggered by interaction (a hover or focus `transform`) goes inside `@include motion`, the mixin of `theme-base.scss` that applies it only without a reduced-motion preference.
  Two things stay outside: the embed spinner, a small loading indicator that says nothing when frozen, and a `transform` that is layout, such as the scaling of the `.embed-form` iframe.
- Both article card listings draw their own `outline` on keyboard focus, and it is not redundant with the border colour change: in Chromium, Quarto's focus ring does not paint around an inline link that wraps a block (the home card link, the blog description link), and the border change alone is 1.7:1 in dark mode (measured 2026-12-04).
- A `url()` in a theme SCSS must be root-absolute (`/_resources/img/...`): the compiled stylesheet lands in `_site/site_libs/bootstrap/`, so a project-relative path resolves against that directory and 404s.
  The `.index-logo-lille` mask shipped broken this way until 2026-10-22, with the pre-existing `url("_resources/images/sym.svg")` reaching the browser verbatim.
  Read the compiled CSS after any such edit, never a screenshot.
- The theme down-scales the whole site via a global `zoom: $site-zoom` (`$site-zoom: 0.8` in `theme-base.scss`), because the site was authored against an 80%-zoomed browser.
  Consequence: `zoom` desyncs `vh` from the viewport, so a full-viewport height must use `calc(100vh / $site-zoom)`, never a bare `100vh`.
  Two Quarto layout rules are already compensated this way (sticky footer via a `body.nav-fixed` flex column; sidebar `max-height`).
  The sidebar one needs its `!important` to beat the inline `max-height` that `quarto-nav.js` writes on `.sidebar` elements: without it, the guide sidebar is 607px high in a 900px viewport (measured 2026-12-05 in Chromium, Quarto 1.11.9).
  Dropping the global `zoom` for a rem-based refactor is logged in `.agents/plan/PLAN-DEFERRED.md`.
- `.luarc.json` is hand-managed and tracked, carrying no `Generator` key so Quarto leaves it alone, and pointing at the vendored stubs of `.luals/` by relative path.
  Quarto's editor extension would otherwise write an absolute-path copy and re-add it to `.gitignore`: keep the entry out.
  Re-sync command and source paths are in the file's own `_vendored` key.
- `.gitignore` carries both `**/.quarto/` and `/.quarto/` on purpose.
  The glob is what covers a nested cache such as `_resources/.quarto/`; the anchored literal looks redundant but Quarto tests for that exact string and re-appends it, after a blank line, on any render that does not find it.
  Measured twice on 1.10.19 with a bare `quarto render 404.qmd`: 2026-10-22 against the older pair `.quarto/` + `/.quarto/`, and again 2026-10-23 when `**/.quarto/` alone replaced both, which Quarto did not accept as a match.
  Deleting the literal buys a dirty working tree at the next render; keeping the two adjacent is stable across renders.
- `formulaire.qmd` iframe uses `sandbox="allow-scripts allow-same-origin ..."`: both tokens are required by Airtable's embed (it needs `allow-same-origin` relative to `airtable.com`, not `alisp.fr`).
  The combined use is intentional, not a security mistake.

### Page-level layout customization

Quarto grid options (`sidebar-width`, `body-width`, `margin-width`) are **not honored** at the page-level via a top-level `grid:` key.
Two working approaches:

**Preferred**: nest under the format key in the page frontmatter.
Quarto recompiles a page-specific `grid-template-columns` for this file only.

```yaml
format:
  html:
    grid:
      sidebar-width: 0px
      body-width: 1300px
      margin-width: 400px
```

**Fallback for edge cases**: `include-in-header: text: "<style>..."` to inject page-scoped CSS overrides.
Use sparingly; prefer scoped SCSS rules in `theme-base.scss` when the same rule applies to a predictable set of pages (e.g. via `body:has(#listing-blog-posts) ...`).

For adding a class to `<body>` on a specific page, use `body-classes: <name>` (not `html-body-classes`).

### `_metadata.yml` scope

`_metadata.yml` applies **only to files in the same directory or sub-directories**.
Moving `blog/index.qmd` to `blog.qmd` (project root) severs this inheritance: duplicate the relevant keys in the moved file's frontmatter.
Same pattern for `guide/index.qmd` → `guide.qmd`.

### Listing `contents` globs

A listing at a non-root path uses globs relative to the file.
Moving `blog/index.qmd` to `blog.qmd` requires changing `contents: ["**/*.qmd"]` to `contents: ["blog/**/*.qmd"]`, otherwise the listing matches the whole site.
