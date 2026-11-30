#!/bin/sh
#set -e
#set -u
set -x


if [ "$#" -ge 2 ]; then
    path="$2"
    dir=$(dirname -- "$path")
    mkdir -p sysroot/"$dir"
    cp "$1"/"$2" sysroot/"$dir" > /dev/null || true
else
    path=$(readlink -f -- "$1")
    dir=$(dirname -- "$path")
    mkdir -p sysroot/"$dir"
    cp "$1" sysroot/"$dir" > /dev/null || true
fi

