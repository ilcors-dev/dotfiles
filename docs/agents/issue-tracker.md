# Issue tracker: Local Markdown

Issues, specs, and notes for this repo live as markdown files in `.agents/notes/`. The root `.gitignore` ignores this directory. Never add its files to Git.

## Keep work local

This is the default. Only an explicit request from the user in the current conversation overrides it.

- Do not push branches, tags, or commits to any remote.
- Do not create, edit, comment on, or close GitHub issues or pull requests.
- Do not create or apply GitHub labels.
- Local commits and local branches are allowed.

## Conventions

- One feature per directory: `.agents/notes/<feature-slug>/`
- The spec is `.agents/notes/<feature-slug>/spec.md`
- Implementation issues are one file per ticket at `.agents/notes/<feature-slug>/issues/<NN>-<slug>.md`, numbered from `01`, never a single combined tickets file
- Triage state is recorded as a `Status:` line near the top of each issue file (see `triage-labels.md` for the role strings)
- Comments and conversation history append to the bottom of the file under a `## Comments` heading

## When a skill says "publish to the issue tracker"

Create a new file under `.agents/notes/<feature-slug>/` (creating the directory if needed). Do not publish to GitHub.

## When a skill says "fetch the relevant ticket"

Read the file at the referenced path. The user will normally pass the path or the issue number directly.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a file with one **child** file per ticket.

- **Map**: `.agents/notes/<effort>/map.md` (the Notes / Decisions-so-far / Fog body).
- **Child ticket**: `.agents/notes/<effort>/issues/NN-<slug>.md`, numbered from `01`, with the question in the body. A `Type:` line records the ticket type (`research`/`prototype`/`grilling`/`task`); a `Status:` line records `claimed`/`resolved`.
- **Blocking**: a `Blocked by: NN, NN` line near the top. A ticket is unblocked when every file it lists is `resolved`.
- **Frontier**: scan `.agents/notes/<effort>/issues/` for files that are open, unblocked, and unclaimed; first by number wins.
- **Claim**: set `Status: claimed` and save before any work.
- **Resolve**: append the answer under an `## Answer` heading, set `Status: resolved`, then append a context pointer (gist + link) to the map's Decisions-so-far in `map.md`.
