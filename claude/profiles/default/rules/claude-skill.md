---
paths:
  - '**/.claude/skills/**/*.md'
  - '**/claude/profiles/*/plugins/*/skills/**/*.md'
  - '**/claude/plugins/*/skills/**/*.md'
---

## Frontmatter

| Field                      | Use                                                                          |
| -------------------------- | ---------------------------------------------------------------------------- |
| `name`                     | Required. kebab-case, action-oriented (verb-noun).                           |
| `description`              | Required. What the skill does, in a sentence or two. Leave out the triggers. |
| `when_to_use`              | When to invoke. Claude reads it for relevance. Omit if model invocation off. |
| `arguments`                | Positional argument names (string or list) enabling `$name` substitution.    |
| `argument-hint`            | Usage shown in the `/` menu. Add one when the input is free-form.            |
| `disable-model-invocation` | `true` for side-effecting skills only. Leave off read-only ones to auto-run. |
| `allowed-tools`            | The smallest set the skill needs.                                            |

Write `description` and `when_to_use` as `>-` folded scalars wrapped at 80
columns, whatever their length.

Example:

```yaml
---
name: kebab-case-name
description: >-
  Verb the noun ...
when_to_use: >-
  Use when ...
---
```

## Headings

- Use `##` for the document title and `###` for sections. Do not use `#` (H1).

## Scope

- One job per skill. Multi-purpose skills branch internally and balloon.
- Without gotchas to capture, do not write the skill.

## Body

- Spend the body on gotchas. They justify the skill, because conventions are
  derivable from the code.
- Put a conformant example in `examples/` instead of a paragraph describing the
  shape.
- Inline shell with `!` injects real state. Prefer `!git diff HEAD` over "look
  at the current diff". Only pin `!command` for ambient state available at load
  time (auth user, current repo, current branch). A `!` command cannot
  substitute values the user passes as arguments, so reference them inside a
  step instead (e.g. `git -C $source log` in step 2).
- Pick one term for each concept and name the rejected alternatives.
- If the skill can verify that a file exists or a command is on PATH, have it
  verify.

## Structure

- Default to a single `SKILL.md` inside a folder named after the skill. The
  folder lets you add `templates/`, `examples/`, or reference docs later without
  restructuring.
- Split a section into its own file only when the section is a standalone
  format spec, or when the file would otherwise sprawl past ~150 lines.
  Otherwise keep it inline.
- Create supporting files lazily, only when you have something to write.

## Prose

- Write in the imperative second person, as in "Run the tests" rather than
  "you should consider running the tests".
- No hedging or meta, no "I'll help you", and no "this skill will".
- Do not restate what tool output already shows. If `!git status` runs, do not
  also describe its output shape.
- Do not put a header over two lines of content.
