module

import Lean

/-!
Root of an executable whose `main` is not `public`: in a `module` it is private, so no C `main` is
emitted for it. `import Lean` links enough of `libLean.a` that a `main` taken from a toolchain
archive, if one had it, would link as well.
-/

def main : IO Unit :=
  IO.println "mine"
