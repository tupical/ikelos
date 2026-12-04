#!/bin/sh
# curl -fsSL https://raw.githubusercontent.com/tupical/ikelos/main/ikelos.sh | sh
# Linux x86_64 (glibc 2.39+): default = session; pass "install-modules [N ...]" after importing.
# macOS Apple silicon: starts the GUI. On either platform --verify only checks the download.
set -eu
umask 077
base=https://github.com/tupical/ikelos/releases/download/v0.1.0-preview.2
platform=$(uname -s)-$(uname -m)
case "$platform" in
    Linux-x86_64) asset=IKELOS-Linux-x86_64.tar.gz; expected=cb1f3520043d6709d822dde0d9404d20b1501f5d1876fb7947337e0567f23a18 ;;
    Darwin-arm64) asset=IKELOS-macOS-arm64.zip; expected=8770ba90edee4e262c22ea8712f745aea35af4f59ed5a3648e77413af7960472 ;;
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
    open -W "$work/IKELOS.app"
else
    tar -xzf "$work/asset" -C "$work"
    cli=$work/ikelos
    [ "${1:-}" != --verify ] || { "$cli" version; exit 0; }
    XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}/ikelos-public"
    export XDG_CONFIG_HOME
    mkdir -p "$XDG_CONFIG_HOME"
    "$cli" init-state
    anchor=$XDG_CONFIG_HOME/ikelos/catalog.pub
    if [ ! -e "$anchor" ]; then
        tmpkey=$(mktemp "$XDG_CONFIG_HOME/ikelos/.catalog.XXXXXXXX")
        cat "$work/catalog.pub" > "$tmpkey"
        ln "$tmpkey" "$anchor" 2>/dev/null || :
        rm -f "$tmpkey"
    fi
    cmp -s "$anchor" "$work/catalog.pub" || { echo 'Different catalog signing key in your IKELOS store.' >&2; exit 1; }
    case "${1:-}" in
        install-modules) shift; "$cli" packages install "$work/catalog" "$@" ;;
        '') echo 'After importing a profile, run the same launcher with: sh -s -- install-modules 1' >&2
            "$cli" session </dev/tty ;;
        *) "$cli" "$@" ;;
    esac
fi
