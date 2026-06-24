# Paperclip Factory Kit → Hermes Multi-Agent Factory Implementation Plan

> **For Hermes:** Use subagent-driven-development or Kanban-based execution to implement this plan task-by-task. This plan is intentionally detailed enough for a fresh agent with no prior context to execute safely.

**Goal:** Port `tayiorbeii/paperclip-factory-kit` into a Hermes-native multi-agent factory system using Hermes profiles, skills, Kanban, MCP, and optional Claude Code / Codex / Pi execution lanes.

**Architecture:** Treat Hermes as the durable orchestrator and source of lifecycle truth. Convert Paperclip's agents into Hermes role skills plus optional persistent profiles, convert Paperclip's 86 skills into namespaced Hermes skills, convert routines/tasks into Kanban-backed workflow skills, and expose Claude Code, Codex, and Pi as implementation lanes whose outputs are verified by Hermes before any task is completed.

**Tech Stack:** Hermes Agent profiles, Hermes skills, Hermes Kanban, Hermes MCP client/server support, Git worktrees, Claude Code CLI, Codex CLI / Codex app-server runtime, Pi Coding Agent RPC/MCP bridge, Markdown/YAML manifests, optional TypeScript/Python conversion scripts.

---

## 0. Executive Summary

We are building a Hermes-native version of the Paperclip Factory Kit.

The desired end state is not a direct one-to-one runtime clone of Paperclip. The desired end state is a Hermes factory workbench:

```text
Taylor / Didi
  ↓
factory-orchestrator Hermes profile
  ↓
Hermes Kanban board: paperclip-factory
  ↓
role profiles and role skills
  ↓
implementation lanes:
    - Hermes direct tools
    - Claude Code CLI
    - Codex CLI
    - Codex app-server Hermes runtime
    - Pi Coding Agent RPC/MCP workflow bridge
  ↓
Hermes verification, review gates, release gates, retrospectives
```

The key rule:

```text
Hermes owns lifecycle truth.
External agents produce candidate work only.
Hermes verifies and records final status.
```

External tools like Claude Code, Codex, and Pi may write code, review code, or continue a project session, but they must not be trusted as final authorities. Hermes must inspect outputs, run verification, update Kanban, and enforce gates.

---

## 1. Source System Summary

### 1.1 Source repository

Source repository:

```text
https://github.com/tayiorbeii/paperclip-factory-kit
```

Local research clone used during planning:

```text
/tmp/paperclip-factory-kit-research
```

Primary source files inspected:

```text
COMPANY.md
.paperclip.yaml
agents/*/AGENTS.md
tasks/spawn-company/TASK.md
docs/greenfield-workflow.md
docs/brownfield-workflow.md
skills/*/SKILL.md
scripts/build.ts
scripts/verify.ts
```

### 1.2 Paperclip agent roster

The repo defines ten agents:

```text
founder-ceo
product-designer
devex-lead
engineering-manager
implementation-engineer
staff-reviewer
qa-lead
security-officer
release-engineer
retro-ops-manager
```

### 1.3 Operating loop

Paperclip's factory sprint loop:

```text
think → plan → build → review → test → ship → reflect
```

### 1.4 Main routine

Canonical routine:

```text
tasks/spawn-company/TASK.md
```

It takes one required input:

```text
company_brief
```

It runs:

```text
Stage 0 — Import & Configure
Stage 1 — Founder Framing
Stage 2 — Product Planning
Stage 3 — Engineering Planning
Stage 4 — DevEx Planning, when applicable
Stage 5 — Build Vertical Slice
Stage 6 — Review + Security
Stage 7 — QA + Ship + Retro
```

### 1.5 Governance gates

Paperclip gate mapping:

```text
Plan → Build
  Owner: engineering-manager
  Meaning: plan and child task list approved before build starts.

Build → Review
  Owner: staff-reviewer
  Meaning: implementation cannot proceed to QA/ship without review.

Review → Ship
  Owners: release-engineer + security-officer + qa-lead
  Meaning: release readiness, security acceptance, and QA evidence all required.

Ship → Reflect
  Owner: release-engineer
  Meaning: verified deploy/release before retrospective begins.
```

### 1.6 Skill inventory

The repo currently has 86 skills under:

```text
skills/*/SKILL.md
```

These fall into at least two broad groups:

1. Wondel.ai style method skills.
   - Mostly portable to Hermes with minimal transformation.
   - Example: `clean-code`.

2. gstack / Claude-oriented skills.
   - Need review and adaptation before being executable Hermes skills.
   - Example: `gstack-codex` contains Claude/gstack-specific assumptions such as `~/.claude/skills`, `AskUserQuestion`, plan-mode semantics, and gstack state paths.

---

## 2. Hermes Target Architecture

### 2.1 Design principle

Do not dump ten profiles and 86 un-namespaced skills into Hermes and hope they coordinate.

Instead, build a structured Hermes factory kit:

```text
Paperclip source package
  ↓ generate / install
Hermes factory kit
  ↓
profiles + role skills + method skills + workflow skills + lane skills + Kanban templates
```

### 2.2 Component mapping

```text
Paperclip COMPANY.md
  → Hermes factory manifest and overview docs

Paperclip .paperclip.yaml
  → Hermes factory runtime config, profile config snippets, .env requirements

Paperclip agents/*/AGENTS.md
  → Hermes role skills and optional profile SOUL.md files

Paperclip skills/*/SKILL.md
  → Namespaced Hermes method skills

Paperclip tasks/*/TASK.md
  → Hermes workflow skills and Kanban task templates

Paperclip governance gates
  → Hermes Kanban dependencies and review-required blocks

Paperclip approval_gate flags
  → Kanban blocked/unblocked gate convention

Paperclip cwd / turn_budget / heartbeat_minutes
  → profile terminal.cwd, task workspace, task max_runtime, worker heartbeat conventions
```

### 2.3 Proposed generated artifact tree

Inside the Paperclip repo, add a Hermes port directory:

