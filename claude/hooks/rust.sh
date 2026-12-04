#!/bin/sh
#
# hooks/rust.sh
#
# Format the Rust files among the given paths, then lint the packages they
# belong to.

set -euf

for utility in cargo rustfmt jq; do
  command -v "${utility}" >/dev/null 2>&1 || exit 0
done

# Print the manifest of the package that owns the file, the nearest
# `Cargo.toml` above it. Fail when the file is outside any package.
package_manifest() (
  file="${1:?a file is required}"

  cd "$(dirname "${file}")"
  cargo locate-project --message-format plain 2>/dev/null
)

# Print the edition Cargo reports for the package with the given manifest.
package_edition() (
  manifest="${1:?a manifest is required}"

  cargo metadata --no-deps --format-version 1 --manifest-path "${manifest}" 2>/dev/null |
    jq -r --arg manifest "${manifest}" '
      .packages[] | select(.manifest_path == $manifest) | .edition
    '
)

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

  if manifest="$(package_manifest "${file}")"; then
    edition="$(package_edition "${manifest}")"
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
