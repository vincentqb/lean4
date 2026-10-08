/-!
Reset/reuse insertion must also consider the code after a join point that reuses the cell. Here `x && y` makes
the `else` branch a join point, which reuses `p`'s cell; the `then` branch never jumps to it, so its `Prod.mk`
can reuse the same cell instead of freeing it and allocating a new one.
-/

/--
trace: [Compiler.resetReuse] size: 17
    def swapIf p x y : obj :=
      cases p : obj
      | Prod.mk =>
        let fst.1 := oproj[0] p;
        let snd.2 := oproj[1] p;
        let _x.3 := reset[2] p;
        jp _jp.4 : obj :=
          let _x.5 := 1;
          let _x.6 := Nat.add fst.1 _x.5;
          let _x.7 := reuse _x.3 in ctor_0[Prod.mk] _x.6 snd.2;
          return _x.7;
        cases x : obj
        | Bool.false =>
          goto _jp.4
        | Bool.true =>
          cases y : obj
          | Bool.false =>
            goto _jp.4
          | Bool.true =>
            let _x.8 := reuse _x.3 in ctor_0[Prod.mk] snd.2 fst.1;
            return _x.8
-/
#guard_msgs in
set_option trace.Compiler.resetReuse true in
def swapIf (p : Nat × Nat) (x y : Bool) : Nat × Nat :=
  match p with
  | (a, b) => if x && y then (b, a) else (a + 1, b)

/-!
An allocation whose continuation may still jump to such a join point must not reuse the cell: here a failing
`check` jumps to the `else` join point after `(b, a)` was built, which would hand out the same cell twice.
-/

@[noinline] def check (q : Nat × Nat) : Bool := q.1 == q.2

/--
trace: [Compiler.resetReuse] size: 22
    def guarded p x y : obj :=
      cases p : obj
      | Prod.mk =>
        let fst.1 := oproj[0] p;
        let snd.2 := oproj[1] p;
        let _x.3 := reset[2] p;
        jp _jp.4 : obj :=
          let _x.5 := 1;
          let _x.6 := Nat.add fst.1 _x.5;
          let _x.7 := reuse _x.3 in ctor_0[Prod.mk] _x.6 snd.2;
          return _x.7;
        cases x : obj
        | Bool.false =>
          goto _jp.4
        | Bool.true =>
          cases y : obj
          | Bool.false =>
            goto _jp.4
          | Bool.true =>
            let _x.8 := ctor_0[Prod.mk] snd.2 fst.1;
            let _x.9 := check _x.8;
            cases _x.9 : obj
            | Bool.false =>
              goto _jp.4
            | Bool.true =>
              return _x.8
-/
#guard_msgs in
set_option trace.Compiler.resetReuse true in
def guarded (p : Nat × Nat) (x y : Bool) : Nat × Nat :=
  match p with
  | (a, b) => if x && y && check (b, a) then (b, a) else (a + 1, b)
