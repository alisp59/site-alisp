# DESIGN-AGENTS-MIGRATION.md

The tracking notes of this project leave the nested repository `.claude/` for `.agents/<type>/`, tracked and published by the parent repository, with named exclusions.
Approved by the user on 2026-12-09, eight decisions together.
It applies the project-level layout of `~/dotfiles/.agents/design/DESIGN-AGENT-LAYOUT.md` and settles, for this project, the two points its section "Open" left to the first un-nesting: the root of the notes repository and where `AGENTS.md` lives.

## Decision, eight parts approved together

1. **The parent repository tracks `.agents/` and `AGENTS.md`, and publishes them** (ruled by the user on 2026-12-09). This is the `~/dotfiles` form (`DESIGN-CLAUDE-REPO.md`, section "The premise that chose the nested form fell, and one refusal did not (2026-11-07)"). The repository is public, so the notes and every tracking commit message are public from the first commit that carries them.
2. **Four paths stay out**, named in the root `.gitignore`: `/.agents/handoff/` (transient buffers), `/.agents/screenshots/` (image artefacts), `/.agents/plan/PLAN-INCIDENT-OVH.md` and `/.agents/plan/PLAN-SECURITY.md` (live security matters). Every other note is published by default.
3. **Renames and one split**: `DEFERRED.md` becomes `plan/PLAN-DEFERRED.md`, `INCIDENT-OVH-2026-08-29.md` becomes `plan/PLAN-INCIDENT-OVH.md`, `PLAN.md` becomes `plan/PLAN.md`, `DESIGN-LUA-BUREAU.md` goes to `design/`, the handoff buffers go to `handoff/` unedited, and the ignored `.claude/screenshots/` goes to `.agents/screenshots/` (`DESIGN-AGENT-LAYOUT.md`, section "Verification captures follow the notes"). The three rows of `DEFERRED.md` that describe live security matters move verbatim to `plan/PLAN-SECURITY.md`.
4. **The nested history is archived as a bundle under `~/archive/` and not imported**, and `.claude/.git` is removed. The bundle is `~/archive/pro-misc/site-alisp-claude-notes-2026-12-09.bundle`, 22 commits on `main`. Every past version of the two excluded notes sits in it, so no filtered import was weighed.
5. **`AGENTS.md` at the root is the single source of the project instructions**, made from `.claude/CLAUDE.md`, and a root `CLAUDE.md` holding `@AGENTS.md` is created, the project having none on 2026-12-09 (premise 5 of `DESIGN-AGENT-LAYOUT.md`). Two passages of the former `CLAUDE.md` belong with the excluded notes: the section "Project" paragraph on OVH and the `auth_scope` paragraph of "Sveltia CMS (`admin/`)". They become bare pointers to those notes. `inject-project-context.sh` is changed in `~/dotfiles` so that this root `CLAUDE.md` is no longer reported as a legacy file to relocate.
6. **`_netlify/ignore-build.sh` skips notes-only pushes**: `ignored_paths` gains `.agents/**`, `AGENTS.md` and `CLAUDE.md`.
7. **A root `prek.toml` keeps the gate the nested repository had**: `gitleaks`, `check-merge-conflict`, and `end-of-file-fixer` scoped to `^\.agents/` as in `~/dotfiles`, at the revisions `.claude/prek.toml` pins. `.claude/prek.toml` is deleted, prek not discovering a sub-project file (`DESIGN-CLAUDE-REPO.md`, same section).
8. **Every security finding goes to `plan/PLAN-SECURITY.md`, never to `plan/PLAN-DEFERRED.md`**: the rule is written in `AGENTS.md`.

