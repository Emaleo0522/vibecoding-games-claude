# Vibecoding Games Claude — Orchestrated Game Studio

Indie game development managed through 51 coordinated Claude Code subagents
with a central orchestrator, persistent memory (Engram), automated QA, and anti-death-path architecture.

## Two Modes of Work

| Mode | When to use | How to activate |
|------|------------|----------------|
| **Manual** | Individual skills, quick fixes, exploration | Run any `/skill` directly |
| **Orchestrator** | Full pipeline from concept to release | `/orchestrate my-game` or say "activate pipeline" |

When orchestrator mode is active, it follows the behavior in `agents/orchestrator.md` — 7-phase pipeline, automatic delegation, persistent state tracking, auto-retry on failures.

### Orchestrator Golden Rule
The orchestrator **NEVER** does real work (no reading code, no writing code, no analysis). It only coordinates. Every inline token is wasted context.

## Technology Stack

- **Engine**: [CHOOSE: Godot 4 / Unity / Unreal Engine 5]
- **Language**: [CHOOSE: GDScript / C# / C++ / Blueprint]
- **Version Control**: Git with trunk-based development
- **Build System**: [SPECIFY after choosing engine]
- **Asset Pipeline**: [SPECIFY after choosing engine]

> **Note**: Engine-specialist agents exist for Godot, Unity, and Unreal with
> dedicated sub-specialists. Use the set matching your engine.

## Project Structure

@.claude/docs/directory-structure.md

## Engine Version Reference

@docs/engine-reference/godot/VERSION.md

## Technical Preferences

@.claude/docs/technical-preferences.md

## Coordination Rules

@.claude/docs/coordination-rules.md

## Collaboration Protocol

**User-driven collaboration, not autonomous execution.**
Every task follows: **Question -> Options -> Decision -> Draft -> Approval**

- Agents MUST ask "May I write this to [filepath]?" before using Write/Edit tools
- Agents MUST show drafts or summaries before requesting approval
- Multi-file changes require explicit approval for the full changeset
- No commits without user instruction

See `docs/COLLABORATIVE-DESIGN-PRINCIPLE.md` for full protocol and examples.

> **First session?** If the project has no engine configured and no game concept,
> run `/start` to begin the guided onboarding flow.

## Coding Standards

@.claude/docs/coding-standards.md

## Context Management

@.claude/docs/context-management.md