```text
paperclip-factory-kit/
  hermes/
    manifest.yaml
    README.md

    profiles/
      factory-orchestrator/
        SOUL.md
        config.yaml
      factory-planner/
        SOUL.md
        config.yaml
      factory-builder/
        SOUL.md
        config.yaml
      factory-reviewer/
        SOUL.md
        config.yaml
      factory-release-retro/
        SOUL.md
        config.yaml

    skills/
      roles/
        pfk-role-founder-ceo/SKILL.md
        pfk-role-product-designer/SKILL.md
        pfk-role-devex-lead/SKILL.md
        pfk-role-engineering-manager/SKILL.md
        pfk-role-implementation-engineer/SKILL.md
        pfk-role-staff-reviewer/SKILL.md
        pfk-role-qa-lead/SKILL.md
        pfk-role-security-officer/SKILL.md
        pfk-role-release-engineer/SKILL.md
        pfk-role-retro-ops-manager/SKILL.md

      methods/
        pfk-clean-code/SKILL.md
        pfk-refactoring-patterns/SKILL.md
        pfk-system-design/SKILL.md
        ...

      workflows/
        pfk-spawn-company/SKILL.md
        pfk-brownfield-entry/SKILL.md
        pfk-freeze-window/SKILL.md

      lanes/
        pfk-claude-code-lane/SKILL.md
        pfk-codex-lane/SKILL.md
        pfk-pi-lane/SKILL.md

    templates/
      kanban/
        spawn-company.yaml
        brownfield-entry.yaml
        build-slice.yaml
        review-gate.yaml
        release-gate.yaml
      prompts/
        founder-framing.md
        product-spec.md
        engineering-plan.md
        implementation-handoff.md
        review-handoff.md
        qa-evidence.md
        release-record.md
        retro.md
        claude-lane-prompt.md
        codex-lane-prompt.md
        pi-phase-prompt.md

    scripts/
      generate-hermes-port.ts
      install-hermes-port.ts
      verify-hermes-port.ts
```

### 2.4 Installed artifact tree in Hermes

Installed shared skills should land under the active Hermes profile or profile-specific skill directories.

For the default profile:

```text
~/.hermes/skills/paperclip-factory/
  roles/
  methods/
  workflows/
  lanes/
```

For dedicated profiles:

```text
~/.hermes/profiles/factory-orchestrator/skills/paperclip-factory/
~/.hermes/profiles/factory-builder/skills/paperclip-factory/
...
```

Recommendation:

- During prototype: install into default profile or `factory-orchestrator` only.
- During production use: install relevant subsets into each factory profile.

---

## 3. Profile Strategy

### 3.1 Why not start with ten profiles

Hermes profiles are durable identities with isolated config, env, SOUL, memory, sessions, skills, cron, plugins, and gateway state.

That is useful, but operationally expensive.

Start with fewer profiles, then split when needed.

### 3.2 Phase 1 profile set: one-profile prototype

Create one profile:

```text
factory-orchestrator
```

Responsibilities:

```text
- load role skills
- run workflows
- create Kanban tasks
- decide which role is active
- choose implementation lane
- verify outputs
- enforce gates
```

This mode proves the conversion without requiring multi-profile routing.

### 3.3 Phase 2 profile set: five-profile factory

Recommended first durable multi-profile set:

```text
factory-orchestrator
factory-planner
factory-builder
factory-reviewer
factory-release-retro
```

#### factory-orchestrator

Purpose:

```text
Own the board, parent runs, gates, decomposition, and routing.
```

Recommended tools:

```text
kanban
skills
session_search
memory
web, optional
file read, optional
```

Avoid:

```text
broad implementation tools when possible
```

#### factory-planner

Combines:

```text
founder-ceo
product-designer
engineering-manager
devex-lead
```

Purpose:

```text
turn ambiguous or semi-clear work into thesis, product spec, technical plan, and build queue
```

Recommended tools:

```text
skills
web
file read
terminal inspection
kanban comment/block/complete
```

Avoid:

```text
code modification unless explicitly required for planning artifacts
```

#### factory-builder

Combines:

```text
implementation-engineer
external implementation lane supervisor
```

Purpose:

```text
execute approved build queue items using Hermes, Claude Code, Codex, or Pi
```

Recommended tools:

```text
terminal
file
git
skills
kanban
browser if app verification needed
MCP tools for Pi, if enabled
```

#### factory-reviewer

Combines:

```text
staff-reviewer
security-officer
qa-lead
```

Purpose:

```text
review implementation, validate safety, run acceptance tests, collect evidence
```

Recommended tools:

```text
terminal
file
git diff
browser
vision/screenshot if needed
skills
kanban
```

#### factory-release-retro

Combines:

```text
release-engineer
retro-ops-manager
```

Purpose:

```text
prepare release records, validate canary/rollback evidence, and turn learnings into durable skill/profile/workflow updates
```

Recommended tools:

```text
terminal
GitHub/deploy tools where configured
skills
memory
session_search
kanban
```

### 3.4 Phase 3 profile set: full ten-profile factory

Only after five-profile mode works, split into:

```text
factory-founder
factory-product
factory-devex
factory-eng-manager
factory-implementation
factory-staff-reviewer
factory-security
factory-qa
factory-release
factory-retro
```

Full mapping:

| Paperclip agent | Hermes profile | Primary phases | Notes |
|---|---|---|---|
| founder-ceo | factory-founder | think, plan, reflect | thesis, wedge, final debrief |
| product-designer | factory-product | plan, review | UX spec and design review |
| devex-lead | factory-devex | plan, review | API/CLI/SDK docs and DX |
| engineering-manager | factory-eng-manager | plan | technical plan and build queue |
| implementation-engineer | factory-implementation | build | code changes through lanes |
| staff-reviewer | factory-staff-reviewer | review | structural code review |
| security-officer | factory-security | review, test | threat modeling and release block authority |
| qa-lead | factory-qa | test | acceptance evidence |
| release-engineer | factory-release | ship | release readiness, deploy/canary/rollback |
| retro-ops-manager | factory-retro | reflect | institutional learning |

