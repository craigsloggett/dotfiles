#!/bin/sh
#
# hooks/ast-grep.sh
#
# Scan the given paths with the project's rules, or with the global
# rules when the project has none.

set -euf

command -v ast-grep >/dev/null 2>&1 || exit 0

for file in "$@"; do
  shift

  [ -f "${file}" ] || continue

  set -- "$@" "${file}"
done

[ "$#" -gt 0 ] || exit 0

config="${XDG_CONFIG_HOME:-${HOME}/.config}/ast-grep/sgconfig.yml"
[ ! -f sgconfig.yml ] || config='sgconfig.yml'
[ -f "${config}" ] || exit 0

ast-grep scan --config "${config}" --report-style short "$@" >&2 || exit 2
