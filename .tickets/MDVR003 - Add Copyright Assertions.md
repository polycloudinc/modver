---
template: "[[Ticket]]"
kind: ticket
tags:
  - ticket
code: MDVR003
aliases:
  - MDVR003
name: Add Copyright Assertions
ticket_status: "[[Complete]]"
ticket_priority: Medium
ticket_rank: 3
ticket_created: 2026-07-12T00:00:00Z
ticket_updated: 2026-07-12T00:00:00Z
ticket_completed: 2026-07-12T00:00:00Z
---
# Introduction

Add copyright assertions to all source files in the modver project that support header comments, and create a `COPYRIGHT` file in the repository root.

# Requirements

- Each source file that supports comment headers includes a copyright assertion
- JSON files are excluded (no comment support)
- The `version` file is excluded (sourced as shell script)
- The `modver.sh` symlink at the repo root targets `polycloud-modver-cli/polycloud-modver-cli-main/modver.sh` (header goes on the target)
- A `COPYRIGHT` file at the repo root declares the copyright holder
- The copyright holder is Brendon Matheson for the year 2026

# Technical Solution

Header format by file type:

**Shell scripts, YAML, Dockerfile, `.gitignore`** (comment character: `#`):
```
# Copyright © 2026 Brendon Matheson
# SPDX-License-Identifier: MIT
```

**Markdown** (comment character: `<!-- -->`):
```
<!-- Copyright © 2026 Brendon Matheson | SPDX-License-Identifier: MIT -->
```

Files in scope:
- `.apm/skills/modver-forgejo-workflow/SKILL.md`
- `.apm/skills/modver-forgejo-workflow/references/publish-workflow.yaml`
- `.devcontainer/Dockerfile`
- `.devcontainer/down.sh`
- `.devcontainer/up.sh`
- `.gitignore`
- `.github/workflows/publish-modver.yaml`
- `ModVer.md`
- `polycloud-modver-cli/polycloud-modver-cli-main/component.yaml`
- `polycloud-modver-cli/polycloud-modver-cli-main/modver.sh`
- `polycloud-modver-cli/module.yaml`
- `apm.yml`
- `org.yaml`
- `product.yaml`

# Execution Plan

- [~] Add `COPYRIGHT` file at repo root (removed — redundant with LICENSE + per-file headers)
- [x] Add copyright headers to all files listed in Technical Solution