---

## 4. Skill Conversion Strategy

### 4.1 Skill categories

Convert source skills into four Hermes categories:

```text
roles
methods
workflows
lanes
```

#### Role skills

Generated from:

```text
agents/*/AGENTS.md
```

Names:

```text
pfk-role-founder-ceo
pfk-role-product-designer
pfk-role-devex-lead
pfk-role-engineering-manager
pfk-role-implementation-engineer
pfk-role-staff-reviewer
pfk-role-qa-lead
pfk-role-security-officer
pfk-role-release-engineer
pfk-role-retro-ops-manager
```

#### Method skills

Generated from:

```text
skills/*/SKILL.md
```

Names should be prefixed:

```text
pfk-clean-code
pfk-system-design
pfk-refactoring-patterns
pfk-release-it
...
```

#### Workflow skills

Generated from:

```text
tasks/*/TASK.md
docs/greenfield-workflow.md
docs/brownfield-workflow.md
```

Names:

```text
pfk-spawn-company
pfk-brownfield-entry
pfk-freeze-window
pfk-factory-run-retro
```

#### Lane skills

New Hermes-native skills:

```text
pfk-claude-code-lane
pfk-codex-lane
pfk-pi-lane
```

### 4.2 Namespacing rule

Every imported Paperclip skill should use a `pfk-` prefix.

Reason:

```text
- avoid collisions with existing Hermes skills
- prevent broad global trigger pollution
- preserve ability to compare Paperclip-modified and native Hermes skills
- make rollback/uninstall easier
```

Example converted frontmatter:

```yaml
---
name: pfk-clean-code
description: Apply Paperclip Factory Kit clean-code guidance for readable, maintainable code.
version: 1.0.0
license: MIT
metadata:
  paperclip_factory:
    original_slug: clean-code
    original_path: skills/clean-code/SKILL.md
    source_repo: wondelai/skills
    usage: mirrored
    conversion: namespaced
---
```

### 4.3 gstack skill handling

Do not blindly import all gstack skills as executable Hermes skills.

Classify every gstack skill into:

```text
portable
needs-hermes-adaptation
reference-only
skip-initially
```

Adaptation checklist:

```text
- remove or rewrite references to ~/.claude/skills
- remove Claude-only tool names like AskUserQuestion unless mapped to Hermes clarify
- remove ExitPlanMode / Claude plan-mode semantics unless replaced with Hermes plan skill behavior
- remove direct gstack state mutation unless intentionally preserved
- rewrite slash command assumptions into Hermes skill instructions
- verify no absolute paths or secrets
- add Hermes-specific verification steps
```

### 4.4 Role skill content template

Each generated role skill should preserve the source role contract but add Hermes operational instructions.

Template:

```markdown
---
name: pfk-role-engineering-manager
description: Paperclip Factory Kit Engineering Manager role for planning, task decomposition, and Plan → Build gate preparation.
version: 1.0.0
license: MIT
metadata:
  paperclip_factory:
    original_slug: engineering-manager
    original_path: agents/engineering-manager/AGENTS.md
    phases: [plan]
    reports_to: founder-ceo
---

# Paperclip Role: Engineering Manager

## When to Use

Use when a factory run needs technical planning, architecture boundaries, task decomposition, or Plan → Build gate preparation.

## Hermes Operating Rules

1. If running as a Kanban worker, call `kanban_show` first.
2. Treat prior comments and attachments as inputs.
3. Produce a named handoff artifact.
4. Do not implement code unless explicitly assigned implementation work.
5. Use `kanban_comment` for structured handoff notes.
6. Use `kanban_block` when approval or missing context is required.
7. Use `kanban_complete` only when the assigned planning output is complete.

## Source Role Contract

[preserved adapted content from AGENTS.md]

## Output Contract

Return:

- technical plan
- architecture notes
- risk list
- build queue
- validation commands
- first slice recommendation
```

### 4.5 Method skill conversion template

```markdown
---
name: pfk-system-design
description: Paperclip Factory Kit system design method skill for distributed system planning and review.
version: 1.0.0
license: MIT
metadata:
  paperclip_factory:
    original_slug: system-design
    original_path: skills/system-design/SKILL.md
    source_repo: wondelai/skills
    conversion: namespaced
---

# System Design

[adapted original body]

## Hermes Notes

- Use this as methodology guidance, not as authority to skip verification.
- When producing a plan, include validation and rollback strategy.
```

---

## 5. Kanban Workflow Design

### 5.1 Board

Create a dedicated board:

```bash
hermes kanban boards create paperclip-factory \
  --name "Paperclip Factory" \
  --description "Hermes-native Paperclip Factory Kit runs" \
  --icon 🏭
```

### 5.2 Parent run task

Each factory run gets one parent task.

Title format:

```text
Factory run: <short wedge/title>
```

Body template:

```markdown
# Factory Run

## Brief

<company_brief or brownfield change brief>

## Entry Mode

- Mode: greenfield | brownfield | maintenance | review-only | retro-only
- Entry phase: think | plan | build | review | test | ship | reflect
- Reason for entry phase:

## Required Outputs

- thesis/spec/plan/build queue as applicable
- code or implementation artifact as applicable
- review/security/QA evidence as applicable
- release record if shipping
- retrospective and follow-up issues

## Constraints

- workspace:
- repository:
- external lanes allowed: Hermes | Claude | Codex | Pi
- dangerous actions require human approval: yes
```

### 5.3 Child task graph for greenfield mode

Create linked tasks:

```text
parent: Factory run: <title>

children:
  1. Founder framing
  2. Product planning
  3. Engineering planning
  4. DevEx planning, optional
  5. Plan gate
  6. Build slice 1
  7. Staff review slice 1
  8. Security review slice 1, if applicable
  9. QA acceptance slice 1
  10. Release readiness
  11. Ship/canary/rollback record
  12. Retro and institutional learning
```

Dependencies:

