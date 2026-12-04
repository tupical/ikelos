#!/bin/sh
# curl -fsSL https://raw.githubusercontent.com/tupical/ikelos/main/ikelos.sh | sh
# Linux x86_64 (glibc 2.39+): keyboard/mouse TUI. Use "session" for the line interface.
# macOS Apple silicon: starts the GUI; pass "tui" for the terminal. --verify checks the download.
set -eu
umask 077
base=https://github.com/tupical/ikelos/releases/download/v0.1.0-preview.9
platform=$(uname -s)-$(uname -m)
case "$platform" in
    Linux-x86_64) asset=IKELOS-Linux-x86_64.tar.gz; expected=0926a58d8679c60f5a05e8b2607ba8482c07d6358abfde5286ebd13da548b4fa ;;
    Darwin-arm64) asset=IKELOS-macOS-arm64.zip; expected=d86211c4416d54d7a37aacd379478e204680fa7baef52ab58226027b05640505 ;;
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
    if [ "${1:-}" != tui ]; then open -W "$work/IKELOS.app"; exit; fi
    resources=$work/IKELOS.app/Contents/Resources
    cli=$resources/ikelos
    XDG_CONFIG_HOME=$HOME/.ikelos-desktop
else
    tar -xzf "$work/asset" -C "$work"
    resources=$work
    cli=$work/ikelos
    [ "${1:-}" != --verify ] || { "$cli" version; exit 0; }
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
