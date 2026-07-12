---
template: "[[Ticket]]"
kind: ticket
tags:
  - ticket
code: MDVR002
aliases:
  - MDVR002
name: Add MIT Licence
ticket_status: "[[Complete]]"
ticket_priority: Medium
ticket_rank: 2
ticket_created: 2026-07-12T00:00:00Z
ticket_updated: 2026-07-12T00:00:00Z
ticket_completed: 2026-07-12T00:00:00Z
---
# Introduction

Add an MIT licence to the modver project so that the repository is properly licensed and ready for public distribution on GitHub.

# Requirements

- A `LICENSE` file containing the standard MIT licence is added to the repository root
- The licence grants permission for use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the software
- The `package.json` in `polycloud-modver-cli/polycloud-modver-cli-main/` declares `"license": "MIT"`

# Technical Solution

- Create a `LICENSE` file in the repository root with the standard MIT licence text, copyright assigned to Aleisium for 2026
- Add `"license": "MIT"` to `polycloud-modver-cli/polycloud-modver-cli-main/package.json`

# Execution Plan

- [x] Create `LICENSE` with MIT licence text at repo root
- [x] Add `"license": "MIT"` to the CLI package.json