```text
Founder framing → Product planning
Founder framing → Engineering planning
Founder framing → Security threat note, if relevant
Product planning → Engineering planning
DevEx planning → Engineering planning
Engineering planning → Plan gate
Plan gate → Build slice 1
Build slice 1 → Staff review
Build slice 1 → Security review, if relevant
Staff review + Security review → QA
QA → Release readiness
Release readiness + Security approval + QA evidence → Ship
Ship → Retro
```

### 5.4 Brownfield entry rule

Use source repo decision table:

```text
Ambiguous brief, real product hypothesis
  → enter at think / founder

Clear product intent, no architecture or task graph
  → enter at plan / engineering-manager

Architecture decision made, no task graph
  → enter at plan / engineering-manager

Task graph exists, code not started
  → enter at build / implementation-engineer

Code written, never formally reviewed
  → enter at review / staff-reviewer

Code merged, never ran through QA discipline
  → enter at test / qa-lead

Shipped, no retrospective
  → enter at reflect / retro-ops-manager
```

### 5.5 Gate representation

#### Plan → Build gate

Implementation:

```text
Engineering planner comments with plan artifact.
Planner blocks or completes according to mode.
Orchestrator/human/founder reviews.
Task unblocked or child build tasks created only after approval.
```

Kanban block reason:

```text
review-required: Plan → Build approval needed. Review technical plan and build queue.
```

#### Build → Review gate

Builder must not complete code-changing task as done unless no review is required.

Preferred convention:

```text
builder calls kanban_comment with structured diff/test metadata
builder calls kanban_block(reason="review-required: Build complete; staff review required before QA")
```

#### Review → Ship gate

Represent as multiple prerequisite tasks:

```text
release-readiness-check
security-signoff
qa-evidence-signoff
```

Ship task depends on all three.

#### Ship → Reflect gate

Ship task must record:

```text
- deploy/release timestamp or explicit no-deploy release decision
- canary result, if deployed
- rollback plan
- release notes
```

Retro task depends on ship task.

---

## 6. External Agent Lane Strategy

### 6.1 Ownership rules for all lanes

All external lanes follow these rules:

```text
1. Hermes owns Kanban lifecycle.
2. External agents must not call kanban_complete/block/create/unblock directly.
3. External output is candidate work, not accepted work.
4. Hermes must inspect changed files and diffs.
5. Hermes must run or verify canonical tests.
6. Hermes must record exact commands and evidence.
7. Hermes must block for review when a code change needs human/role approval.
8. Hermes must preserve prompts/replies/logs as artifacts.
```

### 6.2 Lane selection policy

```text
Hermes direct tools
  Use for small edits, docs, verification, reading code, straightforward fixes.

Claude Code
  Use for nuanced implementation, refactors, large code reasoning, independent code review.

Codex CLI
  Use for bounded code edits in isolated worktrees where Codex can produce a diff and exit.

Codex app-server Hermes runtime
  Use for dedicated builder/reviewer profiles where Codex should be the model runtime.

Pi
  Use when existing Pi project sessions matter, when continuation/forking matters, or when using automated research → plan → implement prompt/reply workflows.
```

### 6.3 Claude Code lane

Skill:

```text
pfk-claude-code-lane
```

Workflow:

```text
1. Builder receives Kanban task.
2. Builder creates or verifies isolated git worktree.
3. Builder writes Claude prompt file.
4. Builder runs Claude Code in bounded print mode when possible.
5. Builder captures output.
6. Builder inspects diff.
7. Builder runs verification independently.
8. Builder accepts, partially accepts, or rejects changes.
9. Builder comments evidence and blocks for review.
```

Example command template:

```bash
claude -p "$(cat .hermes/factory-runs/<run-id>/claude/prompts/01-build.md)" \
  --allowedTools "Read,Edit,Bash" \
  --max-turns 10 \
  --output-format json
```

Use interactive tmux only when print mode is insufficient.

Claude prompt must include:

```text
- task id
- repo path
- worktree path
- branch name
- allowed files/scope
- prohibited actions
- acceptance criteria
- verification commands
- statement that Hermes owns lifecycle
- required final report format
```

### 6.4 Codex CLI lane

Skill:

```text
pfk-codex-lane
```

Base on existing Hermes `kanban-codex-lane` pattern.

Workflow:

```text
1. Builder receives Kanban task.
2. Builder checks Codex availability/auth.
3. Builder creates isolated worktree.
4. Builder writes Codex prompt.
5. Builder runs `codex exec` for bounded work.
6. Builder monitors process and timeout.
7. Builder inspects diff.
8. Builder runs canonical tests.
9. Builder records result.
10. Builder blocks for review-required or completes non-code task.
```

Example command template:

```bash
codex exec --full-auto "$(cat .hermes/factory-runs/<run-id>/codex/prompts/01-build.md)"
```

Never rely on Codex self-report alone.

### 6.5 Codex app-server runtime profile

Optional dedicated profiles:

```text
factory-builder-codex
factory-reviewer-codex
```

Use when:

```text
- Codex should be the native runtime for the profile
- Codex sandbox/tooling/plugins are desired
- profile does not need Hermes delegate_task, memory, session_search, or todo inside the turn
```

Do not use Codex app-server runtime for the main orchestrator if the orchestrator needs:

```text
delegate_task
memory
session_search
todo
```

### 6.6 Pi lane

Skill:

```text
pfk-pi-lane
```

Purpose:

```text
Use Pi Coding Agent as a sessionful project worker through RPC/MCP, preserving existing Pi sessions and enabling automated prompt/reply loops.
```

Minimum MCP/RPC tools needed:

```text
pi_list_sessions
pi_get_session
pi_get_messages
pi_get_last_assistant_text
pi_prompt
pi_steer
pi_follow_up
pi_new_session
pi_switch_session
pi_fork
pi_clone
pi_get_state
pi_get_session_stats
```

Pi workflow:

