---
name: open-pr
description: >-
  Commit the current working-tree changes onto a new branch and open a pull
  request.
when_to_use: >-
  Use when the user wants a PR opened from uncommitted changes, for a repo whose
  default branch requires PRs. For a branch whose changes are already
  committed, use write-pr-description.
arguments:
  - dir
  - branch
  - title
---

## Arguments

Positional and optional. Invoke as `/open-pr <dir> <branch> <title>`.

- `dir`: path to the local clone. Blank uses the current directory.
- `branch`: branch to create. Blank derives a short kebab-case name from the
  change.
- `title`: commit subject and PR title. Blank derives a conventional-commit
  subject from the change.

## Workflow

Work in `<dir>` (the local clone, or the current directory when blank).

1. If `git -C <dir> status --porcelain` is empty, report that the working tree
   is clean and stop.
2. Create the branch with `git -C <dir> checkout -b <branch>`. The uncommitted
   changes carry over to it.
3. Stage everything with `git -C <dir> add -A`, then commit signed with
   `git -C <dir> commit -S -m "<title>"`. If signing fails, hand back to the
   user to unlock the GPG key. Do not commit unsigned.
4. Push with `git -C <dir> push -u origin <branch>`.
5. Invoke `write-pr-description` with `<dir>` and `<title>`. It drafts and
   checks the body, then opens the PR with it.
6. Report the PR URL and leave the branch checked out with a clean tree.

## Rules

- The default branch's ruleset requires a PR and signed commits, so always
  branch and sign. Never commit to the default branch directly.
- Do not merge the PR here. Leave it open unless the caller asks otherwise.
