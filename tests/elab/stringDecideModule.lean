module

/-!
`<` and `≤` on `String` and `ByteArray` are decided by `ByteArray.decidableLT`. In a module, `decide`
and the kernel must be able to unfold it, also to check the proofs that the simprocs
`String.reduceLT`, `reduceLE`, `reduceGT` and `reduceGE` build with `eq_true_of_decide` and
`eq_false_of_decide`.
-/

example : "a" < "b" := by decide
example : "a" ≤ "b" := by decide
example : ¬ "b" < "a" := by decide
example : (⟨#[1, 2]⟩ : ByteArray) < ⟨#[1, 3]⟩ := by decide
example : (⟨#[1, 3]⟩ : ByteArray) ≤ ⟨#[1, 3]⟩ := by decide

example : "a" < "b" := by simp
example : "a" ≤ "b" := by simp
example : ¬ "b" < "a" := by simp
example : "b" > "a" := by simp
example : "b" ≥ "a" := by simp
example : "a" ≤ "b" := by simp only [String.reduceLE]