```text
1. Builder receives task.
2. Builder determines Pi lane is appropriate.
3. Builder lists existing Pi sessions for project/workspace.
4. Builder selects, continues, forks, or starts a Pi session.
5. Builder writes phase prompt to artifact directory.
6. Builder sends prompt through Pi RPC/MCP.
7. Builder reads Pi reply.
8. Builder saves reply.
9. Builder parses HANDOFF block.
10. Builder decides whether to continue, fork, stop, or escalate.
11. Builder inspects files/diff and runs verification.
12. Builder comments result into Kanban.
```

Required Pi reply handoff format:

```markdown
HANDOFF:
- Phase:
- Summary:
- Files inspected:
- Files changed:
- Commands run:
- Tests run:
- Blockers:
- Risks:
- Recommended next prompt:
```

Pi prompt must include:

```text
Hermes owns lifecycle.
Do not mark work done externally.
Do not fabricate commands/tests.
Return exact outputs or say not run.
Use HANDOFF block exactly.
Stop after the requested phase unless asked to continue.
```

---

## 7. Factory Run Artifact Model

Each factory run should create a project-local artifact directory:

```text
<project>/.hermes/factory-runs/<YYYYMMDD-HHMMSS-title>/
```

Recommended contents:

```text
run.md
session-map.md
thesis.md
product-spec.md
devex-spec.md
technical-plan.md
build-queue.md
implementation-log.md
review.md
security-review.md
qa-evidence.md
release-record.md
retro.md
handoff.json

claude/
  prompts/
  replies/
  logs/

codex/
  prompts/
  replies/
  logs/

pi/
  sessions.md
  prompts/
  replies/
  logs/
```

### 7.1 run.md template

```markdown
# Factory Run: <title>

## Metadata

- Run id:
- Created:
- Board:
- Parent task:
- Project:
- Repo:
- Entry mode:
- Entry phase:
- Orchestrator profile:

## Brief

<brief>

## Constraints

- allowed lanes:
- forbidden actions:
- required tests:
- release policy:

## Current Status

<updated during run>
```

### 7.2 handoff.json template

```json
{
  "run_id": "",
  "board": "paperclip-factory",
  "parent_task": "",
  "project_root": "",
  "repo": "",
  "entry_phase": "",
  "artifacts": {
    "thesis": "thesis.md",
    "technical_plan": "technical-plan.md",
    "build_queue": "build-queue.md",
    "review": "review.md",
    "qa_evidence": "qa-evidence.md",
    "release_record": "release-record.md",
    "retro": "retro.md"
  },
  "external_sessions": {
    "pi": [],
    "claude": [],
    "codex": []
  },
  "gates": {
    "plan_to_build": "pending",
    "build_to_review": "pending",
    "review_to_ship": "pending",
    "ship_to_reflect": "pending"
  }
}
```

---

## 8. Runtime Config and Profile Config

### 8.1 Factory runtime config

Generate project-local config:

```text
<project>/.hermes/factory/factory.yaml
```

Template:

```yaml
schema: hermes-paperclip-factory/v1
source_package: tayiorbeii/paperclip-factory-kit
board: paperclip-factory
profiles:
  orchestrator: factory-orchestrator
  planner: factory-planner
  builder: factory-builder
  reviewer: factory-reviewer
  release_retro: factory-release-retro
lanes:
  hermes_direct:
    enabled: true
  claude_code:
    enabled: true
    mode: print
    max_turns: 10
  codex_cli:
    enabled: true
    mode: exec
  codex_runtime:
    enabled_profiles: []
  pi:
    enabled: true
    mcp_server: pi-bridge
artifacts:
  root: .hermes/factory-runs
gates:
  plan_to_build: required
  build_to_review: required
  review_to_ship:
    release: required
    security: required_when_surface_or_secret_or_network_changes
    qa: required
  ship_to_reflect: required
safety:
  require_worktree_for_external_lanes: true
  require_hermes_verification: true
  require_human_approval_for_deploy: true
```

### 8.2 Profile config snippets

#### factory-orchestrator config

```yaml
terminal:
  backend: local
  cwd: /absolute/path/to/project

kanban:
  dispatch_in_gateway: true

agent:
  max_turns: 90
```

Recommended enabled toolsets:

```text
kanban
skills
memory
session_search
web
file
terminal, limited if possible
```

#### factory-builder config

```yaml
terminal:
  backend: local
  cwd: /absolute/path/to/project

agent:
  max_turns: 120
```

Recommended enabled toolsets:

```text
terminal
file
skills
kanban
browser, optional
web, optional
mcp/pi, if enabled
```

#### factory-builder-codex config

```yaml
model:
  openai_runtime: codex_app_server

terminal:
  backend: local
  cwd: /absolute/path/to/project
```

Use only for Codex-native worker profile.

---

## 9. Implementation Phases

## Phase 0 — Preserve source and define target

### Task 0.1: Create a dedicated working branch

**Objective:** Keep the Hermes port isolated from source repo baseline.

**Files:** none initially.

**Commands:**

```bash
cd /path/to/paperclip-factory-kit
git checkout -b feat/hermes-factory-port
```

**Verification:**

```bash
git status --short --branch
```

Expected:

```text
## feat/hermes-factory-port
```

### Task 0.2: Add Hermes port README stub

**Objective:** Create a discoverable place for generated/handwritten Hermes port docs.

**Create:**

```text
hermes/README.md
```

**Content:**

```markdown
# Hermes Port of Paperclip Factory Kit

This directory contains generated and handwritten artifacts for using the Paperclip Factory Kit inside Hermes Agent.

Hermes is the lifecycle owner. External agents such as Claude Code, Codex, and Pi are implementation lanes only.
```

**Verification:**

```bash
test -f hermes/README.md
```

---

## Phase 1 — Build the conversion inventory

### Task 1.1: Generate source manifest

**Objective:** Produce a machine-readable inventory of company, agents, tasks, skills, and references.

**Create:**

```text
hermes/manifest.yaml
scripts/hermes/generate-hermes-manifest.ts
```

**Manifest fields:**

```yaml
schema: hermes-paperclip-port/v1
source:
  repo: tayiorbeii/paperclip-factory-kit
  version: 0.1.0
company:
  path: COMPANY.md
agents: []
skills: []
tasks: []
workflows: []
gates: []
conversion:
  skill_prefix: pfk-
  generated_at: ""
```

