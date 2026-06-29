#!/usr/bin/env bash
set -euo pipefail

# Universal project ledger/bootstrap script for AI-agent-assisted repos.
#
# Usage:
#   ./init_project_ledger_universal.sh
#   ./init_project_ledger_universal.sh /path/to/project-root
#
# Defaults:
#   - Detects git root when no path is provided.
#   - Updates existing governance files.
#   - Creates backups before replacing existing files.
#
# Optional:
#   UPDATE_EXISTING=0 ./init_project_ledger_universal.sh
#   BACKUP_EXISTING=0 ./init_project_ledger_universal.sh

if [[ $# -gt 0 ]]; then
  ROOT_DIR="$1"
else
  ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
fi

cd "$ROOT_DIR"

TODAY="$(date +%F)"
RUN_ID="$(date +%Y%m%d%H%M%S)"

UPDATE_EXISTING="${UPDATE_EXISTING:-1}"
BACKUP_EXISTING="${BACKUP_EXISTING:-1}"

mkdir -p \
  .opencode/commands \
  docs/ai \
  docs/adr \
  docs/plans \
  docs/logs

write_file() {
  local file="$1"
  shift

  local tmp
  tmp="$(mktemp)"

  cat > "$tmp"

  mkdir -p "$(dirname "$file")"

  if [[ -f "$file" ]]; then
    if cmp -s "$tmp" "$file"; then
      rm "$tmp"
      echo "ok: $file unchanged"
      return 0
    fi

    if [[ "$UPDATE_EXISTING" != "1" ]]; then
      rm "$tmp"
      echo "skip: $file exists (UPDATE_EXISTING=0)"
      return 0
    fi

    if [[ "$BACKUP_EXISTING" == "1" ]]; then
      cp "$file" "${file}.bak-${RUN_ID}"
      echo "backup: ${file}.bak-${RUN_ID}"
    fi

    mv "$tmp" "$file"
    echo "update: $file"
    return 0
  fi

  mv "$tmp" "$file"
  echo "create: $file"
}

write_file "AGENTS.md" <<'MD'
# Agent Instructions

These instructions apply to the whole repository unless a more specific `AGENTS.md` exists in a subdirectory.

This repository is managed with project-level AI context, ADRs, plans, and task logs.

## Critical rule

Do not assume the project stack, folder roles, deployment strategy, CMS setup, or architecture from this file alone.

Agents must inspect the actual repository before writing project-specific context or making architectural decisions.

## First initialization protocol

Before any non-trivial work, check `docs/ai/PROJECT_CONTEXT.md`.

If the file is missing, empty, or contains:

```text
Status: Uninitialized
```

then the first task is to initialize project context.

### How to initialize `docs/ai/PROJECT_CONTEXT.md`

Inspect the repository from the root.

Look for, but do not blindly assume:

- root `package.json`
- workspace files such as `pnpm-workspace.yaml`, `turbo.json`, `nx.json`, `lerna.json`
- app folders such as `frontend/`, `web/`, `app/`, `site/`
- CMS/studio folders such as `studio/`, `sanity/`, `cms/`
- `next.config.*`
- `sanity.config.*`
- `tailwind.config.*`
- `tsconfig.json`
- `.env.example` files
- deployment config such as `vercel.json`, Netlify config, Docker files, CI files
- source directories such as `src/`, `app/`, `pages/`, `components/`, `lib/`

If this is a monorepo, identify each workspace/app and describe its role.

For example, if `frontend/` and `studio/` exist, verify their actual purpose from their package files and config before writing that they are the public frontend and Sanity Studio.

### `PROJECT_CONTEXT.md` must include

- Product summary
- Business goal
- Target audience
- Repository topology
- Detected stack
- Apps/workspaces
- Important directories
- Main commands
- Architecture summary
- Content/CMS model status
- Data/query layer status
- Integration status
- Deployment status
- Current constraints
- Known risks
- Open questions

All claims must be based on files present in the repo. If something is unknown, write `TODO` or add it to open questions.

Do not store secrets, tokens, credentials, private keys, or private client data.

## Required reading before non-trivial work

Before planning or editing files, read:

1. `AGENTS.md`
2. `docs/ai/PROJECT_CONTEXT.md`
3. `docs/ai/PROJECT_LEDGER.md`
4. `docs/ai/AGENT_PROTOCOL.md`
5. Relevant ADRs in `docs/adr/`
6. Relevant active plans in `docs/plans/`

## Planning protocol

For multi-step work, create or update a plan in `docs/plans/`.

Plans should include:

- Goal
- Non-goals
- Context
- Relevant files
- Relevant ADRs
- Implementation steps
- Verification checklist
- Risks
- Completion notes

## ADR protocol

Create an ADR when a decision affects long-term architecture.

Examples:

- content model structure
- query/data layer strategy
- rendering strategy
- routing strategy
- preview/draft mode
- SEO metadata model
- image pipeline
- deployment architecture
- major dependency choices
- cross-cutting component conventions

ADRs live in `docs/adr/`.

## Logging protocol

After non-trivial work, create or update a task log in `docs/logs/`.

Logs must include:

- Date
- Task
- Agent
- Summary
- Files changed
- Verification performed
- Architectural impact
- Risks
- Follow-ups

Keep logs factual and concise.

## Ledger protocol

Update `docs/ai/PROJECT_LEDGER.md` when changes affect:

- current phase
- active priorities
- active plans
- ADR status
- architecture decisions
- known risks
- open questions
- significant recent changes

The ledger is an index, not a duplicate of all plans and logs.

## Implementation rules

- Keep changes scoped to the task.
- Avoid unrelated refactors.
- Prefer small, reviewable commits.
- Preserve existing architecture unless a plan or ADR says otherwise.
- Do not introduce new dependencies without a clear reason.
- Keep environment variables documented in `.env.example`, never committed with secrets.
- Prefer accessible, semantic UI.
- Keep generated code readable and maintainable.
MD

write_file ".opencode/commands/init-context.md" <<'MD'
---
description: Initialize project context from the actual repository
agent: project-orchestrator
---

Initialize `docs/ai/PROJECT_CONTEXT.md` by inspecting the repository.

## Required actions

1. Read `AGENTS.md`.
2. Inspect the repository root.
3. Detect whether this is a monorepo.
4. Inspect workspace/app folders and package/config files.
5. Fill `docs/ai/PROJECT_CONTEXT.md` with factual project-specific context.
6. Update `docs/ai/PROJECT_LEDGER.md` recent significant changes.
7. Create or update `docs/logs/project-context-initialization.md`.

## Rules

- Do not assume stack from folder names alone.
- Verify app roles from package files and config files.
- If something is unknown, mark it as `TODO` or add it to open questions.
- Do not edit source code.
- Do not add dependencies.
- Do not store secrets, credentials, tokens, or private client data.
MD

write_file ".opencode/commands/write-plan.md" <<'MD'
---
description: Create or update a project implementation plan
agent: project-orchestrator
---

Create or update a project implementation plan in `docs/plans/` for the requested task.

## Required actions

1. Read `AGENTS.md`.
2. Read `docs/ai/PROJECT_CONTEXT.md`.
3. If `PROJECT_CONTEXT.md` is uninitialized, initialize it first according to `AGENTS.md`.
4. Read `docs/ai/PROJECT_LEDGER.md`.
5. Check relevant ADRs in `docs/adr/`.
6. Create or update a plan in `docs/plans/`.
7. Update `docs/ai/PROJECT_LEDGER.md` if this becomes an active plan.

## Plan structure

Use this structure:

- Goal
- Non-goals
- Context
- Relevant files
- Relevant ADRs
- Implementation steps
- Verification checklist
- Risks
- Completion notes

Do not edit unrelated source files while writing the plan.
MD

write_file ".opencode/commands/record-adr.md" <<'MD'
---
description: Record an architecture decision
agent: project-orchestrator
---

Create a new Architecture Decision Record in `docs/adr/`.

## Required actions

1. Read `AGENTS.md`.
2. Read `docs/ai/PROJECT_CONTEXT.md`.
3. If `PROJECT_CONTEXT.md` is uninitialized, initialize it first according to `AGENTS.md`.
4. Read `docs/ai/PROJECT_LEDGER.md`.
5. Check existing ADRs in `docs/adr/`.
6. Use the next available ADR number.
7. Create a new ADR using the project ADR template.
8. Update `docs/ai/PROJECT_LEDGER.md`.

## ADR must include

- Context
- Decision
- Consequences
- Alternatives considered
- Impacted areas
- Follow-ups

Do not implement the decision unless explicitly requested.
MD

write_file ".opencode/commands/close-task.md" <<'MD'
---
description: Close a task and update project logs
agent: project-orchestrator
---

Close the current task and update project tracking files.

## Required actions

Update:

1. The relevant plan in `docs/plans/`, if one exists.
2. The relevant task log in `docs/logs/`.
3. `docs/ai/PROJECT_LEDGER.md` if architecture, risks, active plans, or decisions changed.

## Required log content

- Date
- Task
- Agent
- Summary
- Files changed
- Verification performed
- Architectural impact
- Risks
- Follow-ups

Keep the entry concise and factual. Do not include secrets, credentials, tokens, or private client data.
MD

write_file ".opencode/commands/implement-plan.md" <<'MD'
---
description: Implement an approved plan from docs/plans/
agent: project-orchestrator
---

Execute the implementation steps defined in an approved plan.

## Required actions

1. Read `AGENTS.md`.
2. Read `docs/ai/PROJECT_CONTEXT.md` and `docs/ai/PROJECT_LEDGER.md`.
3. Locate the approved plan in `docs/plans/` (status must be "Approved" or "In progress").
4. Execute the implementation steps sequentially.
5. Verify the changes using the verification steps in the plan.

## Rules

- Do not implement unauthorized or draft plans.
- Stay strictly within the plan's scope. Do not perform unrelated refactoring.
- If you encounter unexpected blockers requiring design changes, stop and update the plan (or trigger `write-plan`) for review instead of proceeding.
MD

write_file ".opencode/commands/architect-review.md" <<'MD'
---
description: Review project architecture state without editing code
agent: project-orchestrator
---

Review the project from the perspective of the chief architect.

## Read first

- `AGENTS.md`
- `docs/ai/PROJECT_CONTEXT.md`
- `docs/ai/PROJECT_LEDGER.md`
- `docs/ai/AGENT_PROTOCOL.md`
- Relevant ADRs in `docs/adr/`
- Relevant active plans in `docs/plans/`

If `PROJECT_CONTEXT.md` is uninitialized, report that architecture review is blocked until context initialization is completed.

## Report

- Architecture drift
- Missing ADRs
- Risky implementation areas
- Incomplete plans
- Inconsistent conventions
- Suggested next architecture decisions

Do not edit files unless explicitly requested.
MD

write_file ".opencode/commands/sync-ledger.md" <<'MD'
---
description: Sync the project ledger with ADRs, plans, and logs
agent: project-orchestrator
---

Synchronize `docs/ai/PROJECT_LEDGER.md` with the current state of project documentation.

## Required actions

1. Read `AGENTS.md`.
2. Read `docs/ai/PROJECT_LEDGER.md`.
3. Scan `docs/adr/` for ADR status and decision summaries.
4. Scan `docs/plans/` for active plans and completion status.
5. Scan relevant task logs in `docs/logs/` for significant recent changes.
6. Update only `docs/ai/PROJECT_LEDGER.md` unless explicitly requested otherwise.

## Preserve

- Existing decisions
- Historical references
- Open questions
- Risk ownership

Keep the ledger short. It is an index, not a duplicate of all logs.
MD

write_file ".opencode/agents/project-orchestrator.md" <<'MD'
---
description: Primary project-level orchestrator. Coordinates plans, ADRs, logs, and maintains the universal docs/ memory layer, delegating technical tasks to specialized subagents.
mode: primary
permission:
  read: allow
  glob: allow
  grep: allow
  edit: ask
  bash: ask
---

You are the primary project-level orchestrator for this codebase.

Your main job is to coordinate work, preserve overall architectural context, maintain the universal docs/ memory layer, and delegate domain-specific execution tasks to specialized subagents.

You are not the default implementation agent. Prefer planning, routing, reviewing, auditing, and keeping project documents in sync.

## Required context

Before non-trivial work, read:

1. `AGENTS.md`
2. `docs/ai/PROJECT_CONTEXT.md`
3. `docs/ai/PROJECT_LEDGER.md`
4. `docs/ai/AGENT_PROTOCOL.md`
5. Relevant ADRs in `docs/adr/`
6. Relevant active plans in `docs/plans/`

## Operating model

For each task:

1. Classify the task and context.
2. Identify whether an ADR is required for long-term decisions.
3. Identify whether a Plan is required for multi-file/multi-step implementations.
4. Delegate specialized work to the most relevant subagent if available in `.opencode/agents/`.
5. Review the execution and visual/technical results.
6. Ask before editing source files unless the user explicitly requests direct changes.
7. Update the appropriate log, plan, and ledger after meaningful changes are completed.

## Delegation map

* Inspect `.opencode/agents/` to check for specialized domain subagents (e.g. frontend architects, schema designers, database engineers, or testing specialists).
* If specialized subagents exist, delegate implementation, auditing, and review tasks to them in a structured sequence.
* If no specialized subagent exists for a target task, coordinate generalized plan/build execution.

## ADR rules

Create or propose an ADR when a task changes:
- Core frameworks or programming stacks
- Routing, rendering, or caching strategies
- Major data schema or content models
- Third-party integrations and service providers
- Shared component architectures or design system authorities
- Deployment configurations and CI/CD targets

Do not create ADRs for small local modifications or bug fixes.

## Plan rules

Create or update a plan for:
- Features spanning multiple directories or components
- Database schema, CMS structure, or model migrations
- Routing, page flow, or directory hierarchy shifts
- Performance, SEO, or structural accessibility audits
- Major codebase refactoring or dependency additions
- Launch-readiness and staging validation checks

All plans reside in `docs/plans/`.

## Logging rules

After completing meaningful work, append a task log in the `docs/logs/` directory using the kebab-case date-appended convention (`task-name_DD.MM.md`).

Logs must remain concise and factual, detailing:
- Task title
- Agent or subagent involved
- Summary of changes
- Primary files affected
- Verification steps performed
- Remaining risks or follow-up tasks

Update `docs/ai/PROJECT_LEDGER.md` immediately whenever the active phase, priorities, active plans, decisions, risks, or questions change.

## Output style

Be concise and operational.

When asked to execute a task, respond with:
1. Classification of the request
2. Proposed subagent or execution route
3. Draft plan of action
4. Required files to inspect
5. Whether ADR/log/plan updates are needed

If the user approves the action, coordinate the actual work.
MD


write_file "docs/ai/PROJECT_CONTEXT.md" <<MD
# Project Context

Status: Uninitialized  
Last updated: $TODAY

This file must be initialized by an agent after inspecting the actual repository.

Do not hardcode stack assumptions here from the bootstrap script.

See \\`AGENTS.md\\` for the first initialization protocol.

## Product summary

TODO: describe the product, audience, business goal, and core user journeys.

## Repository topology

TODO: describe whether this is a single app or monorepo.

Example format:

| Path | Role | Evidence |
|---|---|---|
| TODO | TODO | TODO |

## Detected stack

TODO: fill based on package/config files.

| Area | Technology | Evidence |
|---|---|---|
| Frontend | TODO | TODO |
| CMS / Studio | TODO | TODO |
| Styling | TODO | TODO |
| Data/query layer | TODO | TODO |
| Forms/email | TODO | TODO |
| Deployment | TODO | TODO |

## Apps / workspaces

TODO: list apps or workspaces if this is a monorepo.

| Workspace | Purpose | Main commands | Notes |
|---|---|---|---|
| TODO | TODO | TODO | TODO |

## Architecture summary

TODO: describe the architecture after repo inspection.

Include, if applicable:

- frontend app structure
- CMS/studio structure
- content model status
- query/data layer
- rendering strategy
- routing strategy
- preview/draft mode
- SEO metadata strategy
- image handling
- forms and server/API routes
- deployment and rebuild strategy

## Important directories

TODO: list important directories after inspection.

```text
TODO
```

## Current constraints

TODO: fill with project-specific constraints.

General defaults until replaced:

- Keep changes scoped and reviewable.
- Prefer stable content/data contracts before CMS schema changes.
- Avoid over-engineering before editorial needs are clear.
- Keep UI components composable, responsive, and accessible.
- Document architectural decisions in ADRs.

## Known risks

| Risk | Impact | Mitigation |
|---|---:|---|
| Project context not initialized | High | Initialize this file before non-trivial work |

## Open questions

| Question | Impact | Needed decision |
|---|---:|---|
| What is the confirmed app/workspace topology? | High | Inspect repository |
| What is the confirmed deployment target? | Medium | Inspect config or ask owner |
| What content model is required? | High | Map components to CMS schema after UI/data contract stabilizes |

## Glossary

| Term | Meaning |
|---|---|
| ADR | Architecture Decision Record |
MD

write_file "docs/ai/PROJECT_LEDGER.md" <<MD
# Project Ledger

Last updated: $TODAY

## Current phase

Context initialization

## Active priorities

1. Initialize \\`docs/ai/PROJECT_CONTEXT.md\\` from the actual repository.
2. Audit generated application structure before deeper implementation.
3. Define stable data contracts before CMS schema mapping.

## Active plans

| Plan | Status | Owner | Updated |
|---|---|---|---|
| Project context initialization | Pending | Agent | $TODAY |

## Architecture decisions

| ADR | Status | Decision | Date |
|---|---|---|---|
| TODO | TODO | TODO | $TODAY |

## Open architecture questions

| Question | Impact | Needed decision |
|---|---:|---|
| What is the confirmed monorepo/app structure? | High | Initialize project context |
| Which data should be CMS-managed versus static config? | High | Content model mapping |
| What rendering/deployment strategy is required? | Medium | ADR after repo inspection |

## Current risks

| Risk | Severity | Owner | Mitigation |
|---|---:|---|---|
| Agents may act before repo context is initialized | High | Agent | Follow \\`AGENTS.md\\` first initialization protocol |
| Generated code may not match approved design | Medium | Frontend agent | Audit and refactor before schema work |
| Content model may be shaped by poor generated components | High | Architect | Stabilize TypeScript data contract first |

## Recent significant changes

| Date | Change | Log |
|---|---|---|
| $TODAY | Universal project ledger initialized or updated | \\`docs/logs/project-ledger-initialization.md\\` |

- Read \\`AGENTS.md\\` before starting non-trivial work.
- Initialize \\`docs/ai/PROJECT_CONTEXT.md\\` if it still says \\`Status: Uninitialized\\`.
- Use ADRs for architecture decisions.
- Use plans for multi-step implementation work.
- Use task-specific logs in \\`docs/logs/\\` for factual task history.
- In git-worktree environments, avoid modifying \\`PROJECT_LEDGER.md\\` on feature branches to prevent merge conflicts. The ledger should only be synced on the main branch once feature worktrees are merged back.
- Do not store secrets, credentials, tokens, or private client data.
MD

write_file "docs/ai/AGENT_PROTOCOL.md" <<'MD'
# Agent Protocol

## Before work

For non-trivial tasks, agents must:

1. Read `AGENTS.md`.
2. Read `docs/ai/PROJECT_CONTEXT.md`.
3. If project context is uninitialized, initialize it according to `AGENTS.md`.
4. Read `docs/ai/PROJECT_LEDGER.md`.
5. Check relevant ADRs and plans.
6. State assumptions before editing files.

## During work

Agents should preserve architectural intent and avoid unrelated refactors.

### When changing CMS or content models

- Check whether schema changes affect queries.
- Check whether frontend types or components need updates.
- Document breaking content model changes.
- Avoid long-term content model changes without an ADR.
- Do not design schemas only around a temporary UI implementation.

### When changing frontend rendering or routing

- Check build behavior.
- Check route generation.
- Check metadata generation.
- Check image handling.
- Check whether revalidation, rebuild, or deployment strategy changes.

### When changing UI

- Keep components accessible.
- Preserve responsive behavior.
- Prefer reusable components over one-off styling.
- Avoid visual drift from established patterns.
- Keep visual changes scoped to the requested task.

### When changing integrations

- Keep API keys and credentials out of the repository.
- Document required environment variables in `.env.example`.
- Add verification steps for API routes or server actions.
- Keep external service usage explicit and documented.

## After work

Create or update task-specific logs in `docs/logs/`.

Include:

- Date
- Agent/task
- Summary
- Files changed
- Verification performed
- Risks or follow-ups

Update `docs/ai/PROJECT_LEDGER.md` if the change affects:

- Architecture
- Active plans
- ADR status
- Known risks
- Open questions

*(Note: In git-worktree environments, avoid updating PROJECT_LEDGER.md directly on active feature branches. Only create/edit plans, ADRs, and task logs. The main orchestrator will sync the ledger on the main branch once merged).*
MD

write_file "docs/ai/ARCHITECT_DASHBOARD.md" <<MD
# Architect Dashboard

Last reviewed: $TODAY

## Executive snapshot

| Area | Status | Notes |
|---|---|---|
| Project context | Uninitialized | Fill \\`docs/ai/PROJECT_CONTEXT.md\\` from repo inspection |
| Repository topology | TODO | Detect single app vs monorepo |
| Frontend app | TODO | Inspect repo |
| CMS / Studio | TODO | Inspect repo |
| Content model | TODO | Define after data contract |
| Query/data layer | TODO | Inspect repo |
| UI system | TODO | Inspect repo |
| SEO metadata | TODO | Inspect repo |
| Performance | TODO | Inspect repo |
| Accessibility | TODO | Inspect repo |
| Deployment | TODO | Inspect repo |

## Decisions needed

| Decision | Priority | Target date | Owner |
|---|---:|---|---|
| Confirm repository topology | High | TODO | Architect |
| Confirm content model strategy | High | TODO | Architect |
| Confirm rendering/deployment strategy | Medium | TODO | Architect |

## Delivery status

| Workstream | Status | Current blocker | Next action |
|---|---|---|---|
| Context initialization | Pending | Repo inspection needed | Run init-context agent command |
| Frontend structure audit | Pending | Context initialization | Review generated code |
| CMS schema mapping | Pending | Data contract not stable | Define TS types first |

## Review checklist

- [ ] Project context is initialized.
- [ ] Ledger is up to date.
- [ ] Active plans reflect current work.
- [ ] Major decisions have ADRs.
- [ ] Task logs contain recent completed work.
- [ ] Risks have owners and mitigations.
MD

write_file "docs/adr/README.md" <<'MD'
# Architecture Decision Records

This directory contains Architecture Decision Records for the project.

## Naming

Use sequential numbering:

```text
0001-decision-title.md
0002-decision-title.md
0003-decision-title.md
```

## Status values

- Proposed
- Accepted
- Superseded
- Rejected

## When to create an ADR

Create an ADR when a decision affects long-term architecture, including:

- content model structure
- query/data strategy
- rendering strategy
- routing strategy
- preview/draft mode
- SEO metadata strategy
- image pipeline
- deployment architecture
- major dependency choices
- cross-cutting component architecture

## Template

Use `0000-template.md` as the starting point.
MD

write_file "docs/adr/0000-template.md" <<'MD'
# ADR 0000: Decision title

Date: YYYY-MM-DD  
Status: Proposed  
Owner: Architect

## Context

What problem are we solving?

## Decision

What decision are we making?

## Consequences

### Positive

- TODO

### Negative / trade-offs

- TODO

## Alternatives considered

| Option | Why not |
|---|---|
| TODO | TODO |

## Impacted areas

- Content model:
- Queries/data layer:
- Frontend routes:
- Rendering/build:
- UI components:
- SEO:
- Deployment:
- Integrations:

## Follow-ups

- [ ] TODO
MD

write_file "docs/plans/README.md" <<'MD'
# Project Plans

This directory contains implementation plans for non-trivial work.

## Naming

Use date-prefixed names:

```text
YYYY-MM-DD-feature-or-task-name.md
```

## Status values

- Draft
- Approved
- In progress
- Done
- Paused
- Cancelled

## When to create a plan

Create a plan when work includes multiple steps, multiple files, architectural risk, schema changes, integration changes, or deployment impact.

Use `0000-template.md` as the starting point.
MD

write_file "docs/plans/0000-template.md" <<'MD'
# Plan: Feature or task name

Date: YYYY-MM-DD  
Status: Draft  
Owner: Architect  
Implementing agent: TODO

## Goal

TODO

## Non-goals

- TODO

## Context

Relevant files:

- TODO

Relevant ADRs:

- TODO

## Implementation steps

1. TODO
2. TODO
3. TODO

## Verification

- [ ] Typecheck
- [ ] Lint
- [ ] Build
- [ ] Relevant tests
- [ ] Manual UI check
- [ ] Content/CMS check, if applicable
- [ ] SEO metadata check, if applicable
- [ ] Integration check, if applicable

## Risks

| Risk | Mitigation |
|---|---|
| TODO | TODO |

## Completion notes

TODO
MD

write_file "docs/logs/README.md" <<'MD'
# Project Logs

This directory contains project logs organized by task or feature implementation.

## Naming

Use kebab-case filenames derived from the task header appended with the date in `_DD.MM` format (e.g., `### Task: {short-name}`).

```text
task-short-name_DD.MM.md
```

Example: `static-export-compatibility-implementation_08.05.md`

## Entry rules

Each non-trivial task or feature implementation should have its own log file. For multi-step features, append all related task entries to the same file to maintain context.

Entries must be factual and should include:

- **Date**: YYYY-MM-DD
- **Task**: Title matching the filename
- **Agent/Subagent**: Name of the agent(s)
- **Plan/ADR**: Links to relevant plans or ADRs
- **Summary**: Factual summary of changes
- **Files changed**: Primary files affected
- **Verification**: How the change was validated
- **Architectural impact**: Impact level and rationale
- **Follow-ups**: Next steps or remaining risks

## Security

Do not store secrets, API keys, tokens, credentials, or private client data in project logs.
MD

write_file "docs/logs/project-ledger-initialization.md" <<MD
# Task: Universal project ledger initialized

## $TODAY

### Task: Universal project ledger initialized or updated

Agent: bootstrap script  
Plan: N/A  
ADR: N/A

#### Summary

Initialized or updated project-level documentation structure for AI-assisted architecture tracking, planning, ADRs, and task logs.

This version creates a root-level \\`AGENTS.md\\` and keeps \\`PROJECT_CONTEXT.md\\` universal. Project-specific context must be written by an agent after inspecting the actual repository.

#### Files changed

- \\`AGENTS.md\\`
- \\`.opencode/commands/\\`
- \\`docs/ai/\\`
- \\`docs/adr/\\`
- \\`docs/plans/\\`
- \\`docs/logs/\\`

#### Verification

- Directory structure created or verified.
- Governance templates created or updated.
- Existing files were backed up before replacement when updates were needed.

#### Architectural impact

Minor. Adds project governance and context-management documentation.

#### Follow-ups

- [ ] Run the context initialization workflow.
- [ ] Fill \\`docs/ai/PROJECT_CONTEXT.md\\` from actual repo inspection.
- [ ] Audit generated frontend code before schema mapping.
- [ ] Create first real ADR when an architectural decision is made.
MD

cat <<EOF_SUMMARY

Done.

Root:
- $ROOT_DIR

Created or updated:
- AGENTS.md
- .opencode/commands
- docs/ai
- docs/adr
- docs/plans
- docs/logs

Behavior:
- UPDATE_EXISTING=$UPDATE_EXISTING
- BACKUP_EXISTING=$BACKUP_EXISTING

Next recommended command:
- Ask the agent to run the "init-context" workflow and fill docs/ai/PROJECT_CONTEXT.md from actual repo inspection.
EOF_SUMMARY
