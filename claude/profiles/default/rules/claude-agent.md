---
paths:
  - '**/.claude/agents/*.md'
  - '**/claude/profiles/*/plugins/*/agents/*.md'
  - '**/claude/plugins/*/agents/*.md'
---

## Frontmatter

| Field               | Use                                                                       |
| ------------------- | ------------------------------------------------------------------------- |
| `name`              | Required. Lowercase and hyphens. A noun you address.                      |
| `description`       | Required. When to delegate to this agent. Omit what it does.              |
| `tools`             | Allowlist (bare tool names). Resolved after `disallowedTools`.            |
| `disallowedTools`   | Denylist, applied first. Ignores Bash. A `tools` allowlist is tighter.    |
| `model`             | Alias, full ID, or `inherit`. `opus` for high-stakes auditing.            |
| `effort`            | Effort override. `high` for judgment work.                                |
| `maxTurns`          | Turn ceiling. Set it on auditors so a misfire cannot loop forever.        |
| `skills`            | Preload full skill content. No `disable-model-invocation: true` skills.   |
| `hooks`             | Inline lifecycle hooks. Not the read-only mechanism. Ignored in plugins.  |
| `isolation`         | `worktree` runs in a temp Git worktree, auto-cleaned if unchanged.        |
| `mcpServers`        | MCP servers the agent may reach. Ignored in plugins.                      |
| `permissionMode`    | Permission mode override. Ignored in plugins.                             |
| `memory`            | Persistent memory scope, one of `user`, `project`, or `local`.            |
| `background`        | `true` runs the agent as a background task.                               |
| `color`             | Display color.                                                            |
| `initialPrompt`     | Auto-submitted first turn as a main session. Ignored in plugins.          |
| `omitClaudeMd`      | `true` leaves CLAUDE.md out of the agent's context.                       |
| `autoCompactWindow` | Token count that triggers auto-compaction. Integer, at least 100000.      |

Write `description` as a `>-` folded scalar wrapped at 80 columns, whatever its
length.

Example:

```yaml
---
name: consistency-reviewer
description: >-
  Use when a branch is ready for review to audit it against the rules.
---
```

## Headings

- Use `##` for the document title and `###` for sections. Do not use `#` (H1).

## New Agents

- Create a subagent only for context isolation: verbose work you will not
  reference again that returns a summary to the main thread.
- A reusable prompt that runs in the main context belongs in a skill.

## Name

- Name agents as nouns you address (`consistency-reviewer`, `pr-reviewer`) and
  leave action names to skills.
- Lowercase and hyphens (the schema requires that anyway).

## Description

- State when to delegate to the agent and leave out what it does. Claude reads
  the description to decide relevance.

## Tools

- Allowlist only what a read-only agent needs, `tools: Read, Grep, Glob, Bash`.
  An allowlist sets a bound where a denylist does not.
- Scope non-recognized read-only commands (`shellcheck`, `tflint`) in
  `.claude/settings.json` `permissions.allow` and keep them out of frontmatter.
  The allowlist is project-wide, so allowlist only read-only commands.
- Preload reference skills with `skills: [<skill-name>]` to inject their full
  content at startup, skipping a discovery step.
- An investigator may hold Bash and write tools, but an auditor holds neither
  Edit nor Write. If a read-only agent names them, refuse or make the
  agent an investigator.

## Body

- The body is the system prompt. A subagent gets only this plus basic
  environment, so it must be self-contained.
- State output shape here, because the schema doesn't have an output field. An
  auditor returns a binary verdict (SHIP or FIX) and checks only encoded rules
  (`rules/*.md` plus preloaded skills). An investigator returns a summary.
- Note the trigger in the body: run an auditor at true handoff, behind green
  format and lint.

## Model and Effort

- High-stakes judgment auditing gets `model: opus` or `effort: high`, because
  low effort produces shallow misses.
