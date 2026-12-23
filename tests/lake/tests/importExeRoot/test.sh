#!/usr/bin/env bash
source ../common.sh

./clean.sh

# Tests that a module cannot import the root of an executable which no library includes.
# Lake would not track such an import: Lean would not find the root before it is built,
# and would use its `.olean` afterwards without the importer being rebuilt when it changes.

test_err "cannot import \`Main\`, the root of the executable \`app\`" build Lib
test_run build +Main
test_exp -f .lake/build/lib/lean/Main.olean
test_err "cannot import \`Main\`, the root of the executable \`app\`" build Lib
test_exp ! -f .lake/build/lib/lean/Lib/Twice.olean

# Tests that the root can be imported once a library includes it
test_run -f lib.toml build Lib
test_exp -f .lake/build/lib/lean/Lib/Twice.olean

# Cleanup
./clean.sh