**Verification command:**

```bash
bun run scripts/hermes/generate-hermes-manifest.ts
```

Expected:

```text
wrote hermes/manifest.yaml
agents: 10
skills: 86
```

### Task 1.2: Classify skills

**Objective:** Prevent unsafe or noisy imports.

**Create:**

```text
hermes/skill-classification.yaml
scripts/hermes/classify-skills.ts
```

**Classification values:**

```text
portable
needs-hermes-adaptation
reference-only
skip-initially
```

**Initial automatic rules:**

```text
If skill body mentions ~/.claude → needs-hermes-adaptation
If skill body mentions AskUserQuestion → needs-hermes-adaptation
If skill body mentions ExitPlanMode → needs-hermes-adaptation
If skill metadata source repo is wondelai/skills → portable unless other rules match
If skill name starts gstack- → needs-hermes-adaptation unless manually allowlisted
```

**Verification:**

```bash
bun run scripts/hermes/classify-skills.ts
```

Expected output:

```text
wrote hermes/skill-classification.yaml
portable: <n>
needs-hermes-adaptation: <n>
reference-only: <n>
skip-initially: <n>
```

### Task 1.3: Add verification for conversion inventory

**Objective:** Fail early when source references break.

**Modify:**

```text
scripts/verify.ts
```

or create:

```text
scripts/hermes/verify-hermes-port.ts
```

**Checks:**

```text
- every agent skill reference resolves
- every generated pfk skill name is unique
- every role has phase metadata
- every gate owner resolves to a role
- every gstack skill has classification
- no generated file has absolute /home or /Users path unless allowlisted
- no generated file has secret-looking token
```

---

## Phase 2 — Generate role skills

### Task 2.1: Add role skill generator

**Objective:** Convert `agents/*/AGENTS.md` into Hermes role skills.

**Create:**

```text
scripts/hermes/generate-role-skills.ts
hermes/skills/roles/*/SKILL.md
```

**Output names:**

```text
pfk-role-founder-ceo
pfk-role-product-designer
pfk-role-devex-lead
pfk-role-engineering-manager
pfk-role-implementation-engineer
pfk-role-staff-reviewer
pfk-role-qa-lead
pfk-role-security-officer
pfk-role-release-engineer
pfk-role-retro-ops-manager
```

**Generated skill must include:**

```text
- frontmatter
- When to Use
- Hermes Operating Rules
- Source Role Contract
- Output Contract
- Kanban Worker Behavior
- Handoff Format
```

### Task 2.2: Verify role skill output

**Objective:** Confirm all ten roles generated and contain required sections.

**Command:**

```bash
find hermes/skills/roles -name SKILL.md | wc -l
```

Expected:

```text
10
```

**Additional check:**

```bash
rg "## Hermes Operating Rules|## Output Contract|## Kanban Worker Behavior" hermes/skills/roles
```

Expected: matches in every role skill.

---

## Phase 3 — Generate method skills

### Task 3.1: Add method skill generator

**Objective:** Convert portable Paperclip method skills into namespaced Hermes skills.

**Create:**

```text
scripts/hermes/generate-method-skills.ts
hermes/skills/methods/*/SKILL.md
```

**Rules:**

```text
- prefix every name with pfk-
- preserve source attribution
- preserve license
- preserve original slug in metadata
- add Hermes Notes section
- avoid importing skip-initially skills
- mark reference-only skills as reference only in description/body
```

### Task 3.2: Patch gstack skills for Hermes where useful

**Objective:** Convert useful gstack skills into Hermes-safe versions.

**Manual adaptation required for each selected gstack skill:**

```text
- gstack-review
- gstack-qa
- gstack-codex
- gstack-careful
- gstack-pair-agent
- gstack-ship
- gstack-canary
- gstack-retro
- gstack-learn
```

**Replacement mapping:**

```text
AskUserQuestion → clarify tool guidance
ExitPlanMode → finish plan file or ask for approval
~/.claude/skills → Hermes skill paths or omit
Claude-specific plan mode → Hermes plan skill behavior
slash command invocation → skill trigger instructions
```

### Task 3.3: Verify method skills

**Command:**

```bash
find hermes/skills/methods -name SKILL.md | wc -l
rg "~/.claude|AskUserQuestion|ExitPlanMode" hermes/skills/methods
```

Expected:

```text
No unsafe references in executable method skills.
```

If reference-only skills retain those strings, they must clearly say they are reference-only and must not execute those instructions directly.

---

## Phase 4 — Generate workflow skills

### Task 4.1: Generate `pfk-spawn-company`

**Objective:** Convert `tasks/spawn-company/TASK.md` into a Hermes workflow skill.

**Create:**

```text
hermes/skills/workflows/pfk-spawn-company/SKILL.md
hermes/skills/workflows/pfk-spawn-company/templates/*.md
```

**Workflow skill must include:**

```text
- greenfield entry conditions
- required input: company_brief
- artifact directory setup
- Kanban parent task template
- child task graph
- gate conventions
- lane selection policy
- completion standard
```

### Task 4.2: Generate `pfk-brownfield-entry`

**Objective:** Encode brownfield entry rules.

**Create:**

```text
hermes/skills/workflows/pfk-brownfield-entry/SKILL.md
```

**Must include decision table:**

```text
ambiguous brief → think
clear intent no architecture → plan
task graph exists → build
code written → review
merged untested → test
shipped no retro → reflect
```

### Task 4.3: Generate Kanban templates

**Create:**

```text
hermes/templates/kanban/spawn-company.yaml
hermes/templates/kanban/brownfield-entry.yaml
hermes/templates/kanban/build-slice.yaml
hermes/templates/kanban/review-gate.yaml
hermes/templates/kanban/release-gate.yaml
```

**Template fields:**

```yaml
title:
body:
assignee:
workspace:
dependencies:
gate:
required_artifacts:
completion_standard:
```

---

## Phase 5 — Generate profiles

