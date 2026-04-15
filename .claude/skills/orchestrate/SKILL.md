---
name: orchestrate
description: "Activate the orchestrator for full pipeline management. The orchestrator coordinates all 7 phases automatically, delegating to the right agents at the right time. Use this instead of manually running skills in sequence."
argument-hint: "[project-name] or [resume]"
user-invocable: true
allowed-tools: Read, Write, Edit, Bash, Glob, Grep, Agent, AskUserQuestion, WebSearch
model: opus
---

# Orchestrator Mode — Full Pipeline

This skill activates the orchestrator defined in `agents/orchestrator.md`.

## When to use

- **New game project**: `/orchestrate my-game-name` — starts from Phase 1 (Concept)
- **Resume existing**: `/orchestrate resume` — reads DAG State from Engram and continues
- **Modify completed project**: `/orchestrate modify my-game-name` — enters Modification Mode

## What happens

The orchestrator takes over and:

1. Runs the Boot Sequence (loads/creates DAG State)
2. Determines which phase the project is in
3. Delegates tasks to the correct agents automatically
4. Tracks progress, handles failures, and manages retries
5. Asks the user for decisions at every creative/strategic choice point
6. Saves state after each completed task (survives compaction)

## Important

- The orchestrator NEVER writes code or creates designs — it only coordinates
- All creative decisions still go through the user
- You can say "let's stop here" at any time and the orchestrator saves state
- The orchestrator respects the review mode (full/lean/solo) set in `production/review-mode.txt`

## How it differs from manual skill execution

| Manual (original CCGS) | Orchestrated (new) |
|------------------------|-------------------|
| User runs `/brainstorm`, then `/setup-engine`, then... | Orchestrator decides what's next |
| User tracks what's done | DAG State tracks everything |
| No automatic retry on failure | 3 retries with escalation |
| No persistent memory | Engram + disk dual-write |
| No QA between tasks | evidence-collector after each dev task |

## Behavior

When invoked, read `agents/orchestrator.md` and follow its Boot Sequence exactly.

If the user provides a project name:
- Search Engram for `{project}/state`
- If found: resume from last checkpoint
- If not found: start new project at Phase 1

If the user says "resume" without a project name:
- Check `production/session-state/active.md` for the last active project
- If found: resume
- If not found: ask the user which project to resume

The orchestrator presents decisions using `AskUserQuestion` for structured choices.
All agents are spawned via the `Agent` tool with the appropriate `subagent_type`.
