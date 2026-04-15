# Orchestrator Integration Guide

How the new orchestrator works with existing CCGS features.

## Chain-of-Verification (preserved from CCGS)

The `/gate-check` skill's Chain-of-Verification pattern (5 adversarial questions) is preserved.
The orchestrator adds:
- **Context budget**: Gate checks with 4 parallel directors are capped at 15K tokens total
- **Retry limit**: Max 2 phase gate retries before escalating to user
- **Auto-invocation**: The orchestrator runs `/gate-check` automatically at phase transitions (user doesn't need to remember)

## Review Modes (preserved from CCGS, enhanced)

Three modes still work: `full`, `lean`, `solo`.

**Enhancement — Solo mode warning**:
When solo mode is active, the orchestrator displays a warning at the start of each phase:
```
⚠️ SOLO MODE: All director gates are SKIPPED. No quality reviews will run.
This means design inconsistencies, architectural issues, and scope creep
won't be caught automatically. Use for game jams and prototypes only.
```

**Enhancement — Orchestrator respects review mode**:
- `full`: Orchestrator triggers gates at every workflow step + phase transitions
- `lean`: Orchestrator only triggers gates at phase transitions (default)
- `solo`: Orchestrator skips all gates, max speed

## Entity Registry (preserved from CCGS, backed by Engram)

The `design/registry/entities.yaml` file remains the source of truth for cross-GDD facts.

**Enhancement — Engram backup**:
- Entity registry is dual-written to Engram drawer `{project}/entity-registry`
- On load, orchestrator checks if entities.yaml and Engram are in sync
- `/consistency-check` now also validates Engram copy matches disk copy

## Worktree Isolation (preserved from CCGS)

The `prototyper` agent still uses `isolation: worktree` for throwaway prototypes.

**Enhancement — Orchestrator awareness**:
- Orchestrator tracks active worktrees in DAG State
- On session recovery, checks for orphaned worktrees and offers cleanup
- Prototype results are summarized in the Return Envelope, not read from worktree

## Status Line (preserved from CCGS, enhanced)

The `.claude/statusline.sh` continues to show context %, model, and stage.

**Enhancement — Orchestrator adds**:
- Current phase name from DAG State
- Task progress (e.g., "Task 5/12")
- Review mode indicator (F/L/S for full/lean/solo)

## Director Gates (preserved from CCGS)

All gate definitions in `director-gates.md` are preserved exactly as-is.
The orchestrator uses them by reference — never inlines gate prompts.

**Enhancement — Orchestrator orchestrates gates**:
Instead of skills individually spawning directors, the orchestrator handles gate invocation:
1. Reads gate definition from `director-gates.md`
2. Spawns appropriate director agent(s)
3. Processes verdicts (APPROVE/CONCERNS/REJECT)
4. Routes CONCERNS through retry architecture
5. Routes REJECT to user escalation

## Skill Testing Framework (preserved from CCGS)

The `CCGS Skill Testing Framework/` directory is preserved for meta-QA.

**Enhancement — Orchestrator can run meta-QA**:
- `/skill-test` works as before
- After major system changes, orchestrator suggests running skill tests

## What Changed vs Original CCGS

| Feature | Original CCGS | Enhanced |
|---------|--------------|----------|
| Pipeline coordination | User runs skills manually | Orchestrator decides and delegates |
| Memory | Files only (active.md) | Engram + disk dual-write |
| QA | Manual verification | evidence-collector agent |
| Retry on failure | User chooses | Auto-retry (max 3) then user |
| Cost tracking | None | cost-tracker hook |
| Deployment | Manual | /deploy skill + deployer agent |
| Protocol duplication | ~40 lines × 49 agents | 1 shared agent-protocol.md |
| Pre-compact | Dump to stdout | Trigger file + disk snapshot + Engram |
| Context suggestions | None | suggest-compact every ~50 tools |