### Task 5.1: Generate five-profile set

**Create:**

```text
hermes/profiles/factory-orchestrator/SOUL.md
hermes/profiles/factory-orchestrator/config.yaml
hermes/profiles/factory-planner/SOUL.md
hermes/profiles/factory-planner/config.yaml
hermes/profiles/factory-builder/SOUL.md
hermes/profiles/factory-builder/config.yaml
hermes/profiles/factory-reviewer/SOUL.md
hermes/profiles/factory-reviewer/config.yaml
hermes/profiles/factory-release-retro/SOUL.md
hermes/profiles/factory-release-retro/config.yaml
```

### Task 5.2: Profile SOUL.md template

Use short operational identities, not full role dumps.

Example:

```markdown
# Factory Builder

You are the Paperclip Factory Builder profile for Hermes.

You execute approved build tasks. You may use Hermes direct tools, Claude Code, Codex, or Pi lanes, but Hermes owns final lifecycle state.

Rules:

1. If spawned from Kanban, call `kanban_show` first.
2. Never mark code-changing work done without verification.
3. Use isolated worktrees for external agent lanes.
4. Treat external agent output as untrusted until inspected and tested.
5. Record changed files, commands run, tests run, risks, and artifacts.
6. For code changes, block with `review-required:` unless explicitly told no review is needed.
```

### Task 5.3: Add installer script for profiles

**Create:**

```text
scripts/hermes/install-profiles.ts
```

**Behavior:**

```text
- check whether profile exists
- create if missing with hermes profile create <name> --description <description>
- copy or patch SOUL.md
- apply config snippets carefully
- install relevant skills
- never overwrite existing profile files without backup
```

**Verification:**

```bash
hermes profile list
hermes profile show factory-orchestrator
```

---

## Phase 6 — Build Claude/Codex/Pi lane skills

### Task 6.1: Create Claude Code lane skill

**Create:**

```text
hermes/skills/lanes/pfk-claude-code-lane/SKILL.md
hermes/skills/lanes/pfk-claude-code-lane/templates/claude-lane-prompt.md
```

**Must include:**

```text
- capability check: command -v claude && claude --version
- print mode command template
- tmux fallback for interactive mode
- worktree isolation requirements
- prompt format
- monitoring and timeout rules
- verification and diff reconciliation
- cleanup rules
```

### Task 6.2: Create Codex lane skill

**Create:**

```text
hermes/skills/lanes/pfk-codex-lane/SKILL.md
hermes/skills/lanes/pfk-codex-lane/templates/codex-lane-prompt.md
```

**Base on:**

```text
Hermes bundled kanban-codex-lane skill
```

**Must include:**

```text
- capability check: command -v codex && codex --version
- `codex exec` pattern
- optional /goal pattern
- worktree isolation
- sandbox guidance
- exact forbidden actions
- Hermes-owned lifecycle rule
```

### Task 6.3: Create Pi lane skill

**Create:**

```text
hermes/skills/lanes/pfk-pi-lane/SKILL.md
hermes/skills/lanes/pfk-pi-lane/templates/pi-phase-prompt.md
```

**Must include:**

```text
- Pi MCP/RPC prerequisites
- session discovery
- continue vs fork vs new session rules
- prompt/reply artifact capture
- HANDOFF block parser contract
- continuation loop rules
- verification rules
```

### Task 6.4: Build Pi MCP bridge separately

Reference existing plan:

```text
/home/ubuntu/docs/plans/2026-06-24-pi-bridge-install-plan.md
```

The Pi bridge is a dependency of full Pi lane automation but should be implemented independently.

---

## Phase 7 — Runtime installer and verifier

### Task 7.1: Create `install-hermes-port` script

**Create:**

```text
scripts/hermes/install-hermes-port.ts
```

**Inputs:**

```text
--profile-set one|five|ten
--target-profile factory-orchestrator
--project-root /absolute/path
--install-skills shared|per-profile
--enable-pi true|false
--dry-run
```

**Behavior:**

```text
- verify source manifest
- generate artifacts if stale
- create selected profiles
- copy/install skills
- create or update factory.yaml
- create Kanban board if requested
- print next commands
```

### Task 7.2: Create `verify-hermes-port` script

**Create:**

```text
scripts/hermes/verify-hermes-port.ts
```

**Checks:**

```text
Source checks:
- source repo files exist
- manifest current
- agents: 10
- skills: 86 or expected count

Generated checks:
- role skills: 10
- workflow skills present
- lane skills present
- profile templates present
- skill names unique
- gstack classifications present

Installed checks:
- Hermes command available
- requested profiles exist
- required skills installed
- Kanban board exists
- Pi MCP configured if enabled
- claude/codex commands available if enabled
```

---

## Phase 8 — First pilot run

### Task 8.1: Run a read-only planning pilot

**Objective:** Validate workflow without allowing code writes.

Use a small brief:

```text
Create a tiny CLI tool that summarizes a markdown file and outputs JSON metadata.
```

Run mode:

```text
one-profile or five-profile
read-only planning only
no external lanes
no code modification
```

Expected artifacts:

```text
thesis.md
technical-plan.md
build-queue.md
handoff.json
Kanban parent + planning children
```

### Task 8.2: Run a controlled build pilot

**Objective:** Let builder modify a disposable repo.

Use:

```text
scratch repo or temporary git repo
```

Allowed lanes:

```text
Hermes direct only first
then Claude or Codex
then Pi
```

Required validation:

```text
git diff inspected
tests run
review-required block produced
reviewer approves or requests changes
```

### Task 8.3: Run a Pi session pilot

**Objective:** Validate prompt/reply loop with existing Pi sessions.

Steps:

```text
1. list Pi sessions
2. choose or create session
3. send research prompt
4. read reply
5. save reply artifact
6. send follow-up prompt based on HANDOFF
7. stop before code changes unless explicitly approved
```

---

## 10. Validation Gates and Completion Standards

### 10.1 Conversion completion

The port is minimally complete when:

