---
status: Accepted
date: 2026-12-12
scope: [.github/workflows/, .gitignore, AGENTS.md, infra/, renovate.json]
summary: Provision this repository's GitHub settings through the todofixthis Terraform module from infra/github/, planned and applied by the maintainer by hand with local state and never changed outside Terraform, which moves it from main alone to develop/main with develop the default branch, every pull request into develop and gate the only required check; never a hand-made main ruleset keeping this repository main-only; gate passes only when every job it needs succeeded, none of them a matrix or conditional; and never the Admin bypass for anything but the back-merge.
revisit-when: A second person or machine needs to plan or apply; a change to infra/github/ merges without a plan; the live demo needs a branch model or setting the module can't express, such as rewriting a trunk branch to reset; the module gains a main-only shape.
---

# 001: Manage This Repository's GitHub Settings with the Terraform Module

## Context

Most todofixthis public repositories take their GitHub settings from the
[todofixthis Terraform module][module], which puts every repository it
manages on `develop` and `main`, with `gate` the only required check, and
has no main-only shape ([module ADR 008][]). This repository is a small app
used for live coding-agent demos. On 2026-12-12 its settings were hand-made
and differed from the module's:

- `main` was the only branch and the default, with no ruleset or branch
  protection, so anything could be pushed or force-pushed to it.
- It had no description, GitHub's "Update branch" button was on, and
  Dependabot alerts were off.
- CI already had a `gate` job needing every other job, modelled on
  todofixthis/cookiecutter-py's.

## Options

### Option 1: Do nothing

**Pros:** One branch, and no Terraform state to keep.
**Cons:** Nothing protects `main`, and nothing records or detects changes to
the settings.
**Risks:** A force-push or a setting changed in the UI goes unnoticed until
a demo hits it.

### Option 2: Adopt the module, moving to `develop` and `main` (Accepted)

`infra/github/` calls the module by tag. The adoption imports the repository
and creates `develop` from `main` and all three rulesets.

**Pros:** The same settings, branch model and plan-by-hand flow as the
module's other repositories.
**Cons:** `main` has no release process here, so a promotion from `develop`
is a pull request with no reader, followed by a back-merge.
**Risks:** A demo that assumed pushing to `main` now meets a ruleset.

### Option 3: A hand-made `main` ruleset, staying main-only

Block force-pushes and deletion on `main`, and perhaps require `gate`, by
hand.

**Pros:** Protects `main` with no change to the branch model, promotions or
back-merges, as config-claude-code-cloud's hand-made `main` ruleset does.
**Cons:** Nothing records or detects changes to the settings, and the
repository follows a different flow from the module's other public
repositories.
**Risks:** The hand-made ruleset drifts unseen.

### Option 4: Add a main-only shape to the module

**Pros:** This repository keeps its single branch under Terraform.
**Cons:** A second ruleset shape in the module, against module ADR 008, for
a demo app.
**Risks:** None beyond the cost.

## Decision

Option 2. Option 3 protects `main` as well, but leaves drift undetected and
the flow unlike the other public repositories', and the maintainer asked for
this repository to come under the module along with the other remaining
public projects. Option 4 pays for a module feature to save this repository a branch.
Option 1 leaves `main` unprotected. A `main` that advances only when the
maintainer asks costs nothing until then.

The change assumes a demo never rewrites a trunk branch to reset: a demo's
work is either never merged or undone by a pull request, since `trunk-main`
has no bypass and `trunk-develop`'s exists only for the back-merge.

## Consequences

- The adoption's apply pushes a local `develop`, which the maintainer
  branches from `main` first, and makes it the default branch. It creates
  `trunk-develop`, which the Admin role can bypass, `trunk-main` and
  `tags-release`, sets the description, turns the "Update branch" button
  off and Dependabot alerts on.
- Every pull request, a demo's included, now targets `develop`, needs a
  passing `gate` on a branch up to date with its base, and merges by merge
  commit with every review thread resolved. With "Update branch" off, a demo
  pull request left behind by another merge needs `develop` merged into it
  and a fresh CI run before it can merge.
- `trunk-develop`'s Admin bypass would let an agent running on the
  maintainer's credentials push straight to `develop`. `AGENTS.md` forbids
  that and `gh pr merge --admin`, allowing the bypass only for the
  back-merge.
- `AGENTS.md` now loads into every agent session, a demo's included, and
  sends it to `docs/adr/INDEX.md` before an architectural change.
- CI now also runs on pushes to `develop`. `gate` passes only when every
  job it needs succeeded, and prints each result. That is stricter than the
  module repository's own `gate`, which also passes on `skipped`
  ([module ADR 010][]), because `AGENTS.md` keeps every job `gate` needs free
  of an `if:`, so a skip means something failed. No such job is a matrix,
  since `needs` reported a matrix leg cancelled before it got a runner as
  `success` or `skipped`.
- `main` advances only when the maintainer asks for a promotion, and each
  promotion then needs a fast-forward back-merge of `main` into `develop`
  through the Admin bypass, as `AGENTS.md` describes.
- Renovate opens its new pull requests against `develop`. Any of its open
  pull requests still into `main` after its next run need retargeting by
  hand; closing one instead makes Renovate ignore that version. Its Terraform
  manager now covers `infra/github/`, so module and provider updates arrive
  as pull requests, each needing a plan before it merges. A rule disables
  provider majors, which arrive with a module release instead.
- State lives on the maintainer's machine (`infra/github/terraform.tfstate`,
  gitignored), and CI neither plans nor validates `infra/`, as in the
  module's other dependents ([cookiecutter-py ADR 025][]).
- `infra/github/imports.tf` exists only for the adoption, and a follow-up
  pull request removes it.

[cookiecutter-py ADR 025]: https://github.com/todofixthis/cookiecutter-py/blob/develop/docs/adr/025-ship-github-settings-as-terraform-planned-by-hand.md
[module]: https://github.com/todofixthis/terraform-github-repository
[module ADR 008]: https://github.com/todofixthis/terraform-github-repository/blob/main/docs/adr/008-share-the-github-repo-standard-as-a-versioned-module-with-rulesets-on-public-repos-only.md
[module ADR 010]: https://github.com/todofixthis/terraform-github-repository/blob/main/docs/adr/010-keep-ci-matrix-free-and-pass-gate-only-on-success-or-skipped.md
