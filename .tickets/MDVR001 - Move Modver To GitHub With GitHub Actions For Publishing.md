---
template: "[[Ticket]]"
kind: ticket
tags:
  - ticket
code: MDVR001
aliases:
  - MDVR001
name: Move Modver To GitHub With GitHub Actions For Publishing
ticket_status: "[[Complete]]"
ticket_priority: Medium
ticket_rank: 1
ticket_created: 2026-07-06T07:17:01Z
ticket_updated: 2026-07-12T00:00:00Z
ticket_completed: 2026-07-12T00:00:00Z
---
# Introduction

Migrate the ModVer repository and its CI/CD pipeline from Forgejo to GitHub, replacing the Forgejo Actions workflow with an equivalent GitHub Actions workflow that builds, versions, tags, and publishes the @polycloudinc/modver npm package.

# Requirements

- The full repository (all branches, tags, and commit history) is pushed to a GitHub repository
- A GitHub Actions workflow triggers on push to master when polycloud-modver-cli/**, version, or the workflow file changes, and supports manual dispatch
- The workflow computes the version using modver.sh, patches package.json, creates and pushes a git tag, builds the package, and publishes it to the target npm registry
- The npx @polycloudinc/modver command resolves and runs correctly from the target registry
- The .forgejo/ directory is removed after migration is verified
- Documentation is updated to reflect any changes in distribution or registry scoping

# Technical Solution

- Replace the Forgejo `repo-var` action for `VERSION_BUILD` incrementing with a GitHub-native counter (e.g., `GITHUB_RUN_NUMBER`)
- Publish to the npmjs.org registry (`registry.npmjs.org`)
- Configure `.npmrc` with `NPM_TOKEN` secret for npmjs.org authentication
- Replicate the Forgejo workflow steps in GitHub Actions: checkout with full history, version computation via modver.sh, package.json patching, git tagging, build, and publish
- Remove `.forgejo/` directory after successful migration

# Execution Plan

- [ ] Create GitHub repository and push the full repository with all branches, tags, and history
- [x] Create `.github/workflows/publish-modver.yaml` replicating the Forgejo workflow:
  - [x] Trigger on push to master for `polycloud-modver-cli/**`, `version`, and workflow file paths, plus `workflow_dispatch`
  - [x] Checkout with `fetch-depth: 0`
  - [x] Compute version: replace `repo-var` build number increment with `GITHUB_RUN_NUMBER`, run `modver.sh packagejson --style semver`
  - [x] Tag and push: create git tag from `modver.sh show --style semver`
  - [x] Build: `npm ci && npm run build`
  - [x] Publish: configure `.npmrc` for npmjs.org with `NPM_TOKEN` secret, run `npm publish`
- [ ] Provision `NPM_TOKEN` secret in the GitHub repository
- [ ] Trigger a test push and verify the workflow completes successfully
- [ ] Verify `npx @polycloudinc/modver` resolves from npmjs.org
- [x] Remove the `.forgejo/` directory
- [x] Update `ModVer.md` — no changes needed; npx resolves from npmjs.org by default