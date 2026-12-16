#!/bin/sh
# curl -fsSL https://raw.githubusercontent.com/tupical/ikelos/dev/ikelos.sh | sh
set -eu
umask 077
[ "$(uname -s)-$(uname -m)" = Linux-x86_64 ] || {
    echo 'Dev requires Linux x86_64. For macOS use the stable channel.' >&2
    exit 1
}
url=https://github.com/tupical/ikelos/releases/download/0.1.18-dev.4/IKELOS-Linux-x86_64.tar.gz
expected=35c9ca18d7cb3babf24863a97b88d425f10a96b7a3258e22d14eae12e30d9c19
work=$(mktemp -d "${TMPDIR:-/tmp}/ikelos-dev.XXXXXXXX")
trap 'rm -rf "$work"' 0
trap 'exit 1' HUP INT TERM
curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
    --connect-timeout 15 --max-time 180 --output "$work/asset" "$url"
digest=$(sha256sum "$work/asset")
[ "${digest%% *}" = "$expected" ] || { echo 'IKELOS dev checksum mismatch.' >&2; exit 1; }
[ "${1:-}" != --verify ] || { echo "IKELOS dev verified"; exit 0; }
tar -xzf "$work/asset" -C "$work"
case "${1:-}" in
    install-vpn) sudo "$work/install-vpn.sh" </dev/tty ;;
    uninstall-vpn) sudo "$work/install-vpn.sh" remove </dev/tty ;;
    ''|tui|session) "$work/start.sh" "$@" </dev/tty ;;
    *) "$work/start.sh" "$@" ;;
esac
