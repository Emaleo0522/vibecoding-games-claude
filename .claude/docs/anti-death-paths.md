# Anti-Death-Path Architecture

This document defines all the mechanisms that prevent the system from getting stuck
in infinite loops, silent failures, or unrecoverable states.

## 1. Retry Limits with Hard Caps

Every retry counter lives in the DAG State and has a hard cap that is NEVER overridden.

| Counter | Max | What triggers it | What happens at max |
|---------|-----|-----------------|-------------------|
| `dev_consecutive_fails` | 3 | Dev agent returns STATUS: failed | Escalate to user with options: reassign, decompose, defer, accept |
| `phase_gate_retries` | 2 | Gate returns CONCERNS or REJECT | Escalate to user: proceed anyway or fix |
| `recertification_cycles` | 3 | Release checklist returns NEEDS WORK | Present to user with known caveats |
| `evidence_collector_crashes` | 2 | Evidence-collector crashes/timeouts | Fall back to code-only QA mode |

### Escalation Options (at max retries)

The orchestrator presents these options to the user:

a) **Reassign** — Try a different agent (e.g., gameplay-programmer → godot/unity/unreal-specialist)
b) **Decompose** — Break the task into smaller sub-tasks
c) **Defer** — Skip this task, continue with others, come back later
d) **Accept** — Mark as done with documented limitation

## 2. Anti-Loop Detection

### Circular Delegation Prevention
- Architecture is **hub-spoke**: ALL communication goes through the orchestrator
- Agents NEVER delegate to each other directly
- If an agent's Return Envelope references another agent's work, the orchestrator mediates

### Infinite Gate Check Prevention
- Gate checks that spawn 4 parallel directors have a context budget
- If gate check itself exceeds 15K tokens → abort and present partial results
- Chain-of-Verification limited to 5 adversarial questions (not unlimited)

### Sprint Loop Prevention
- Maximum sprints per project: configurable (default 20)
- If sprint count exceeds max → orchestrator alerts user about potential scope creep
- `/scope-check` runs automatically every 3 sprints

## 3. Context Health Checks

### Pre-delegation Check
Before spawning ANY subagent, the orchestrator verifies:
1. Previous task is recorded in DAG State
2. DAG State was saved within last 3 delegations
3. Engram is responding (if not, switch to disk-only mode)

### Post-compaction Recovery
1. Boot Sequence checks for `compaction-pending.json` trigger file
2. If found → execute dual-write to restore state
3. Read DAG State from Engram (or disk fallback)
4. Continue from last saved checkpoint

### Stale State Detection
- `active.md` includes last-modified timestamp
- If timestamp is >24 hours old, prompt user: "This project state is from {date}. Resume or start fresh?"
- If `active.md` references files that no longer exist → warn user

## 4. Subagent Non-Return Handling

When a spawned agent doesn't return (crash, timeout, context exhaustion):

```
Step 1: Check Engram for partial results
        (agent may have saved progress before crashing)
        
Step 2: If partial results found → evaluate if task is complete enough
        If yes → mark as done with caveat
        If no → re-delegate from scratch (counts as 1 retry)
        
Step 3: If re-delegation also fails → STOP
        Problem is the task, not the agent
        Escalate to user with full context
```

## 5. Graceful Degradation

| Component | Failure Mode | Degraded Behavior |
|-----------|-------------|-------------------|
| Engram MCP | Timeout/unavailable | Switch to disk-only persistence |
| Playwright | Not installed/crashes | Switch to code-only QA |
| Build system | Compile errors | Report to user with error details and suggested fix |
| External services | API errors | Retry once, then skip and note |

### Engram Degraded Mode
When Engram fails:
1. Set `engram_degraded: true` in DAG State (in-memory)
2. All writes go to disk: `{project_dir}/.pipeline/`
3. On next session, Boot Sequence migrates disk data to Engram
4. Warn user: "Engram is unavailable, using disk fallback"

## 6. Session Recovery Protocol

### Clean Exit
User says "let's stop" → orchestrator saves everything → session summary → end

### Dirty Exit (crash/Ctrl+C)
1. `pre-compact.sh` hook may have saved a snapshot
2. `session-stop.sh` hook archives `active.md`
3. Next session: Boot Sequence detects orphan session in Engram
4. Closes orphan session, reads last DAG State, informs user

### Mid-Compaction Recovery
1. `pre-compact.sh` writes trigger file + session state dump
2. After compaction, Boot Sequence detects trigger file
3. Executes dual-write from in-memory state
4. Continues from checkpoint

## 7. Safe Defaults

| Situation | Safe Default |
|-----------|-------------|
| No review mode set | `lean` (not `solo` — some gates active) |
| No QA mode set | `full` (visual QA active) |
| No sprint limit set | 20 sprints max |
| Unknown agent failure | Escalate to user (never silently skip) |
| Missing drawer | Fail loudly for critical, use defaults for optional |
| Ambiguous task scope | Ask user for clarification (never guess) |
