#!/usr/bin/env bash

set -o nounset -o pipefail -o errexit

cd "$(dirname "${BASH_SOURCE[0]}")" \
    && . "../bin/utils.sh"

GRPCURL_BIN="${HOME}/opt/bin/grpcurl"

clean() {
  rm -f "${GRPCURL_BIN}"
  rm -rf "${HOME}/opt/grpcurl"
}

install() {
  # renovate: datasource=github-releases depName=fullstorydev/grpcurl
  local GRPCURL_VERSION="v1.9.4"
  if [[ ! -f "${HOME}/opt/grpcurl/grpcurl_${GRPCURL_VERSION}" ]]; then
    mkdir -p "${HOME}/opt/grpcurl"

    # Upstream assets are named osx/linux and x86_64/arm64
    local OS
    OS=$(uname -s | tr '[:upper:]' '[:lower:]')
    if [[ ${OS} = "darwin" ]]; then
      OS="osx"
    fi

    local ARCH
    ARCH=$(uname -m | tr '[:upper:]' '[:lower:]')
    if [[ ${ARCH} = "aarch64" ]]; then
      ARCH="arm64"
    fi

    local GRPCURL_RELEASE="https://github.com/fullstorydev/grpcurl/releases/download/${GRPCURL_VERSION}"
    url_tar "${GRPCURL_RELEASE}/grpcurl_${GRPCURL_VERSION/v/}_${OS}_${ARCH}.tar.gz" "grpcurl" "${HOME}/opt/grpcurl/grpcurl_${GRPCURL_VERSION}" "${GRPCURL_RELEASE}/grpcurl_${GRPCURL_VERSION/v/}_checksums.txt"

    # Activate version
    [[ -f "${GRPCURL_BIN}" ]] && rm -f "${GRPCURL_BIN}"
    ln -Fs "${HOME}/opt/grpcurl/grpcurl_${GRPCURL_VERSION}" "${GRPCURL_BIN}"
    chmod u+x "${GRPCURL_BIN}"
  fi
}
