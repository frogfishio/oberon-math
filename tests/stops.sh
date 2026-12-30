#!/bin/sh
# stops.sh PROGRAM CASES: runs a built test program once for each line of the file CASES and looks at how it ends.
# A line is: ARGUMENT STATUS TEXT. The argument is the number of the call that the program makes, or - for its own checks, without an argument.
# TEXT is a pattern for the first line that the program says. With status 0 it is left out. Nothing may leave records in memory.
set -u
[ $# = 2 ] && [ -x "$1" ] && [ -s "$2" ] || { echo "usage: sh tests/stops.sh PROGRAM CASES" >&2; exit 2; }
case $1 in /*) program=$1 ;; *) program=$(pwd)/$1 ;; esac

calls=0 wrong=0
fail() { echo "stops.sh: call $argument $1" >&2; printf '%s\n' "$said" >&2; wrong=1; }
while read -r argument status text; do
  if [ "$argument" = - ]; then
    said=$("$program" 2>&1 </dev/null); code=$?
    [ -z "$said" ] || printf '%s\n' "$said" >&2
    [ $code = 0 ] || exit $code
  else
    # 20 s of computing at most, so that an endless call ends too.
    said=$(ulimit -t 20; exec "$program" "$argument" 2>&1 </dev/null); code=$?
    calls=$((calls + 1))
    if [ $code != "$status" ]; then fail "ended with status $code and not $status"
    elif [ "$status" != 0 ]; then
      first=$(printf '%s\n' "$said" | sed 1q)
      case $first in $text) ;; *) fail "did not say: $text" ;; esac
    fi
  fi
  case $said in *live_records=[1-9]*) fail "left records in memory" ;; esac
done <"$2"
[ $wrong = 0 ] || exit 1
echo "stops.sh: $calls calls ended as they should"
