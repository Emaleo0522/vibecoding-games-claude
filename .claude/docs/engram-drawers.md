# Engram Drawer Map — Cross-Agent Access Control

This document defines which Engram drawers exist, who reads them, and who writes them.
This prevents conflicts and ensures agents only access what they need.

## Naming Convention

All drawers use the pattern: `{project}/{drawer-name}`

Examples:
- `my-game/state` — DAG State (orchestrator only)
- `my-game/gdd-combat` — Combat system GDD
- `my-game/discovery-physics-gotcha` — A discovered gotcha about physics

## Critical Drawers (must exist or task fails)

| Drawer | Written by | Read by | Content |
|--------|-----------|---------|---------|
| `{project}/state` | orchestrator | orchestrator | DAG State YAML — phase, tasks, counters |
| `{project}/vision` | creative-director | game-designer, all leads | Pillars, fantasy, MDA aesthetics |
| `{project}/architecture` | technical-director | lead-programmer, all programmers | Architecture doc, ADR summaries |
| `{project}/gdd-{system}` | game-designer | programmers (per system) | System GDD |

## Important Drawers (orchestrator re-delegates if missing)

| Drawer | Written by | Read by | Content |
|--------|-----------|---------|---------|
| `{project}/tasks` | producer | orchestrator, all leads | Task list with stories and assignments |
| `{project}/art-bible` | art-director | technical-artist, asset producers | Visual identity spec |
| `{project}/control-manifest` | lead-programmer | all programmers | Flat rules sheet from ADRs |
| `{project}/ux-{screen}` | ux-designer | ui-programmer | UX spec per screen |
| `{project}/sprint-{N}` | producer | all agents (current sprint) | Sprint plan with stories |

## Optional Drawers (defaults used if missing)

| Drawer | Written by | Read by | Content |
|--------|-----------|---------|---------|
| `{project}/branding` | art-director | — | Brand guidelines |
| `{project}/discovery-{slug}` | any agent | anyone via search | Non-obvious discoveries |
| `{project}/qa-{N}` | evidence-collector | orchestrator | QA results per task |
| `{project}/code-review-{N}` | lead-programmer | orchestrator | Code review results |

## Task-Level Drawers

| Drawer | Written by | Read by | Content |
|--------|-----------|---------|---------|
| `{project}/task-{N}` | implementing agent | evidence-collector | Task result + files changed |
| `{project}/qa-{N}` | evidence-collector | orchestrator | PASS/FAIL + evidence |

## Publication Drawers

| Drawer | Written by | Read by |
|--------|-----------|---------|
| `{project}/deploy-url` | deployer | orchestrator |
| `{project}/git-commit` | release-manager | orchestrator |

## Rules

1. **Orchestrator is the only writer of `{project}/state`** — no other agent touches it
2. **Agents write ONLY their designated drawers** — no cross-writing
3. **Read access is scoped** — agents only read drawers listed in their row
4. **topic_key is MANDATORY** on every write — prevents duplicates on retry
5. **2-step reading** — always `mem_search` → `mem_get_observation`, never use preview

## Dual-Write Protocol

These drawers MUST be written to both Engram AND disk:

| Drawer | Disk path |
|--------|-----------|
| `{project}/state` | `{project_dir}/.pipeline/state.yaml` |
| `{project}/vision` | `{project_dir}/.pipeline/vision.md` |
| `{project}/architecture` | `{project_dir}/.pipeline/architecture.md` |

All other drawers: Engram only (disk fallback on Engram failure).

## Disk Fallback

If Engram fails, agents write to `{project_dir}/.pipeline/{drawer}.md`.
On next session, Boot Sequence migrates disk data back to Engram.
