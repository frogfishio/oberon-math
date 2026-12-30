#!/bin/sh
# memory.sh PROGRAM: runs the built test program linear-memory with 3 GB of address space. For Linux only: macOS knows no such limit.
# The program also has a limit of 20 s of computing, so that it never stays behind. It may leave no records in memory.
set -u
[ $# = 1 ] && [ -x "$1" ] || { echo "usage: sh tests/memory.sh PROGRAM" >&2; exit 2; }
case $1 in /*) program=$1 ;; *) program=$(pwd)/$1 ;; esac
(ulimit -v 3000000) 2>/dev/null || { echo "nothing was checked: this system sets no limit for the memory of a program" >&2; exit 1; }
said=$(ulimit -t 20 && ulimit -v 3000000 && exec "$program" limited 2>&1 </dev/null); code=$?
[ -z "$said" ] || printf '%s\n' "$said" >&2
[ $code = 0 ] || { echo "memory.sh: the program ended with status $code" >&2; exit 1; }
case $said in *live_records=[1-9]*) echo "memory.sh: it left records in memory" >&2; exit 1 ;; esac
