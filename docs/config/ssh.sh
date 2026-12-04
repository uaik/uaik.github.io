#!/usr/bin/env -S bash -euo pipefail
# -------------------------------------------------------------------------------------------------------------------- #

function _curl() {
  local uri; uri="${1}";
  local file; file="${2}"
  local args; args=('--retry' '10' '--retry-all-errors' '--fail' '--silent' '--show-error' '--location')
  [[ ! -z "${file}" ]] && args+=('--output' "${file}"); curl "${args[@]}" "${uri}"
}

function sshd_config() {
  local d; d='/etc/ssh/sshd_config.d'; [[ ! -d "${d}" ]] && exit 1
  local f; f=('90-sshd.local.conf')
  for i in "${f[@]}"; do
    _curl "https://uaik.github.io/config/ssh/${i}" "${d}/${i}"
  done
}

function main() {
  sshd_config
}; main "$@"
