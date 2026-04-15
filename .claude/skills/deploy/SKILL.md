---
name: deploy
description: "Deploy the game build to a distribution platform (itch.io, Steam, web). Requires release checklist to have passed."
argument-hint: "[platform] (e.g., itch.io, steam, web)"
user-invocable: true
allowed-tools: Read, Bash, Write, Agent, AskUserQuestion
model: sonnet
---

# Deploy Skill

Deploys the game build to the specified platform.

## Pre-requisites

1. Release checklist must have passed (`/release-checklist`)
2. Build must exist (engine-specific export completed)
3. Deployment credentials must be configured

## Behavior

1. **Check release readiness**:
   - Read `production/session-state/active.md` for current stage
   - Verify release checklist has been completed
   - If not ready, inform user and suggest `/release-checklist` first

2. **Determine platform**:
   - If argument provided, use it
   - If not, use `AskUserQuestion` to ask:
     - itch.io (web/desktop)
     - Steam
     - Web (Vercel/Netlify)
     - Custom server

3. **Delegate to deployer agent**:
   - Spawn `deployer` agent with platform, build path, and project config
   - Wait for Return Envelope

4. **Report result**:
   - If successful: show deployment URL and version
   - If failed: show error and suggest fixes

## Safety

- Always confirms with user before deploying (unless "deploy" was in the original command)
- Never deploys if release checklist hasn't passed
- Logs deployment to Engram and session log
