#!/usr/bin/env -S bash -euo pipefail
# -------------------------------------------------------------------------------------------------------------------- #

function _curl() {
  local uri; uri="${1}";
  local file; file="${2}"
  local args; args=('--retry' '10' '--retry-all-errors' '--fail' '--silent' '--show-error' '--location')
  [[ ! -z "${file}" ]] && args+=('--output' "${file}"); curl "${args[@]}" "${uri}"
}

function sysctl_config() {
  local d; d='/etc/sysctl.d'; [[ ! -d "${d}" ]] && exit 1
  local f; f=('90-sysctl.local.conf')
  for i in "${f[@]}"; do
    _curl "https://uaik.github.io/config/sysctl/${i}" "${d}/${i}"
  done
}

function main() {
  sysctl_config
}; main "$@"
