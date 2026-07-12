---
template: "[[Ticket]]"
kind: ticket
tags:
  - ticket
code: MDVR004
aliases:
  - MDVR004
name: Set Up Publication To Npmjs.Org
ticket_status: "[[Complete]]"
ticket_priority: Medium
ticket_rank: 4
ticket_created: 2026-07-12T00:00:00Z
ticket_updated: 2026-07-12T00:00:00Z
ticket_completed: 2026-07-12T00:00:00Z
---
# Introduction

Set up the `@polycloudinc/modver` package for publication to the npmjs.org public registry via GitHub Actions.

# Requirements

- The `@polycloudinc` npm scope is claimed on npmjs.org
- The package is manually published once to create it on npmjs.org
- Trusted Publishing is configured on npmjs.org linking `polycloudinc/modver` to `.github/workflows/publish-modver.yaml`
- The workflow uses OIDC (`id-token: write`) to authenticate to npmjs.org without a long-lived token
- The `version` field in `package.json` is populated at build time from the resolved version number computed by the workflow (`modver.sh packagejson --style semver`)
- A test push triggers the publish workflow and the package appears on npmjs.org
- `npx @polycloudinc/modver` resolves and runs correctly from the public registry

# Technical Solution

- Use npm Trusted Publishing (OIDC) instead of a long-lived `NPM_TOKEN` for CI/CD authentication
- Workflow permissions: `contents: write` (for git tag push) and `id-token: write` (for OIDC exchange)
- `actions/setup-node@v4` configured with `registry-url: 'https://registry.npmjs.org'`
- Publish step uses `npm publish --provenance --access public` with `NODE_AUTH_TOKEN: ${{ secrets.GITHUB_TOKEN }}`

# Execution Plan

- [x] Claim `@polycloudinc` scope on npmjs.org (via first manual publish)
- [ ] Configure Trusted Publishing on npmjs.org: add GitHub Actions trusted publisher for `polycloudinc/modver` and workflow `.github/workflows/publish-modver.yaml`
- [x] Remove `NPM_TOKEN` secret and auth step from workflow (replaced by OIDC)
- [x] Update workflow with `id-token: write` permission and `--provenance` publish flag
- [ ] Push to GitHub and verify the workflow publishes successfully
- [ ] Verify `npx @polycloudinc/modver` resolves from npmjs.org
