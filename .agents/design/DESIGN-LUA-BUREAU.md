# Replacing R with Lua on the bureau page

Design approved 2026-10-23. It settles where the Lua lives, how it is registered, what the call site looks like, and what happens to the freeze machinery once no R chunk remains. The direction itself (no R left in the site, generated markup produced by Lua) was settled 2026-10-22 and is not reopened here.

## The shortcode is a project-level file, not an extension contribution

One Lua file at `_lua/bureau-cards.lua`, declared under the project-level `shortcodes:` key of `_quarto.yml`. It reads `_resources/bureau.yml`, and `{{< bureau-cards >}}` in `bureau.qmd` renders the whole `.bureau-grid` div, so the call site is a single line with no surrounding div to keep in sync.

`shortcodes:` is a native document-render key (Quarto's own `share/schema/document-render.yml`, entry `shortcodes`), so registering Lua costs no extension wrapper.

The code idiom comes from the sibling project `~/Documents/packages/quarto-hebstr-doc`, which already does the same job: `read_sidecar()` in `_extensions/hebstr-doc/filters/filetree.lua` opens the sidecar with `io.open` and parses it with `pandoc.read("---\n" .. text .. "\n---\n", "markdown")`; `in_project()` resolves the path against `quarto.project.directory`, because pandoc runs with the document's directory as working directory; `is_project_relative()` refuses an absolute or upward path so the shortcode cannot become an arbitrary-file reader. The shortcode there returns a `pandoc.Div` of `pandoc.RawBlock("html", ...)`, which is the shape needed here too.

What is deliberately *not* copied from that precedent is the placement. There the shortcode is the extension's product; here `_extensions/hebstr-template` was a theme carrying formats, SCSS and fonts, and the `bureau.yml` schema is specific to this site. Keeping the shortcode out of the theme was what let `hebstr-template` be extracted or copied to another site without carrying dead weight. Since 2026-12-09 no theme extension is left, `_extensions/` holding only the third-party `mcanouil/iconify`: the theme moved to `_theme/` under `format: html:`, so the placement question is settled by the project layout itself (`_lua/` beside `_theme/`), and the extraction argument no longer applies.

`_lua/` at the repository root rather than a subdirectory of `_resources/`: the project `AGENTS.md` documents `_resources/` as a three-way split of assets (`img/`, `assets/`, `docs/`), and putting code there would contradict that contract.

## Three measurements made the approach safe to pick

Measured 2026-10-23 on Quarto 1.10.19 and pandoc 3.10, in a throwaway project outside the repository:

- the project-level `shortcodes:` key is honoured with no extension involved;
- a `/_resources/img/bureau/<file>.jpg` written into a `RawBlock` by the shortcode comes out as `./_resources/img/bureau/<file>.jpg` in `_site/`, and the asset is copied. Quarto's path rewriting is therefore not a service that only knitr's output received, which was the one thing that could have forced a different photo-path convention;
- the only difference against the markup rendered today is whitespace inside `<h2>` and `<p>` (a raw block comes out verbatim, where pandoc currently puts the inline content on its own line). Byte identity is reachable by matching the newlines in the Lua template, and the implementation took it: `_site/bureau.html` came out byte-identical on 2026-10-23, the `anchored` class and `data-anchor-id` that Quarto's post-processor adds to the first `<h2>` included.

That byte-identity was the migration's acceptance criterion and nothing more, so the `anchored` class it certified is not an endorsement.
`bureau.qmd` carries `anchor-sections: false` since 2026-10-23: Quarto was stamping `anchored` on all five names and `data-anchor-id="qui-sommes-nous"`, the id of the enclosing section, on the first, so `anchorJS.add('.anchored')` hung a copy-link anchor on every member name and the first one resolved to the section rather than to the card.
The option drops `anchor.min.js`, the five `anchored` classes and the anchorJS init, and leaves the elements and their classes untouched, so no SCSS follows.
The inert `data-anchor-id` stays on the first name, Quarto writing it whatever the option says, and nothing reads it once the script is gone.
Rejected: emitting `<p class="bureau-nom">` instead of `<h2>`, which is what the review proposed.
Both cross-model checks called it the wrong trade: it drops the `font-weight`, `margin-bottom` and `line-height` the `<h2>` contributes, so it owes an SCSS edit and a visual re-measurement, and the heading outline it would remove is arguably useful, five names reading as sub-items of "Qui sommes-nous ?" under heading navigation on a page that carries no table of contents.

Weakest assumption: this holds as long as Quarto rewrites `src` attributes inside raw HTML blocks produced by a shortcode. If that ever stops, the photos stay at `/_resources/...` absolute from the domain root, which works on alisp.fr and breaks only a preview served under a sub-path.

## No luaunit suite, and why that is not laziness

The sibling project's `tests/run.lua` and `tests/test_filetree.lua` exist because `filetree.lua` is 865 lines of filesystem heuristics shipped as a reusable extension. Here the shortcode is about 130 lines, has one consumer, and probes no filesystem: a `quarto render` plus a diff of `_site/bureau.html` catches every regression it can have.

What would overturn this: the shortcode gaining options (sorting, missing-field handling, profiles). The layout to copy then is the sibling's, named above.

The Lua *gate* tooling is not optional in the same way. `rules/lua.md` requires, committed at the repository root: `stylua.toml` (spaces, width 2), a hand-managed `.luarc.json` with relative paths and un-gitignored, and a vendored `.luals/` holding the stubs copied from `/opt/quarto/share/lua-types/` and `/opt/quarto/share/lua-plugin/plugin.lua` (49 files, 276 K measured 2026-10-23). Without them `lua-language-server --check` reports a false `undefined global pandoc` on every AST call, which is exactly what the editor already does on the vendored `_extensions/mcanouil/iconify/iconify.lua`.

Two LuaCATS annotations earn their place in the shortcode and are not decoration: the stubs type `doc.meta.<key>` as the whole `pandoc.MetaValue` union, which `ipairs` and a field access both reject, so `read_members()` declares `---@return pandoc.MetaList|nil` and each runtime type guard is followed by the `---@cast` that tells the checker what the guard established. Without them the gate fails on `param-type-mismatch`.

`is_project_relative()` is the one function of the precedent that is *not* carried over. It exists there to stop a user-supplied `annotations=` path from turning the shortcode into an arbitrary-file reader; here the path is the constant `_resources/bureau.yml` and the shortcode takes no attributes, so the guard would validate a literal. It comes back with the first option that lets a caller name a file.

## The other two R call sites need no design

`index.qmd`: the five `social_icon()` inline calls become static HTML inside the existing `{=html}` block, with `{{< var social.*.href >}}` written literally (resolution inside a raw HTML block was verified 2026-10-22). The `<iconify-icon>` elements reproduce today's output, and the iconify script keeps arriving through the `{{< iconify >}}` calls in the `_quarto.yml` navbar and footer, which are on every page.

`guide/01-lille.qmd`: the `knitr::include_graphics()` chunk becomes a markdown image carrying `{width=800}`. The attribute is what knitr used to supply, and dropping it was measured on 2026-10-23 to widen the figure from 640 to 914 CSS px, the full column: the 1600×1600 source has no intrinsic cap and `img-fluid` then fills the container. With the attribute back the rendered width is 640 again (800 × the global `zoom: 0.8`) and the only markup left to change on that page is the pair of knitr `cell` / `cell-output-display` wrapper divs, which go.

## Decommissioning, approved as part of the same decision

- `execute: freeze: auto` leaves `_quarto.yml`, and `_freeze/` leaves both the disk and git (6 tracked files). With no chunk left the key is inert, and a tracked `_freeze/` would read as live machinery to the next session.
- The `knitr: opts_chunk:` block leaves `_extensions/hebstr-template/_extension.yml`. Only knitr reads it, and git keeps it. This binds this repository alone: it is not an argument about what a reusable copy of the theme should carry.
- `_resources/helpers.R` is deleted whole. Its three functions (`glue_qmd()`, `social_icon()`, `bureau_card()`) have no other consumer, recounted 2026-10-23.
- The `_quarto.yml` footer claim "Site conçu avec R et Quarto" loses its R mention, with the `r-project` iconify call. It is a verifiable statement published on the site, and it becomes false.

## What the shortcode does when the data is wrong

Exercised 2026-10-23 in a throwaway project outside the repository, one case per guard. Each emits a `(W) bureau-cards:` warning and **the render still exits 0**: a malformed `bureau.yml` degrades the page instead of failing the Netlify build.

```
| Case                     | Result                                      |
|--------------------------|---------------------------------------------|
| file absent              | no card, warning naming the resolved path   |
| YAML unparseable         | no card, warning carrying pandoc's error    |
| no `bureau:` key         | no card, warning naming the file            |
| entry missing a field    | that card skipped, the others render        |
| entry with an empty field| that card skipped, the others render        |
| entry not a mapping      | that card skipped, the others render        |
```

The two per-entry cases warn exactly once per bad entry, the message naming every faulty field of that entry rather than the first one found, so a hand edit that broke two fields is reported in one build instead of two, and leave the valid ones rendering; the closing `no card rendered from` warning is a second message on top, emitted only when `#cards == 0`, so it shows up when every entry fails and not otherwise.

Exiting 0 is the wanted behaviour for a CMS-fed page, and the published site is protected upstream rather than by the shortcode: no field of the `bureau` collection in `admin/config.yml` carries `required: false`, and Sveltia's field reference states "Unless explicitly set to `false`, fields are required by default" (https://sveltiacms.app/en/docs/fields, read 2026-10-23), so `/admin` refuses an incomplete save. Its one documented exception does not apply here: a required field may be left empty in an Editorial Workflow draft, and Sveltia implements no editorial workflow, which is why `PLAN.md` records every save as landing straight on `main`. The only route to a missing or empty field is a hand edit of the YAML or a direct commit, where the warning in the build log is the signal.

The decision stands, and two of the arguments that supported it do not, so what holds it up is worth stating accurately (reviewed 2026-10-23, both cross-model checks rejecting the finding that asked for a hard failure).
"A dropped card for a dead deploy" overstates the cost: Netlify keeps serving the last successful build, so a failed render leaves the published page showing every member correctly, and the maintainer is notified by email, where a successful build's log is read by nobody.
On that axis a hard failure leaves the published site in the better state, and the empty-field case emitted no warning at all until the guard above was added, so the stated signal did not even fire.
What keeps warn-and-degrade is the blast radius rather than the page: the CMS commits straight to `main`, so a render that aborts also blocks every unrelated content change in the same push, and the contributor gets no feedback either way.
That trade is the maintainer's to make, not a reviewer's, and it flips the day the data file acquires a writer other than `/admin` and a careful hand edit.

## Contributor text reaches the page as raw HTML, so two guards sit on the values

Both added 2026-10-23, after an adversarial review of the shortcode.

`escape()` runs on every stringified field before concatenation.
The cards are emitted as a `pandoc.RawBlock`, which pandoc does not escape, so a literal `<` or `&` in a name, a role or a description reaches the browser verbatim: a `<` followed by a letter opens a bogus start tag and swallows the rest of that card's markup, and an `&` followed by a known entity name is decoded.
Stored XSS is not the risk, and was measured not to be reachable: pandoc drops a whole tag (`stringify` returns the empty string on `<script>…</script>` and on an `<img>` carrying `onerror`), and the `smart` extension turns a double quote into a curly one, so neither a tag nor an attribute breakout survives the reader.
What survives is the corruption, silently and in production.

`protect_paths()` wraps each `photo:` value in a Markdown code span, placed inside a double-quoted YAML scalar, before `pandoc.read` sees the text.
The inline reader rewrites a path otherwise, measured on Quarto 1.10.19 and pandoc 3.10, each case producing a 404 image with no warning: `jean-d'arc.jpg` loses its straight apostrophe, `photo--bureau.jpg` gets an en dash, `photo...jpg` gets an ellipsis, `*photo*.jpg` loses the asterisks, and `/_resources/img/_bureau_/x.jpg` loses the whole `_bureau_` segment.
A code span is not inline-processed, so the value comes out literal, while the three prose fields keep the smart punctuation French typography wants.
The backticks sit inside a quoted scalar because YAML reserves a leading backtick and a plain scalar cannot start with one.
A value already quoted in the YAML, single or double, or holding a double quote, a backtick or a backslash, is left alone and counted, and the reader warns once with that count.
A trailing YAML comment (a `#` preceded by a space or a tab) is not part of an unquoted path, and a null (`~`, `null`, an empty or comment-only value) is left to the YAML reader, so the card is skipped as an empty field.
This replaces a positional scan of the raw `photo:` lines, which both cross-model checks of the review rejected for pairing values to members by file order: a code span keeps each value attached to its own member inside pandoc's own structure, so no alignment invariant exists to break.

The `<img>` carries an empty `alt` since 2026-10-23, where it used to repeat the member's name: the name sits in the adjacent `<h2>`, so the portrait is decorative and a name in the `alt` made a screen reader announce it twice, which is the case the W3C decision tree sends to an empty `alt` (WCAG H67).

The name is written with its own spaces since 2026-10-23, the `gsub("%s", "&nbsp;")` that used to replace them having gone.
It was presentation living in generated markup, and it reached the reader: the non-breaking space landed in the heading's text content, so copying a member's name off the page yielded U+00A0 and broke the paste that followed.
Nothing replaced it, no `white-space: nowrap` included, which both cross-model checks of the review agreed on against the reviewer's own suggestion: `nowrap` keeps the same latent failure, a name too long for the 290px card overflowing it instead of wrapping inside it.
Removing it changes nothing for the five current names, measured as 0 differing pixels between two 1400×1600 headless captures of the page, kept as `.agents/screenshots/bureau-nbsp-before.png` and `bureau-nbsp-after.png` (ignored, local only).
The order of the two string operations stopped mattering with it: while both were in place, `escape()` had to run first, a swap producing a visible `&amp;nbsp;`.

The CMS side carries the same fix at the source: `media_libraries.all.slugify_filename: true` in `admin/config.yml`.
Sveltia does not slugify an uploaded file name by default, its media documentation giving the option as `slugify_filename: true # default: false` (https://sveltiacms.app/en/docs/media, read 2026-10-23), so a contributor uploading `Jean d'Arc.jpg` had that exact name written into `_resources/bureau.yml` by the collection's `public_folder`.
The two layers are complementary rather than redundant: the option removes the realistic trigger for every future upload, and `protect_paths()` is what keeps the page correct for an asset already in the tree, for a hand edit of the YAML and for a direct commit, the three routes § "What the shortcode does when the data is wrong" already names as the ones the CMS cannot close.

## Rejected approaches

- **Shortcode contributed by `_extensions/hebstr-template`** (`contributes: shortcodes:`, the sibling's exact layout). Disqualified by the coupling: it welds site content to a theme that holds only formats, SCSS and fonts, and it would travel with the theme if that theme is ever extracted or copied.
- **Project-level filter matching the `.bureau-grid` class** instead of a shortcode. Disqualified on legibility: the call site would carry no visible marker of generated content, a renamed class would break the page with no render error, and the filter would run on every page of the site for the sake of one.
- **No code at all, Sveltia editing the body of `bureau.qmd`** with the five cards as literal divs. Disqualified by the objective of `PLAN.md` itself, which is editing without exposing Quarto code to contributors: it would put nested HTML in the CMS editor, reactivate the "Widget markdown" reformatting trap recorded in that plan, and give up per-field editing and `media_folder`-routed uploads.

## Open

Nothing. Implemented 2026-10-23; the two questions this section held are answered above, in § "Three measurements made the approach safe to pick" and § "The other two R call sites need no design".
