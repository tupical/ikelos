#!/bin/sh
# curl -fsSL https://raw.githubusercontent.com/tupical/ikelos/main/ikelos.sh | sh
# Linux x86_64 (glibc 2.39+): keyboard/mouse TUI. Use "session" for the line interface.
# macOS Apple silicon: starts the GUI; pass "tui" for the terminal. --verify checks the download.
set -eu
umask 077
base=https://github.com/tupical/ikelos/releases/download/v0.1.15
platform=$(uname -s)-$(uname -m)
case "$platform" in
    Linux-x86_64) asset=IKELOS-Linux-x86_64.tar.gz; expected=2375553db5f1051f51d87246727e8eb26eaf38cb5f8891b6ef631be103ff44f6 ;;
    Darwin-arm64) asset=IKELOS-macOS-arm64.zip; expected=1e1df4a21485b7d3d813518a082c4c8ee30489f53e5621ae944c2a3da73df79f ;;
    *) echo "Unsupported platform: $platform" >&2; exit 1 ;;
esac
work=$(mktemp -d "${TMPDIR:-/tmp}/ikelos.XXXXXXXX")
trap 'rm -rf "$work"' 0
trap 'exit 1' HUP INT TERM
curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
    --connect-timeout 15 --max-time 180 --output "$work/asset" "$base/$asset"
if command -v sha256sum >/dev/null 2>&1; then
    digest=$(sha256sum "$work/asset")
else
    digest=$(shasum -a 256 "$work/asset")
fi
[ "${digest%% *}" = "$expected" ] || { echo 'IKELOS release checksum mismatch.' >&2; exit 1; }
if [ "$platform" = Darwin-arm64 ]; then
    ditto -x -k "$work/asset" "$work"
    codesign --verify --deep --strict "$work/IKELOS.app"
    [ "${1:-}" != --verify ] || { echo 'IKELOS macOS verified'; exit 0; }
    resources=$work/IKELOS.app/Contents/Resources
    case "${1:-}" in
        install-vpn) sudo "$resources/vpn/install.sh" install </dev/tty; exit ;;
        uninstall-vpn) sudo "$resources/vpn/install.sh" uninstall </dev/tty; exit ;;
        tui) ;;
        *) open -W "$work/IKELOS.app"; exit ;;
    esac
    cli=$resources/ikelos
    XDG_CONFIG_HOME=$HOME/.ikelos-desktop
else
    tar -xzf "$work/asset" -C "$work"
    resources=$work
    cli=$work/ikelos
    case "${1:-}" in
        --verify) echo 'IKELOS Linux verified'; exit ;;
        install-vpn) sudo "$resources/install-vpn.sh" </dev/tty; exit ;;
        uninstall-vpn) sudo "$resources/install-vpn.sh" remove </dev/tty; exit ;;
    esac
    XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}/ikelos-public"
fi
export XDG_CONFIG_HOME
mkdir -p "$XDG_CONFIG_HOME"
"$cli" init-state
anchor=$XDG_CONFIG_HOME/ikelos/catalog.pub
if [ ! -e "$anchor" ]; then
    tmpkey=$(mktemp "$XDG_CONFIG_HOME/ikelos/.catalog.XXXXXXXX")
    cat "$resources/catalog.pub" > "$tmpkey"
    ln "$tmpkey" "$anchor" 2>/dev/null || :
    rm -f "$tmpkey"
fi
cmp -s "$anchor" "$resources/catalog.pub" || { echo 'Different catalog signing key in your IKELOS store.' >&2; exit 1; }
case "${1:-}" in
    install-modules) shift; "$cli" packages install "$resources/catalog" "$@" ;;
    ''|tui) [ "$#" -eq 0 ] || shift
        "$cli" tui --catalog "$resources/catalog" "$@" </dev/tty ;;
    *) "$cli" "$@" ;;
esac