```text
- source manifest generated
- 10 role skills generated
- portable method skills generated with pfk prefix
- gstack skills classified
- pfk-spawn-company workflow generated
- five profile templates generated
- three lane skills generated
- install and verify scripts exist
- verifier passes
```

### 10.2 Operational completion

The factory is operational when:

```text
- factory-orchestrator profile exists
- at least five-profile set works or one-profile prototype works
- paperclip-factory Kanban board exists
- orchestrator can create a parent run and child tasks
- planner can produce a technical plan/build queue
- builder can execute a small task in isolated workspace
- reviewer can block/approve with evidence
- release-retro can produce release/retro artifacts
```

### 10.3 External lane completion

Claude lane complete when:

```text
- capability check works
- isolated worktree created
- Claude prompt saved
- Claude output saved
- diff inspected
- tests rerun by Hermes
- Kanban handoff recorded
```

Codex lane complete when:

```text
- capability check works
- `codex exec` bounded run works
- diff inspected
- tests rerun by Hermes
- Kanban handoff recorded
```

Pi lane complete when:

```text
- Pi sessions can be listed
- existing session can be continued or forked
- prompt and reply artifacts saved
- HANDOFF block parsed
- Hermes can decide continue/fork/stop
- Hermes verifies any file changes before completion
```

---

## 11. Risks and Mitigations

### Risk 1: Skill namespace pollution

Problem:

```text
86 broad skills could over-trigger or collide with existing Hermes skills.
```

Mitigation:

```text
Use pfk- prefix and install into factory profiles first.
```

### Risk 2: gstack skills contain Claude-specific behavior

Problem:

```text
Some gstack skills assume Claude Code paths, tools, and plan-mode behavior.
```

Mitigation:

```text
Classify and adapt. Do not import all as executable on day one.
```

### Risk 3: too many profiles too early

Problem:

```text
Ten profiles add operational overhead before value is proven.
```

Mitigation:

```text
Start with one profile, then five, then ten.
```

### Risk 4: external agent self-report

Problem:

```text
Claude, Codex, or Pi may claim work/tests succeeded incorrectly.
```

Mitigation:

```text
Hermes independently inspects diffs and runs tests.
```

### Risk 5: profiles are not sandboxes

Problem:

```text
Hermes profiles isolate memory/config, not filesystem access.
```

Mitigation:

```text
Use git worktrees, explicit terminal.cwd, MCP tool filters, and lane-specific allowed roots.
```

### Risk 6: orchestrator starts implementing

Problem:

```text
The orchestrator may be tempted to do builder work.
```

Mitigation:

```text
Limit orchestrator tools and encode anti-implementation rules in SOUL.md and workflow skills.
```

### Risk 7: Pi automation loops too long

Problem:

```text
Automated prompt/reply loops can drift or continue without clear stop conditions.
```

Mitigation:

```text
Require phase prompts, HANDOFF blocks, max iterations, artifact logs, and explicit stop/escalate criteria.
```

---

## 12. Open Questions

1. Should the initial install target the default Hermes profile or a dedicated `factory-orchestrator` profile only?

Recommended answer:

```text
dedicated factory-orchestrator profile
```

2. Should method skills be installed globally or per profile?

Recommended answer:

```text
per profile at first; shared/global only after stable
```

3. Should gstack skills be executable or reference-only initially?

Recommended answer:

```text
reference-only unless adapted and verified
```

4. Should Pi bridge be MCP-first or native Hermes plugin first?

Recommended answer:

```text
MCP-first; native plugin only if MCP is insufficient for long-lived steering/session registry behavior
```

5. Should Codex app-server runtime be used for orchestrator?

Recommended answer:

```text
no; use it only for builder/reviewer profiles because orchestrator benefits from Hermes-native memory/session_search/delegation
```

---

## 13. Suggested Execution Order

Use this order:

```text
1. Generate manifest and classification.
2. Generate role skills.
3. Generate portable method skills with pfk prefix.
4. Generate workflow skills and Kanban templates.
5. Generate one-profile orchestrator template.
6. Run read-only planning pilot.
7. Generate five-profile templates.
8. Run Kanban routing pilot.
9. Add Claude lane.
10. Add Codex lane.
11. Add Pi lane after Pi MCP bridge is working.
12. Run controlled build pilot in disposable repo.
13. Run full greenfield pilot.
14. Run brownfield pilot in existing repo.
15. Consider full ten-profile split.
```

---

## 14. Immediate Next Actions

### Next Action 1: Create source repo worktree/branch

```bash
cd /path/to/paperclip-factory-kit
git checkout -b feat/hermes-factory-port
```

### Next Action 2: Create `hermes/README.md`

```bash
mkdir -p hermes
$EDITOR hermes/README.md
```

### Next Action 3: Write manifest generator

Create:

```text
scripts/hermes/generate-hermes-manifest.ts
```

### Next Action 4: Generate role skills first

This is the highest-leverage conversion because it captures the ten-agent model without prematurely creating ten profiles.

### Next Action 5: Create `factory-orchestrator` prototype profile

```bash
hermes profile create factory-orchestrator \
  --description "Orchestrates Paperclip Factory Kit workflows through Hermes Kanban, role skills, and external implementation lanes."
```

### Next Action 6: Run a read-only planning pilot

Use one small brief and require only artifacts, no code changes.

---

## 15. Final Target State

The final system should feel like this:

```text
Taylor: Run a factory pass on this idea/repo.

Didi/factory-orchestrator:
  - identifies greenfield or brownfield entry phase
  - opens a Kanban parent task
  - creates linked child tasks
  - dispatches planning to factory-planner
  - dispatches implementation to factory-builder
  - builder chooses Hermes/Claude/Codex/Pi lane
  - reviewer validates code/security/QA
  - release-retro records ship/retro artifacts
  - all prompts, replies, diffs, tests, and decisions are saved
```

The port is successful when Paperclip's role discipline and factory loop survive the migration, while Hermes provides the durable coordination layer and external agent orchestration.

The most important invariant:

```text
No lane, profile, or imported skill can bypass Hermes verification and Kanban gates.
```
