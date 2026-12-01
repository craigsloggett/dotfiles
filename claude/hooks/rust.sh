#!/bin/sh
#
# hooks/rust.sh
#
# Format and lint the Rust files among the given paths.

set -euf

for utility in cargo rustfmt jq; do
  command -v "${utility}" >/dev/null 2>&1 || exit 0
done

for file in "$@"; do
  shift

  case ${file} in
    *.rs) ;;
    *) continue ;;
  esac

  [ -f "${file}" ] || continue

  set -- "$@" "${file}"
done

[ "$#" -gt 0 ] || exit 0

manifests=''

for file in "$@"; do
  edition=''

  if manifest="$(cd "$(dirname "${file}")" && cargo locate-project --message-format plain 2>/dev/null)"; then
    edition="$(cargo metadata --no-deps --format-version 1 --manifest-path "${manifest}" 2>/dev/null |
      jq -r --arg manifest "${manifest}" '.packages[] | select(.manifest_path == $manifest) | .edition')"
    manifests="${manifests}${manifest}
"
  fi

  rustfmt --edition "${edition:-2024}" "${file}" >&2 || exit 2
done

IFS='
'

for manifest in $(printf '%s' "${manifests}" | sort -u); do
  (cd "${manifest%/*}" && cargo clippy --quiet --all-targets -- --deny warnings) >&2 || exit 2
done
