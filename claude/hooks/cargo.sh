#!/bin/sh
#
# hooks/cargo.sh
#
# Check the dependency graph of each Cargo workspace whose manifest,
# lockfile, or cargo-deny config is among the given paths. A workspace
# without a config of its own is checked against the global one.

set -euf

for utility in cargo cargo-deny; do
  command -v "${utility}" >/dev/null 2>&1 || exit 0
done

# Search the way cargo-deny does, from the manifest's directory upwards.
find_config() (
  directory="${1:?a directory is required}"
  global="${XDG_CONFIG_HOME:-${HOME}/.config}/cargo-deny/deny.toml"

  while :; do
    for name in deny.toml .deny.toml .cargo/deny.toml .config/deny.toml; do
      if [ -f "${directory}/${name}" ]; then
        printf '%s\n' "${directory}/${name}"
        return 0
      fi
    done

    [ "${directory}" != / ] || break
    directory="$(dirname "${directory}")"
  done

  [ -f "${global}" ] || return 1
  printf '%s\n' "${global}"
)

for file in "$@"; do
  shift

  case ${file} in
    Cargo.toml | */Cargo.toml | Cargo.lock | */Cargo.lock) ;;
    deny.toml | */deny.toml | .deny.toml | */.deny.toml) ;;
    *) continue ;;
  esac

  [ -f "${file}" ] || continue

  set -- "$@" "${file}"
done

[ "$#" -gt 0 ] || exit 0

manifests=''

for file in "$@"; do
  if manifest="$(cd "$(dirname "${file}")" && cargo locate-project --workspace --message-format plain 2>/dev/null)"; then
    manifests="${manifests}${manifest}
"
  fi
done

IFS='
'

for manifest in $(printf '%s' "${manifests}" | sort -u); do
  config="$(find_config "${manifest%/*}")" || continue

  cargo deny --log-level error --manifest-path "${manifest}" --workspace --config "${config}" check >&2 || exit 2
done
