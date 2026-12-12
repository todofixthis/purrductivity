# Adoption only: remove this file once the maintainer confirms the first apply
# has run, or on any PR whose plan fails on one of these addresses. The first
# apply runs from a local develop branched from an up-to-date main, which the
# module's push step then pushes. The repo has no rulesets to import, so the
# module creates all three
import {
  id = "purrductivity"
  to = module.repository.github_branch_default.this
}

import {
  id = "purrductivity"
  to = module.repository.github_repository.this
}

import {
  id = "purrductivity"
  to = module.repository.github_repository_dependabot_security_updates.this
}

import {
  id = "purrductivity"
  to = module.repository.github_repository_vulnerability_alerts.this
}
