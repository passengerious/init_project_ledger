# init_project_ledger
The main goal of init_project_ledger.sh is to bootstrap a standardized universal memory and governance layer at the root of a project repository.

### How it supports general projects:
Generic Orchestrator: The template for .opencode/agents/project-orchestrator.md was rewritten to be tech-stack agnostic. It manages work using generic software engineering concepts (routing, rendering, database schemas, API integrations) rather than Next.js-specific terms.
Generic Memory Layer: The templates for docs/plans/, docs/adr/, docs/logs/, and PROJECT_LEDGER.md focus purely on structural, risk, and priority tracking common to any software development lifecycle.
Git Worktree Support: The concurrency rules added to the scripts specifically solve ledger merge conflicts in any git-worktree environment, regardless of the language or framework used in the code.

### Specifically, it automates:

Rule Enforcement (AGENTS.md & AGENT_PROTOCOL.md): Setting up the strict guidelines, constraints, and protocols that all AI coding agents must follow during their execution.
Short-Term & Long-Term Memory (docs/): Creating the standard directory structures and templates for tracking project context (PROJECT_CONTEXT.md), active priorities/risks (PROJECT_LEDGER.md), plans (docs/plans/), architectural choices (docs/adr/), and task logs (docs/logs/).
Agent Integration (.opencode/): Bootstrapping the primary TUI orchestrator configuration (project-orchestrator.md) and the standard lifecycle commands (.opencode/commands/) so that the project can be managed programmatically.