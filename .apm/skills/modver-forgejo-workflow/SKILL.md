---
name: modver-forgejo-workflow
description: >-
  Activate when the user asks to create a Forgejo or Gitea Actions workflow
  that publishes an NPM package with modver-based versioning, tags the
  repository with a version tag, or sets up automatic build number
  incrementing via the aleisium/actions/repo-var action. Use when building
  CI/CD pipelines that derive SemVer from git history plus a static version file.
---

<!-- Copyright © 2026 Brendon Matheson | SPDX-License-Identifier: MIT -->

A Forgejo Actions workflow that publishes an NPM package versioned by modver.
The workflow bumps the build number, renders a 3-part SemVer (MAJOR.MINOR.REVISION),
patches `package.json`, tags the repo, and publishes to the Forgejo NPM registry.

## Version scheme

Modver computes version from three sources:

| Component | Source |
|---|---|
| VERSION_MAJOR | `version` file at repo root |
| VERSION_MINOR | `version` file at repo root |
| VERSION_REVISION | `git rev-list HEAD --count` |
| VERSION_BUILD | Forgejo Actions repository variable (managed by `repo-var` action) |

Two formats are available:
- **3-part** (`MAJOR.MINOR.REVISION`) — used for NPM package version and git tags
- **4-part** (`MAJOR.MINOR.REVISION.BUILD`) — used for full artifact identity

## Prerequisites

### The `version` file

Must exist at the repo root:

```
VERSION_MAJOR=0
VERSION_MINOR=1
VERSION_REVISION=0
VERSION_BUILD=0
```

MAJOR and MINOR are maintained manually. REVISION and BUILD are computed at
CI time; their values in the file are overridden.

### Modver CLI

Available at the component working directory (`polycloud-modver-cli/polycloud-modver-cli-main`).
Subcommands:
- `modver show [-s|--style full|semver|revision]` — prints the version to stdout
- `modver packagejson [-s|--style ...] [-f|--file path]` — patches `version` in a package.json

### Required secrets

| Secret | Scope | Purpose |
|---|---|---|
| `NPM_TOKEN` | Package read/write | Authenticate to Forgejo NPM registry |
| `REPOSITORY_WRITE` | Repo write + actions variables | Access Forgejo Actions variables API and push tags |

## Workflow recipe

See `references/publish-workflow.yaml` for the full copy-paste-ready workflow.

### Step 1: Trigger and checkout

Trigger on push to master with path filters so only relevant changes publish,
plus manual dispatch:

```yaml
on:
  push:
    branches: [master]
    paths:
      - '<your-cli>/**'
      - '.forgejo/workflows/<workflow-name>.yaml'
      - '.forgejo/actions/repo-var/**'
      - 'version'
  workflow_dispatch:
```

Checkout with full depth (required for `git rev-list HEAD --count` to produce
a meaningful revision number):

```yaml
- uses: actions/checkout@v4
  with:
    fetch-depth: 0
```

### Step 2: Increment build number

Uses the `repo-var` action to read the current `VERSION_BUILD` from Forgejo's
repository variables, increment it, and write it back:

```yaml
- name: Increment Build Number
  id: build
  uses: https://forgejo.aleisium.com/aleisium/actions/repo-var@master
  with:
    operation: increment
    name: VERSION_BUILD
    token: ${{ secrets.REPOSITORY_WRITE }}
```

The incremented value is available as `${{ steps.build.outputs.current }}`.

For private repos, embed the token in the URL:
```yaml
uses: https://x-access-token:${{ secrets.REPOSITORY_WRITE }}@forgejo.aleisium.com/aleisium/actions/repo-var@main
```

### Step 3: Render version and patch package.json

Use modver subcommands — never source `version` directly, so computed values
stay consistent:

```yaml
- name: Render Version Number
  run: /bin/bash ./modver.sh packagejson --style semver
  working-directory: <your-cli-component-directory>
```

This patches the `version` field in `package.json` with the 3-part SemVer.

### Step 4: Tag and push

Read the computed version from modver and create an annotated git tag:

```yaml
- name: Tag and push
  run: |
    TAG="v$(/bin/bash ./modver.sh show --style semver)"
    echo "Tagging ${TAG}"
    git config user.email "ci@forgejo.aleisium.com"
    git config user.name "Forgejo CI"
    git tag -a "${TAG}" -m "Release ${TAG}"
    git push origin "${TAG}"
  working-directory: <your-cli-component-directory>
```

The tag format is `v<MAJOR>.<MINOR>.<REVISION>` — 3-part, no build number.

### Step 5: Configure registry and publish

Derive the registry host from `GITHUB_SERVER_URL` and authenticate:

```yaml
- name: Configure Forgejo registry
  run: |
    HOST=$(echo "$GITHUB_SERVER_URL" | sed 's|https://||')
    echo "//${HOST}/api/packages/<org>/npm/:_authToken=${{ secrets.NPM_TOKEN }}" > .npmrc
    echo "@<org>:registry=${GITHUB_SERVER_URL}/api/packages/<org>/npm/" >> .npmrc
  working-directory: <your-cli-component-directory>

- name: Publish
  run: npm publish
  working-directory: <your-cli-component-directory>
```

Replace `<org>` with your Forgejo organization name (e.g., `aleisium`).

## Common gotchas

- **`fetch-depth: 0` is mandatory.** Without it, `git rev-list HEAD --count` returns 1
  for a shallow clone regardless of actual history.
- **Never source `version` directly in workflow steps.** Always use modver subcommands
  (`show`, `packagejson`) so the computed revision and build stay in sync.
- **Working directory.** Every step that runs modver or npm must have
  `working-directory` pointing to the directory containing `modver.sh`,
  `package.json`, and `package-lock.json`.
- **Token scopes.** `NPM_TOKEN` must have package read/write. `REPOSITORY_WRITE`
  must have write access to the repo (for tags) and to actions variables (for
  the `repo-var` action API calls).
- **Tag collisions.** If a tag already exists, the push will fail. This
  typically happens when rebuilding an already-published revision. Bump
  `VERSION_MINOR` in the `version` file to advance past the collision.
- **Private repos and `uses:`.** Public repos can use the clean URL. Private
  repos must embed `x-access-token:<PAT>@` in the URL to allow the runner
  to clone the action repository at runtime.
