# Project: dsClusterAnalysisClient (to become dsClusterClient)

## What this repo is

A DataSHIELD client-side package: functions for cluster analysis. Its counterpart is
`nfdi4health/dsClusterAnalysis`. Moved to `nfdi4health` on 2026-12-14.

**Rename (decided 2026-12):** the package becomes `dsClusterClient` with
release 2.0.0, a breaking release; the GitHub repository is renamed after
it. The function names stay as they are (`ds.kmeans`, `kmeansDS`, ...).

## How to work here

- **Branches:** work goes into `dev` through pull requests from feature
  branches; `main` only gets releases, through a `dev` -> `main` pull
  request (`release-trigger.yml` checks, merges and starts
  `release-publish.yml`). Commits follow Conventional Commits
  (`commitlint.yml`): they decide the version.
- **Claude Code sessions** name every branch `agent-suggest/<type>/<topic>`
  (type as in the commit messages: `fix`, `feat`, `ci`, `docs`, ...) and
  open one pull request per branch into `dev`, never stacked on another
  branch. `cleanup-suggestion-branch.yml` deletes these branches once
  their pull request is closed.
- **Breaking changes:** before any commit that marks a breaking change
  (`type!:` or a `BREAKING CHANGE:` footer), and before any change that
  would break callers or users without such a marker, ask the maintainer
  first: what breaks (inputs, arguments, file formats, behaviour), for
  whom, and whether a non-breaking way exists.
- **Workflows** in `.github/workflows/` are short callers of
  `nfdi4health/datashield-workflows@v1`; read the workflow there instead
  of guessing what an input does. Issue triage runs on the API (the
  repository's Anthropic service account); the implementer runs in a
  private runner repository; the roxygen and test bots are not set up
  yet (decided 2026-12-14: later).
- **Releases** are dry runs (`release-publish.yml`: `dry-run: true`) until
  the first real one, 2.0.0.

## To do

Cross items out when done instead of deleting them.

### 1. R CMD check green on `dev`

- `DESCRIPTION`: `Authors@R` with names and roles instead of the
  e-mail-only `Author` / `Maintainer`.
- `DESCRIPTION`: remove the `Remotes` pins; the server package is now
  `nfdi4health/dsClusterAnalysis`, not `FlorianSchw/...`.
- `R/ds.varSelLcm.R` builds `initialRun$<server name>` with
  `eval(parse())` on the client: use `initialRun[[name]]`.

### 2. Release 2.0.0

- **Tag first:** the existing tags carry a `v` (`v1.0.0`), the shared
  release setup uses tags without it. Without a tag `1.0.1` on `main`,
  semantic-release would start counting from scratch.
- The breaking pull request: rename the package to `dsClusterClient`
  (`DESCRIPTION`, `NAMESPACE`, `.Rproj`, README, tests), with the function
  names kept, and set `dry-run: false` in
  `release-publish.yml`. Ask the maintainer before it (breaking).
- The server package is released before the client package.
- Afterwards the repository is renamed to `dsClusterClient` (maintainer), and
  the README (badges, install lines) and the `server:` / owner references
  follow. The entry in the DataSHIELD package catalogue is the
  maintainer's.
