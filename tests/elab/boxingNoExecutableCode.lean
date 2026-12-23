import Lean

/-!
Compiling code that uses a constant without executable code as a value reports that the constant
has none, as the IR checker did before boxing moved to LCNF. The `explicitBoxing` pass panicked,
finding no signature for it, and the IR check then failed with "unknown join point 'block_0'".
-/

open Lean Elab Command

/-! A constant that `addDecl` adds without compiling it. -/

def addPinned : CoreM Unit :=
  addDecl <| .defnDecl
    { name := `pinned, levelParams := [], type := toTypeExpr Nat, value := toExpr (3 : Nat),
      hints := .abbrev, safety := .safe }

run_cmd liftCoreM addPinned

/--
error: depends on declaration 'pinned', which has no executable code; consider marking definition as 'noncomputable'
-/
#guard_msgs in
run_cmd logInfo m!"{pinned}"

/-! A constant that the kernel rejects (#15033). -/

unsafe def bad : Nat := 0

/-- error: (kernel) invalid declaration, it uses unsafe declaration 'bad' -/
#guard_msgs in
def risky : Nat := bad

/--
error: depends on declaration 'risky', which has no executable code; consider marking definition as 'noncomputable'
-/
#guard_msgs in
def risky2 : Nat := risky + 1

/-! An auto-generated `SizeOf` instance (#15346). -/

/--
error: depends on declaration 'PUnit._sizeOf_inst', which has no executable code; consider marking definition as 'noncomputable'
-/
#guard_msgs in
abbrev d : SizeOf Unit := inferInstance
