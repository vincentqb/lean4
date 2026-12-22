/-
Copyright (c) 2025 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Henrik Böving
-/
import LeanExport.Basic
import LeanExport.Parse

/-!
The root of the `LeanExport` library. `libLeanExport.a` is on the static link line of every
executable (`LEANC_STATIC_LINKER_FLAGS`), so it must not define `main`: an executable whose root
defines none would link that one. The `leanexport` executable is `LeanExportMain`.
-/
