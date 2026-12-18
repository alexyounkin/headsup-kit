#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ "$(uname -s)" != Darwin ] || [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 14 ]; then
    echo 'Window Meter needs macOS 14 or later.' >&2
    exit 1
fi
if ! xcrun --find swiftc >/dev/null 2>&1; then
    echo 'Install Apple Command Line Tools before building.' >&2
    exit 1
fi
exec sh build.sh check
