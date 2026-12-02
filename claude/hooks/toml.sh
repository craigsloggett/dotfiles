#!/bin/sh
#
# hooks/toml.sh
#
# Format and lint the TOML files among the given paths.

set -euf

command -v tombi >/dev/null 2>&1 || exit 0

for file in "$@"; do
  shift

  case ${file} in
    *.toml) ;;
    *) continue ;;
  esac

  [ -f "${file}" ] || continue

  set -- "$@" "${file}"
done

[ "$#" -gt 0 ] || exit 0

tombi format --quiet "$@" >&2 || exit 2
tombi lint --quiet "$@" >&2 || exit 2
