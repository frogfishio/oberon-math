#!/bin/sh
# search.sh PROGRAM FOLDER: the program of examples/cases, stopped and started again. FOLDER is empty. And docs/DISCRETE.md prints the module as it is.
root=$(pwd); program=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
fail() { echo "search.sh: $1"; exit 1; }

awk '/^```oberon/ { text = ""; on = 1; next } /^```/ { if (index(text, "\nMODULE Search;")) printf "%s", text; on = 0; next } on { text = text $0 "\n" }' docs/DISCRETE.md >"$2/printed"
cmp "$2/printed" examples/cases/src/Search.ob || fail 'docs/DISCRETE.md prints another program than examples/cases/src/Search.ob'
cd "$2" || exit 1

"$program" whole >said || fail 'the first run'
grep -q 'no model.*open: 0' said && grep -q 'One proof' said || fail 'the first answer'
cp whole again; "$program" again >/dev/null && cmp whole again || fail 'a run after the end'

# Killed in the middle, as in a crash, and started again. A fast computer may have finished before.
"$program" long 7 >/dev/null || fail 'the longer run'
for try in 1 2 3 4 5 6; do
  rm -f part; "$program" part 7 >/dev/null 2>&1 & child=$!
  while kill -0 $child 2>/dev/null && [ "$(cat part 2>/dev/null | wc -c)" -lt 5000 ]; do sleep 0.05; done
  kill -9 $child 2>/dev/null; wait $child 2>/dev/null; cmp -s part long || break
done
cmp -s part long && fail 'it was never stopped in time'
"$program" part 7 >/dev/null && cmp part long || fail 'a run after a crash'

# The file is taken away on the way, and a folder has its name, so nothing can be added. What was there is still a record.
for try in 1 2 3 4 5 6; do
  rm -rf part saved; "$program" part 7 >said 2>/dev/null & child=$!
  while kill -0 $child 2>/dev/null && [ "$(cat part 2>/dev/null | wc -c)" -lt 5000 ]; do sleep 0.05; done
  kill -STOP $child 2>/dev/null; mv part saved; mkdir part; kill -CONT $child 2>/dev/null; wait $child || break
done
grep -q 'cannot be read or written' said || fail "it did not say that nothing can be added, but: $(cat said)"
"$program" saved 7 >/dev/null && cmp saved long || fail 'a run after that'

# Another formula, and a folder that is not there
"$program" whole 5 >said && fail 'it took a record of another formula'
grep -q 'not about this formula' said || fail 'the answer for another formula'
cmp whole again || fail 'the record of another formula was changed'
"$program" nowhere/record >said && fail 'it wrote into a folder that is not there'
grep -q 'cannot be read or written' said || fail 'the answer without a folder'
exit 0
