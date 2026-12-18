#!/bin/sh
set -eu
cd "$(dirname "$0")"
usage() {
    echo 'Usage: sh run.sh stage.XXXXXXXX [demo | claude | codex /absolute/path | both /absolute/path]' >&2
    exit 2
}
case "${1:-}" in
    stage.[a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9]) ;;
    *) usage ;;
esac
app="$PWD/build/$1/Window Meter.app"
test ! -L build && test ! -L "build/$1" && test ! -L "$app" || usage
if [ ! -x "$app/Contents/MacOS/WindowMeter" ]; then
    echo 'Build not found. Use the stage name printed by sh setup.sh.' >&2
    exit 1
fi
codesign --verify --strict "$app"
case "${2:-demo}" in
    demo) [ "$#" -le 2 ] || usage; set -- --demo ;;
    claude) [ "$#" -eq 2 ] || usage; set -- --claude ;;
    codex|both)
        [ "$#" -eq 3 ] || usage
        case "$3" in /*) ;; *) usage ;; esac
        [ -f "$3" ] && [ -x "$3" ] || usage
        if [ "$2" = both ]; then
            set -- --claude --codex "$3"
        else
            set -- --codex "$3"
        fi ;;
    *) usage ;;
esac
exec open -n "$app" --args "$@"
