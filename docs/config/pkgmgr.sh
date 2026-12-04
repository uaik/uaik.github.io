#!/usr/bin/env -S bash -euo pipefail
# -------------------------------------------------------------------------------------------------------------------- #

OS_ID="$( . '/etc/os-release' && echo "${ID}" )"; readonly OS_ID
OS_CODENAME="$( . '/etc/os-release' && echo "${VERSION_CODENAME}" )"; readonly OS_CODENAME

function _curl() {
  local uri; uri="${1}";
  local file; file="${2}"
  local args; args=('--retry' '10' '--retry-all-errors' '--fail' '--silent' '--show-error' '--location')
  [[ ! -z "${file}" ]] && args+=('--output' "${file}"); curl "${args[@]}" "${uri}"
}

function debian() {
  function orig() {
    local d; d='/etc/apt'; [[ ! -d "${d}" ]] && exit 1
    local f; f=('sources.list')
    for i in "${f[@]}"; do
      [[ -f "${d}/${i}" && ! -f "${d}/${i}.orig" ]] && mv "${d}/${i}" "${d}/${i}.orig"
    done
  }

  function repo() {
    local d; d='/etc/apt/sources.list.d'; [[ ! -d "${d}" ]] && exit 1
    local f; f=('debian.sources')
    for i in "${f[@]}"; do
      [[ ! -f "${d}/${i}" ]] && _curl "https://uaik.github.io/config/apt/${i}" "${d}/${i}" \
        && sed -i -e "s|<#_suites_#>|${OS_CODENAME}|g" "${d}/${i}"
    done
  }

  function config() {
    local d; d='/etc/apt/apt.conf.d'; [[ ! -d "${d}" ]] && exit 1
    local f; f=('00InstallRecommends' '00InstallSuggests' '99proxy')
    for i in "${f[@]}"; do
      [[ ! -f "${d}/${i}" ]] && _curl "https://uaik.github.io/config/apt/${i}" "${d}/${i}"
    done
  }

  function update() {
    apt update
  }

  function main() {
    orig && repo && config && update
  }; main
}

function main() {
  case "${OS_ID}" in
    'debian') debian ;;
    *) echo >&2 'OS is not supported!'; exit 1 ;;
  esac
}; main "$@"
