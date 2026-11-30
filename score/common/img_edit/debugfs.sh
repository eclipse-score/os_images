#!/bin/sh
set -eu

if command -v debugfs >/dev/null 2>&1; then
    exec "$(command -v debugfs)" "$@"
fi

for candidate in /usr/sbin/debugfs /sbin/debugfs; do
    if [ -x "$candidate" ]; then
        exec "$candidate" "$@"
    fi
done

printf '%s\n' "debugfs (e2fsprogs) is not installed on the execution host" >&2
exit 127
