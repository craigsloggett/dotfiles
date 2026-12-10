gh() {
  local user token

  user="$(git config --get-urlmatch gh.user "file://${PWD}" 2>/dev/null)"
  if [ -z "${user}" ]; then
    command gh "$@"
    return
  fi

  token="$(command gh auth token --user "${user}")" ||
    return

  GH_TOKEN="${token}" command gh "$@"
}
