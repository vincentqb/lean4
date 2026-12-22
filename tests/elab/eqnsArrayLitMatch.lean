/-!
The equation lemmas of a definition whose body holds a `match` on an array literal. The `match`'s
own congruence equations cannot be generated (#9846), so `f.eq_1` keeps the `match` as it is,
instead of failing to be realized.
-/

def f (b : Bool) (xs : Array Nat) : Nat :=
  if b then 0 else
    match xs with
    | #[r] => r
    | _ => 1

/--
info: f.eq_1 (b : Bool) (xs : Array Nat) :
  f b xs =
    if b = true then 0
    else
      match xs with
      | #[r] => r
      | x => 1
-/
#guard_msgs in
#check f.eq_1

example (xs : Array Nat) : f true xs = 0 := by simp [f]

example (xs : Array Nat) : f true xs = 0 := by rw [f]; rfl
