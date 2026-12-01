#!/bin/sh
#
# hooks/pr-body.sh
#
# A PreToolUse hook that blocks a `gh pr create` command without
# `--body-file` and a `gh pr edit` command that sets the PR body inline.
# A body has to come from a file that the github:write-pr-description
# skill drafted and checked.

set -euf

command -v jq >/dev/null 2>&1 || exit 0

command="$(jq -r '.tool_input.command // empty')"

body_file_flag='(--body-file|-F)([= ]|$)'
inline_body_flag='(^|[[:space:]])(--body|-b)([= ]|$)'

block() {
  printf '%s\n' "Draft the PR body with the github:write-pr-description skill, then pass it with --body-file." >&2
  exit 2
}

case ${command} in
  *"gh pr create"*)
    printf '%s\n' "${command}" | grep -Eq -- "${body_file_flag}" || block
    ;;
  *"gh pr edit"*)
    if printf '%s\n' "${command}" | grep -Eq -- "${inline_body_flag}"; then
      block
    fi
    ;;
esac
