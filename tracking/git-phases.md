# Git Phase Tracking

This repository is the standalone Hermes port for the Paperclip Factory Kit.

Source package:

```text
https://github.com/tayiorbeii/paperclip-factory-kit
```

Detailed plan:

```text
docs/plans/paperclip-hermes-factory-port-plan.md
```

Machine-readable phase map:

```text
tracking/phase-status.yaml
```

## Public safety policy

This repository may be public. Before every commit and push, run:

```bash
scripts/verify-no-secrets.sh
```

Never commit:

- `.env` files
- GitHub, OpenAI, Anthropic, Z.ai, Gemini, Claude, Codex, Pi, or Hermes auth tokens
- Hermes `auth.json`, `state.db`, logs, sessions, or memories
- private project factory-run artifacts
- raw external-agent transcripts that may contain private data

## Branch model

Use one branch per phase:

```text
feat/phase-00-source-and-target
feat/phase-01-inventory
feat/phase-02-role-skills
feat/phase-03-method-skills
feat/phase-04-workflow-skills
feat/phase-05-profiles
feat/phase-06-agent-lanes
feat/phase-07-installer-verifier
feat/phase-08-pilot-runs
```

External agent candidate-work branches:

```text
claude/<phase>/<task-id>-<slug>
codex/<phase>/<task-id>-<slug>
pi/<phase>/<task-id>-<slug>
```

External branch output is not accepted until Hermes inspects the diff and runs verification.

## Commit convention

Examples:

```text
docs(port): add profile installer scaffold

Phase: 05-profiles

feat(port): generate role skill templates

Phase: 02-role-skills
```

## Phase summary

| Phase | Branch | Primary artifacts | Verification |
|---|---|---|---|
| 00 | `feat/phase-00-source-and-target` | README, plan, tracking files | secret scan, plan present |
| 01 | `feat/phase-01-inventory` | manifest generator, classifier | agents=10, skills count verified |
| 02 | `feat/phase-02-role-skills` | role skill generator, role skills | exactly 10 role skills |
| 03 | `feat/phase-03-method-skills` | method skill generator, namespaced method skills | no unsafe executable gstack refs |
| 04 | `feat/phase-04-workflow-skills` | workflow skills, Kanban templates | templates parse |
| 05 | `feat/phase-05-profiles` | profile templates, install script | dry-run installer passes |
| 06 | `feat/phase-06-agent-lanes` | Claude/Codex/Pi lane skills | lane prompt dry-runs pass |
| 07 | `feat/phase-07-installer-verifier` | installer/verifier scripts | install dry-run and verify pass |
| 08 | `feat/phase-08-pilot-runs` | sanitized pilot artifacts | public-safe pilot outputs only |
