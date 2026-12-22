#!/usr/bin/env bash
source ../common.sh
./clean.sh

# `PrivMain` is a `module` whose `main` is not `public`, so it defines no C `main`, and linking
# `privmain` must fail. `libLeanExport.a` is on the static link line of every executable (see
# `LEANC_STATIC_LINKER_FLAGS`); while it held the `main` of `leanexport`, the link took that one and
# `privmain` ran `leanexport`.

test_fails build privmain

# The same root with `public def main` builds and runs.
test_run build pubmain
test_cmd_out "mine" ./.lake/build/bin/pubmain

# Cleanup
rm -f produced.out
