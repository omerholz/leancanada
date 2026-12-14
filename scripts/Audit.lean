import Lean.CoreM
import Lean.DeclarationRange
import Lean.ProjFns
import Lean.Util.CollectAxioms

/-! Audit compiled declarations, including private helpers and generated declarations.
Only named, source-located theorems are listed in the human-readable index. -/

open Lean

def audit (modules : Array Name) : CoreM Unit := do
  let env ← getEnv
  let mut entries := #[]
  for mod in modules do
    let some idx := env.getModuleIdx? mod
      | throwError "Module {mod} not loaded"
    for decl in env.header.moduleData[idx.toNat]!.constants do
      let axioms ← collectAxioms decl.name
      for ax in axioms do
        unless [``propext, ``Classical.choice, ``Quot.sound].contains ax do
          throwError "{mod}: {decl.name} depends on forbidden axiom {ax}"
      let name := privateToUserName decl.name
      if decl.isTheorem && !name.isInternal && !env.isProjectionFn decl.name then
        if let some ranges ← findDeclarationRanges? decl.name then
          entries := entries.push (Json.mkObj [
            ("module", toJson mod.toString), ("line", toJson ranges.selectionRange.pos.line),
            ("name", toJson name.toString), ("axioms", toJson (axioms.map Name.toString))])
  IO.println (Json.arr entries).compress

/-- Loading the declaration-range extension requires running Lean's module initializers.
This executable runs outside the packages whose declarations it inspects. -/
unsafe def main (args : List String) : IO Unit := do
  enableInitializersExecution
  initSearchPath (← findSysroot)
  let modules := args.toArray.map String.toName
  let imports := modules.map fun mod => { module := mod, importAll := true : Import }
  let env ← importModules imports {} (loadExts := true)
  (audit modules).toIO' { fileName := "Audit", fileMap := default } { env }
