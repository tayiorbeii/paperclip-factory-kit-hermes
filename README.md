# Paperclip Factory Kit for Hermes

Hermes-native port and operating scaffold for `tayiorbeii/paperclip-factory-kit`.

This repository intentionally keeps the Hermes port separate from the source Paperclip Factory Kit repository.

Source package:

```text
https://github.com/tayiorbeii/paperclip-factory-kit
```

## Purpose

This repo will contain:

- Hermes profile templates for the Paperclip factory roles.
- Hermes skill templates generated from Paperclip agents/skills.
- Kanban workflow templates for factory runs.
- Claude Code, Codex, and Pi implementation lane guidance.
- Installer scripts for creating/updating Hermes profiles.
- Secret-scan scripts and public-repo safety checks.

## Current status

Initial scaffold only. The detailed plan is tracked at:

```text
docs/plans/paperclip-hermes-factory-port-plan.md
```

Git phase tracking is tracked at:

```text
tracking/git-phases.md
tracking/phase-status.yaml
```

## Public repo safety rule

This repo may be public, so do not commit secrets, local credentials, `.env` files, auth tokens, private session logs, private project worktrees, or raw model transcripts that may contain sensitive data.

Before every commit, run:

```bash
scripts/verify-no-secrets.sh
```

## Install profile templates

Dry run:

```bash
scripts/install-profiles.sh --dry-run
```

Install five-profile factory set:

```bash
scripts/install-profiles.sh
```

The installer creates/updates these Hermes profiles:

```text
factory-orchestrator
factory-planner
factory-builder
factory-reviewer
factory-release-retro
```

It backs up existing `SOUL.md` and `config.yaml` files before replacing them.

## Core invariant

Hermes owns lifecycle truth. Claude Code, Codex, and Pi are implementation lanes only. External lane output must be inspected and verified by Hermes before any Kanban task or phase is marked complete.
