#!/usr/bin/env -S bash -euo pipefail
# -------------------------------------------------------------------------------------------------------------------- #

function _curl() {
  local uri; uri="${1}";
  local file; file="${2}"
  local args; args=('--retry' '10' '--retry-all-errors' '--fail' '--silent' '--show-error' '--location')
  [[ ! -z "${file}" ]] && args+=('--output' "${file}"); curl "${args[@]}" "${uri}"
}

function networkd() {
  local d; d='/etc/systemd/network'; [[ ! -d "${d}" ]] && exit 1
  local e; mapfile -t e < <( ip -br l | awk '$1 !~ "lo|vir|wl" { print $1 }' )
  local s; s=('systemd-networkd')

  for i in "${e[@]}"; do
    _curl 'https://uaik.github.io/config/systemd/networkd.dhcp.tpl' "${d}/${i}.network" \
      && sed -i -e "s|<#_name_#>|${i}|g" "${d}/${i}.network"
  done && systemctl enable "${s[@]/%/.service}"

  [[ -f '/etc/network/interfaces' ]] && { mv '/etc/network/interfaces' '/etc/network/interfaces.disable'; }
}

function resolved() {
  local d; d='/etc/systemd/resolved.conf.d'; [[ ! -d "${d}" ]] && mkdir -p "${d}"
  local f; f=('local.conf')
  local p; p=('systemd-resolved' 'libnss-resolve')
  local s; s=('systemd-resolved')

  apt update && apt install --yes "${p[@]}" \
    && systemctl enable "${s[@]/%/.service}"

  for i in "${f[@]}"; do
    _curl "https://uaik.github.io/config/systemd/resolved.${i}" "${d}/${i}"
  done && systemctl restart "${s[@]/%/.service}"
}

function timesyncd() {
  local d; d='/etc/systemd/timesyncd.conf.d'; [[ ! -d "${d}" ]] && mkdir -p "${d}"
  local f; f=('local.conf')

  for i in "${f[@]}"; do
    _curl "https://uaik.github.io/config/systemd/timesyncd.${i}" "${d}/${i}"
  done
}

function ipv6_disable() {
  local d; d='/etc/systemd/system'; [[ ! -d "${d}" ]] && exit 1
  local f; f=('ipv6-disable.service')

  for i in "${f[@]}"; do
    _curl "https://uaik.github.io/config/systemd/${i}" "${d}/${i}"
  done
}

function main() {
  ipv6_disable && timesyncd && networkd && resolved
}; main "$@"
