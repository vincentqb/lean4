module

import Lean

/-! The same root as `PrivMain`, with `public def main`. -/

public def main : IO Unit :=
  IO.println "mine"
