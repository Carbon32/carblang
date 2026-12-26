#!/bin/sh
set -eu
if [ "$#" -ne 1 ]; then
    echo "Usage: ./docker_run.sh <script.crb>" >&2
    exit 64
fi
if [ ! -f "$1" ]; then
    echo "File not found: $1" >&2
    exit 66
fi
script_dir=$(CDPATH= cd -- "$(dirname -- "$1")" && pwd)
script_name=$(basename -- "$1")
case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
        script_dir=$(cygpath -w "$script_dir")
        export MSYS_NO_PATHCONV=1
        export MSYS2_ARG_CONV_EXCL='*'
        ;;
esac
exec docker run --rm -i --mount "type=bind,source=$script_dir,target=/scripts,readonly" carblang "/scripts/$script_name"