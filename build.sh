#!/bin/sh
set -eu
cd "$(dirname "$0")"
cd -P .
umask 077
case "${1:-build}" in build|check) ;; *) echo 'Use sh build.sh [check]' >&2; exit 2;; esac
test ! -L build
mkdir -p build
stage=$(mktemp -d build/stage.XXXXXXXX)
app="$stage/Window Meter.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp App/Info.plist "$app/Contents/"
cp App/ThirdPartyNotices.txt "$app/Contents/Resources/"
plutil -lint "$app/Contents/Info.plist"
compile() {
    xcrun swiftc -parse-as-library -swift-version 5 -target "$(uname -m)-apple-macos14.0" -O App/Meter.swift App/Usage.swift App/Pace.swift "$@"
}
compile -o "$app/Contents/MacOS/WindowMeter"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict "$app"
if [ "${1:-build}" = check ]; then
    compile -D CHECK Tests/Check.swift -o "$stage/check"
    mkdir "$stage/tmp" "$stage/home"
    cp Tests/fake-cli.sh "$stage/fake-cli"
    chmod 700 "$stage/fake-cli"
    cp "$stage/fake-cli" "$stage/fake-cli-timeout"
    cp "$stage/fake-cli" "$stage/fake-cli-error"
    env -i PATH=/usr/bin:/bin HOME="$PWD/$stage/home" CFFIXED_USER_HOME="$PWD/$stage/home" TMPDIR="$PWD/$stage/tmp/" "$stage/check" "$PWD/$app/Contents/MacOS/WindowMeter" "$PWD/$stage/fake-cli"
    printf 'Preview: %s/demo.png\n' "$stage"
fi
printf 'Built: %s\n' "$app"
printf 'Try offline: sh run.sh %s demo\n' "${stage#build/}"
