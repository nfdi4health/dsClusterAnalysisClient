# Project: dsClusterClient (until 2.0.0: dsClusterAnalysisClient)

## What this repo is

A DataSHIELD client-side package: functions for cluster analysis. Its counterpart is
the server-side package `dsCluster` (`nfdi4health/dsCluster`). Moved to `nfdi4health` on 2026-12-14.

**Renamed (2026-12-15):** the package is `dsClusterClient` since release 2.0.0, a
breaking release (until then `dsClusterAnalysisClient`). The GitHub repository
was renamed the same day (formerly `nfdi4health/dsClusterAnalysisClient`); GitHub redirects the former addresses. The function names stay as they are (`ds.kmeans`, `kmeansDS`, ...).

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
- **Releases** are real since 2.0.0 (`release-publish.yml`: `dry-run: false`):
  a `dev` -> `main` pull request tags and publishes the next version, and
  `dev` is then moved forward to `main` (job `update-dev`; a pull request
  into `dev` instead when `dev` got commits meanwhile: merge that one with
  a merge commit). The
  CRAN step after it stays a dry run (see 3.). **The 1.x versions are not
  maintained** (maintainer, 2026-12-15): no fixes or releases for them.
- **The server package for the tests** (`Suggests: dsCluster`) comes from
  `Remotes: nfdi4health/dsCluster`: the default branch `main` of the
  server's repository, which only holds releases (until 2.0.0 it was
  `@dev`, because what the client needed existed only there; maintainer,
  2026-12-15: the reference to `dev` goes with 2.0.0). So a change that
  needs a new server function can only pass the checks here once the
  server package is released. The installer takes the repository's name
  for the package's: should the two ever differ again, the line needs the
  package in front (`dsCluster=github::<owner>/<repository>`, as between the
  release and the renaming of the repositories). Drop the line once the
  server package is on CRAN.
- **No authors in the function help** (maintainer, 2026-12-15): functions
  carry no `@author` line. People are credited in `DESCRIPTION`
  (`Authors@R`), and who changed what is in the commit history; the
  lines only went out of date. Don't add them back, in new functions
  either.

## To do

Cross items out when done instead of deleting them.

### 1. ~~R CMD check green on `dev`~~ (done 2026-12-14)

- ~~`DESCRIPTION`: `Authors@R`~~ (the maintainer as `aut`, `cre`).
- ~~`DESCRIPTION`: the `Remotes` pins removed~~; `Matrix` (unused) and
  `VignetteBuilder` (no vignette in the repository) too. The server
  package came from `nfdi4health/dsClusterAnalysis@dev` (`Remotes`),
  because its `main` still had the pins that don't install; since 2.0.0
  it comes from the release (see "How to work here").
- ~~`R/ds.varSelLcm.R`: `eval(parse())`~~ replaced by
  `initialRun[[name]]`; its documentation written; `ds.dim()` now gets
  the `datasources`; a clear error when clusters can't be matched.
- ~~`dsBaseClient:::isDefined` / `:::checkClass`~~ replaced by the
  package's own `internal_isDefined()` and `internal_checkClass()`
  (dsBaseClient's are not exported and change with 7.0). Helpers that
  aren't exported are named `internal_...()`, one function per file
  (`checkColumnsDF1()` / `checkColumnsDF2()` predate that).
- Tests run against DSLite with the server package
  (`tests/testthat/setup.R`): two studies with the numeric columns of
  `testsets/TestData_Clustering.csv` (made-up data), two with generated
  mixed data for `ds.varSelLcm`.

### Open questions (maintainer's decision, found 2026-12-14)

- ~~**`ds.nbclust` returned `Best.partition`**~~, the cluster number of
  every individual. Fixed in the server package 2026-12-14 (maintainer's
  decision): `nbclustDS` no longer returns it.
- **`ds.varSelLcm` has no `seed`** (the other functions have one): results
  differ between runs. Matching the studies' clusters clusters the
  summaries (2 x `num.clust` rows) up to 250 times until every cluster
  appears once per study; it stops with an error otherwise.
- **`checkColumnsDF1()` / `checkColumnsDF2()`** only stop when *no* column
  is numeric; a data set with one text column passes and fails on the
  server.

### 2. ~~Release 2.0.0~~ (released 2026-12-15)

- **Tag first:** the existing tags carry a `v` (`v1.0.0`), the shared
  release setup uses tags without it. Without a tag `1.0.1` on `main`,
  semantic-release would start counting from scratch.
- ~~The breaking pull request~~ (2026-12-15; the rename was the maintainer's decision): the
  package renamed to `dsClusterClient` (`DESCRIPTION`, `.Rproj`, README, tests;
  the function names kept), the server package in the tests under its new
  name `dsCluster`, `Remotes` without `@dev`, and `dry-run: false` in
  `release-publish.yml`. Its commit carries the `BREAKING CHANGE:` footer,
  which lists what changed for users since 1.0.1.
- **The server package is released before the client package:** this
  package's checks need `dsCluster` on the `main` branch of the server's
  repository, so they fail until the server's 2.0.0 is out, and pass on a
  re-run afterwards.
- **In CI the tests fail when the server package is missing** (maintainer,
  2026-12-15; `tests/testthat/setup.R`, environment variable `CI`).
  Before that they were skipped, and the checks were green with nothing
  tested: the installer accepts the `Remotes` line even when the
  repository holds a package of another name. Outside CI (CRAN, a
  computer without the server package) they are still skipped.
- ~~Afterwards the repository is renamed to `dsClusterClient`~~ (maintainer, 2026-12-15), and
  the README (badges, install lines), the `Remotes` line and the `server:`
  reference in `issue-triage.yml` follow. The entry in the DataSHIELD package catalogue is the
  maintainer's.

### 3. CRAN (a candidate, maintainer 2026-12-14; no date)

In place since 2026-12-14, so they have run many times before a first
submission:

- `release-trigger.yml`: the job `cran-waiting-time` (`cran-wait-check.yml`).
  It passes while the package isn't on CRAN; afterwards a release needs 60
  days since the last submission, or the label `cran-hotfix` on the pull
  request. On `main` it is a required check (repo-governance's
  `protect-main-cran`): keep the job's name.
- `release-publish.yml`: the job `cran` (`cran-submit.yml`) after each
  release, as a dry run: it builds the package and shows what would be
  sent, sends nothing and sets no tag.

Before a real submission:

- **The server package comes first:** the tests need `dsCluster`
  (`Suggests`, installed from GitHub through `Remotes`). CRAN only knows
  packages on CRAN or Bioconductor, so the server package must be there
  before this one, and the `Remotes` line goes then.
- ~~**R-devel and the PDF manual**~~ (changed 2026-12-15, user: as
  dsAnalysis and dsSupportClient). `r-cmd-check.yml` and the check in
  `release-trigger.yml` now check the way CRAN does: `as-cran: true` on
  ubuntu, macOS and windows, with the released R and R-devel (R-devel
  only weekly, by hand and in the release check; macOS with R-devel left
  out: no binaries there). The older R (`oldrel-1`) is no longer checked.
  macOS only by hand and in the release check (user, 2026-12-15: about
  a quarter of the macOS jobs got no runner from GitHub, which fails the
  run); pull requests into `dev` and the weekly run check ubuntu and
  windows.
- **`cran-comments.md`** has placeholders for the check results and test
  environments: fill them in from the release check, and check Windows
  with win-builder (`devtools::check_win_devel()`).
- Then `dry-run: false` for the `cran` job in `release-publish.yml`, and
  the maintainer confirms CRAN's email after each submission.
