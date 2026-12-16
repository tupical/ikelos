#!/bin/sh
# curl -fsSL https://raw.githubusercontent.com/tupical/ikelos/dev/ikelos.sh | sh
set -eu
umask 077
[ "$(uname -s)-$(uname -m)" = Linux-x86_64 ] || {
    echo 'Dev requires Linux x86_64. For macOS use the stable channel.' >&2
    exit 1
}
url=https://github.com/tupical/ikelos/releases/download/0.1.18-dev.3/IKELOS-Linux-x86_64.tar.gz
expected=577f3f9463bb39f41913343933ca96b4469fbcb0e61d95047b633e94352a82d3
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
