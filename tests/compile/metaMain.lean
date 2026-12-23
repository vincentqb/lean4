module

/-!
An executable whose `main` is `meta` initializes the `meta` declarations it uses. Compiled, it
used to read `table` before anything initialized it, and crash.
-/

meta section

def table : Array Nat := (List.range 1000).toArray.map (· * 2)

public def main : IO Unit := IO.println table[500]!

end
