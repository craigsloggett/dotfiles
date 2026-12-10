claude() {
  local config_dir setting_sources settings gh_user

  config_dir="$(git config --type=path --get-urlmatch claude.configDir "file://${PWD}" 2>/dev/null)"
  config_dir="${config_dir:-${CLAUDE_CONFIG_DIR}}"

  setting_sources="$(git config --get-urlmatch claude.settingSources "file://${PWD}" 2>/dev/null)"
  setting_sources="${setting_sources:-user,project,local}"

  settings="$(jq -s '.[0] * .[1]' "${config_dir}/settings.json" "${config_dir}/profile/settings.json" 2>/dev/null)"
  settings="${settings:-${config_dir}/profile/settings.json}"

  local -a options
  options=(
    --mcp-config="${config_dir}/profile/mcp.json"
    --settings="${settings}"
    --plugin-dir="${config_dir}/plugins"
    --plugin-dir="${config_dir}/profile/plugins"
    --setting-sources="${setting_sources}"
  )

  gh_user="$(git config --get-urlmatch gh.user "file://${PWD}" 2>/dev/null)"
  if [ -n "${gh_user}" ]; then
    local -x GH_TOKEN
    GH_TOKEN="$(command gh auth token --user "${gh_user}")" || return
  fi

  CLAUDE_CONFIG_DIR="${config_dir}" command claude "${options[@]}" "$@"
}
