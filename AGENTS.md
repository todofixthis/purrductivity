## Architecture Decision Records

Before proposing an architectural or tooling change, read `docs/adr/INDEX.md` and don't relitigate settled decisions. Record a significant architectural or tooling decision, not a feature's design, as a new ADR with the `phx:writing-adrs` skill; where it isn't available, follow the existing ADRs' format and say the index needs regenerating.

## Branches

- `develop` — the default branch; open every PR against it
- `main` — advanced from `develop` only when the maintainer asks (ADR 001)
- Feature branches off `develop` for all new work

A PR merges by merge commit only, once `gate` passes, every review thread is resolved and the branch is up to date with its base. Leave the merge to the maintainer, so that no agent merges a new feature or enhancement: those would go against this project's purpose (see the README's demo note). The one exception is a dependency update, with any minor refactor it needs for compatibility, that the maintainer has approved as part of a weekly dependency review: merge it yourself once those conditions hold. If your PR is behind, fetch, merge `origin/<base>` into your branch and push; GitHub's "Update branch" button is off. Never push to a `renovate/` branch: Renovate rebases its own PRs and stops updating one someone else has pushed to. Never merge with `gh pr merge --admin` or push straight to `develop` or `main`: your session runs on the maintainer's credentials, so the Admin bypass would let either through unreviewed. The back-merge below is the one exception.

To promote, open a `develop` → `main` PR and leave the merge to the maintainer. When the maintainer says it merged, `trunk-main`'s strict check blocks the next promotion until `develop` contains `main`, so run `git fetch origin && git push origin origin/main:develop`. That push is a fast-forward through the maintainer's Admin bypass, bringing in nothing that hasn't already merged through a PR, and GitHub lists the rules it bypassed. If git rejects it as a non-fast-forward, or the push is refused, hand the back-merge to the maintainer. A promotion PR blocked as out of date means a back-merge was missed: run it, never GitHub's "Update branch".

## CI

`.github/workflows/ci.yml`'s `gate` is the only required check. Add every new job to its `needs`, and never give such a job a matrix or an `if:`: `gate` passes only when each succeeded, and `needs` passed a matrix leg cancelled before it got a runner (todofixthis/terraform-github-repository ADR 010).

## GitHub Settings

`infra/github/` manages this repo's GitHub settings through the todofixthis Terraform module (ADR 001). Never change them any other way — the UI, `gh repo edit`, `gh api` — since the next apply reverts it. A setting the module has no input for is a change to the module in todofixthis/terraform-github-repository, never a raw resource beside the `module` block here: stop and ask.

State lives only on the maintainer's machine (`infra/github/terraform.tfstate`, gitignored), and CI neither plans nor validates this root. Never run `terraform apply` or `terraform import`: the maintainer applies after an infra PR merges, from an up-to-date `develop`. After changing a file there, run `terraform fmt -check -recursive infra` and `terraform -chdir=infra/github init -input=false -backend=false && terraform -chdir=infra/github validate`, and fix any failure your change caused. If terraform isn't installed, say so and hand the PR to the maintainer as below.

Every PR changing `infra/github/`, Renovate's module and provider PRs included, needs a plan of the PR's own head before it merges. Only the maintainer's primary checkout holds `infra/github/terraform.tfstate`; a worktree or another clone never does, so never copy it. If you're in that checkout and the maintainer has asked you to plan, run `gh pr checkout <n>`, then `terraform -chdir=infra/github init -input=false && terraform -chdir=infra/github plan -input=false`, report what it changes, and `git switch develop` afterwards. Otherwise tell the maintainer the PR needs a local plan, run with those three commands. Either way, leave the merge to the maintainer, unless the PR changes nothing but the module's version and its lock, the maintainer approved it in a weekly dependency review, and they've reported an empty plan at a head SHA that is still the PR's current head.

A module bump is Renovate's PR here. Check its plan against the module release's notes. If a plain `init` only rewrites `.terraform.lock.hcl`, commit that. If the notes say the provider constraint moved, or a plain `init` fails on the locked provider version, fix it on the bump PR: raise the `version` in `infra/github/main.tf` to match where it moved to a new major, then run `terraform -chdir=infra/github init -input=false -backend=false -upgrade && terraform -chdir=infra/github providers lock -platform=darwin_amd64 -platform=darwin_arm64 -platform=linux_amd64 -platform=linux_arm64`, which needs no state, and commit the lock.
