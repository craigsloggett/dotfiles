---
name: write-pr-description
description: >-
  Write or update a pull request description so it is declarative (what the PR
  introduces) rather than a history of the commits or the work done, and open
  the PR with it when the branch doesn't have one.
when_to_use: >-
  Use when opening a pull request for a branch whose changes are already
  committed, or when the user asks to write, update, or fix a pull request
  description. For uncommitted changes, use open-pr.
argument-hint: '[PR number | title]'
---

## Workflow

The current PR number, or `none` without one:

!`gh pr view --json number --jq .number 2>/dev/null || echo none`

The current PR body:

!`gh pr view --json body --jq .body 2>/dev/null || echo none`

The base branch. Without a PR, this is the default branch:

!`gh pr view --json baseRefName --jq .baseRefName 2>/dev/null || gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`

The files this branch changes, against that base:

!`git diff --stat "$(gh pr view --json baseRefName --jq .baseRefName 2>/dev/null || gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)"...HEAD`

1. Confirm the target. The values above describe the current branch. If the
   user names a different PR number, fetch it instead
   (`gh pr view <number> --json number,body,baseRefName` and
   `git diff --stat <base>...HEAD`). If the caller names a directory, run every
   command there and fetch these values again.
2. Read the diff with `git diff <base>...HEAD`, one path or group of paths at a
   time when the stat above is large, and read changed files in their final
   form where the diff is hard to summarize. The body describes the merged
   result. Treat commit history (`git log <base>..HEAD`) as at most a grouping
   hint. Never transcribe it.
3. Draft the body (see Rules) in `draft.md` in the scratchpad. Cover every
   meaningful change in the diff, including ones the commit messages bury (a
   test suite, a doc table, a renamed default). Preserve any hand-written
   sections the user wants kept (a linked issue, a screenshot).
4. Invoke `review:prose` on `draft.md`.
5. Format and lint the draft, skipping the line-length rule so `rumdl` does not
   reflow it:

   ```sh
   rumdl fmt --disable MD013 draft.md
   rumdl check --disable MD013 draft.md
   vale draft.md
   ```

   Fix every `rumdl` finding and every Vale alert, rewriting a sentence as
   `review:prose` describes, and run all three again until they pass.
6. Publish the draft.
   - With a PR, run `gh pr edit <number> --body-file draft.md`. Leave the title
     alone unless the user asks.
   - Without one, push the branch if it lacks an upstream
     (`git push -u origin HEAD`), then run
     `gh pr create --base <base> --title "<title>" --body-file draft.md`. Use
     the title the caller passes, or derive a conventional-commit subject from
     the change.
7. Diff `gh pr view --json body --jq .body` against the draft to confirm
   it landed, then report the URL from `gh pr view --json url --jq .url`. Both
   commands find the current branch's PR, new or existing. Add the number when
   the user named a different PR in step 1.

## Rules

- The body becomes the squash commit's message on the default branch, so it is
  the lasting record of the change.
- Write declaratively, in present tense (`Adds`, `Locates`, `Fails when`,
  `Documents`). State what the PR introduces and the resulting behavior. Never
  narrate the process (`First I added`, `Then refactored`) or mirror the commit
  history.
- Give each independent change its own bullet. Where changes depend on each
  other, such as a new type and the handler that uses it, describe them in a
  short paragraph instead of splitting the reasoning across bullets.
- Derive the body from the final diff. A change added then reverted within the
  branch is not in the description, and a change in the diff that no commit
  subject mentions still belongs.
- Backtick identifiers such as inputs, outputs, filenames, flags, and function
  names.
- Trace every statement to something in the diff.
- Write each paragraph and each list item on a single line. GitHub renders a
  newline in a PR body as a line break, so a hard-wrapped body shows ragged
  lines.