`.claude/` itself was removed on 2026-12-10, `settings.local.json` included (the user's call); the root `.gitignore` keeps `/.claude/` so that a `settings.local.json` Claude Code writes again stays out of the public repository.

## Why the parent form, against a nested repository at `.agents/`

It is the user's own precedent for un-nesting, and it costs no tool change beyond the one premise 5 already owes (`inject-project-context.sh`): section 5 of the `commit` skill tells it apart by `git -C <project>/.claude rev-parse --show-toplevel`, which resolved to the project root once `.claude/.git` was gone. Since `.claude/` itself left on 2026-12-10, section 5 is skipped here by its structural test (no `.claude/`, a note folder under `.agents/`), the same that covers `~/dotfiles`.
It also has a reader specific to this project: the association's board changes, and a clone gave a successor neither the instructions nor the notes, all of them ignored by the parent until now.
What it gives up: the history in place, which survives only in the bundle, and the privacy of a note by default.

## The confidentiality read of 2026-12-09 drew the exclusion list

Every note was read in full before the form was proposed: `PLAN.md`, `DEFERRED.md`, `DESIGN-LUA-BUREAU.md`, `INCIDENT-OVH-2026-08-29.md` and `CLAUDE.md`.
`PLAN.md` and `DESIGN-LUA-BUREAU.md` are publishable as they stand.
`DEFERRED.md` is publishable once its three security rows leave it; the rest is an ordinary backlog. Two of its remaining rows are hardening items, the missing Content-Security-Policy and the Iconify runtime fetch: they stay published, as this read ruled, and the rule of part 8 governs findings written after 2026-12-09.
The incident note stays out until the matter it records is closed, which was not re-checked on 2026-12-09 (it needs a request to the OVH side, asked of the user first).
No credential was found in any note.
The nested commits carry every version of the two excluded notes, which is why the history is archived rather than imported.

## The routing rule is the weakest assumption, and no mechanism backs it

The form holds as long as a security finding lands in `plan/PLAN-SECURITY.md`. A finding written into `plan/PLAN-DEFERRED.md`, the default destination of a review, is published by the next commit, and only a rewrite of public history removes it (`reference_git_history_redaction`).
A deny-by-default `.agents/.gitignore` would not close this: it protects a new file, never a new row in a published one.
Untested: it rests on sessions reading `AGENTS.md`.

## Measured before the decision (2026-12-09)

- A render of a copy of the tracked files plus `.agents/plan/PLAN.md`, `.agents/design/DESIGN-X.md` and a root `AGENTS.md`, Quarto 1.11.9, exits 0 and puts none of them in `_site/`: `project.render` excludes root `*.md`, and the dot-directory is skipped.
- Moving a clone's `.git` from `.claude/` to `.agents/` with the notes renamed into their type folders gives `R100` for all four under `git diff --cached -M`. The commit was refused by `git-write-guard.sh` and not bypassed, so `git log --follow` itself stays untested. The parent form imports no history, so this only matters to the rejected nested form, where the move commit would have had to hold pure renames.
- Of the 11 nested `.claude/` repositories under `~/Documents`, 7 have a public parent. This ruling is a precedent for the other six, not a decision for them.

## Rejected

- **A nested repository at `.agents/`** (the root follows the notes): no publication and history in place, for five tool changes in `~/dotfiles` (section 5 of `commit`, `repo_of` and the nested status read of `peer-notice.sh`, `default_root` of `refs-lint.py`, the `_meta/profiles/prek.toml` excludes) plus an `AGENTS.md` reached through a root symlink no agent was tested on. Disqualified once the user ruled publication: its cost buys only the privacy part 2 already gives the sensitive notes. It stays the answer for a project whose user refuses publication.
- **Staying nested**: the dual-path reading works, but it keeps `AGENTS.md` versioned nowhere, against the user's decision to un-nest.
- **Two nested repositories**: `DESIGN-AGENT-LAYOUT.md`, section "Nested projects hold only notes, so the root question waits for the un-nesting".
- **A deny-by-default `.agents/.gitignore`**: the section on the routing rule.

## Open

- **Whether the matter of `plan/PLAN-INCIDENT-OVH.md` is closed.** If it is, the note can be re-read for publication.
- **`handoff/HANDOFF-CMS.md` still cites the nested layout** (`.claude/DEFERRED.md`, `.claude/CLAUDE.md`, `.claude/` as a repository with no remote): moved unedited, as the buffer carries its own workstream. Whoever consumes it routes what it records by `AGENTS.md`, section "Tracking notes".
- **opencode's reading of a root `AGENTS.md`**, recorded from upstream and not re-tested (`DESIGN-AGENT-LAYOUT.md`, "Open").
