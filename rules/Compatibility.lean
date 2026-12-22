-- OSADL rows are the outbound license of a common work, columns its inputs.
-- This is a directional screen, not a proof about arbitrary linking or aggregation.
namespace Compatibility

inductive Verdict where
  | compatible | conditional | unknown | conflict
  deriving DecidableEq
open Verdict

instance : ToString Verdict where
  toString
    | .compatible => "YES"
    | .conflict => "NO"
    | .conditional => "CONDITIONAL"
    | .unknown => "UNKNOWN"

def combine (a b : Verdict) : Verdict :=
  if a == conflict || b == conflict then conflict
  else if a == unknown || b == unknown then unknown
  else if a == conditional || b == conditional then conditional
  else compatible

theorem allRequired (a b : Verdict) : combine a b = compatible ↔
    a = compatible ∧ b = compatible := by cases a <;> cases b <;> decide

theorem noHiddenConflict (a b : Verdict) : combine a b = conflict ↔
    a = conflict ∨ b = conflict := by cases a <;> cases b <;> decide

theorem orderIndependent (a b c : Verdict) : combine (combine a b) c = combine (combine a c) b := by
  cases a <;> cases b <;> cases c <;> decide

def parse (cell : String) : IO Verdict := do
  match cell with
  | "Same" | "Yes" => return compatible
  | "No" => return conflict
  | "\"Check dependency\"" => return conditional
  | "Unknown" => return unknown
  | _ => throw <| IO.userError s!"Invalid OSADL cell: {cell}"

structure Matrix where
  ids : Array String
  rows : Array (Array Verdict)
  drafts : List String

def load : IO Matrix := do
  let csv ← IO.FS.readFile "data/osadl.csv"
  let header :: lines := csv.trimAscii.toString.splitOn "\n" | throw <| IO.userError "Empty matrix"
  let "Compatibility*" :: ids := header.splitOn "," | throw <| IO.userError "Invalid matrix header"
  unless !ids.isEmpty && ids.eraseDups == ids && ids.length == lines.length do
    throw <| IO.userError "Invalid matrix dimensions or duplicate IDs"
  let mut rows := #[]
  for id in ids, line in lines do
    let name :: cells := line.splitOn "," | throw <| IO.userError "Missing row"
    unless name == id && cells.length == ids.length do throw <| IO.userError s!"Invalid row: {id}"
    for col in ids, cell in cells do
      unless (id == col) == (cell == "Same") do throw <| IO.userError s!"Invalid diagonal: {id}, {col}"
    rows := rows.push (← cells.toArray.mapM parse)
  let mut drafts := []
  for e in ← System.FilePath.readDir "non-anthrophic" do
    if ← e.path.isDir then drafts := e.fileName :: drafts
  return ⟨ids.toArray, rows, drafts⟩

def Matrix.lookup (m : Matrix) (target input : String) : Verdict :=
  ((m.rows[m.ids.idxOf target]?).bind fun row => row[m.ids.idxOf input]?).getD unknown

-- Only project drafts share the terms checked by NC.lean. Preserve suffixes.
def Matrix.check (m : Matrix) (target input : String) : Verdict :=
  if m.drafts.contains target && m.drafts.contains input then
    if target == input then compatible
    else m.lookup (target.replace "-NC" "") (input.replace "-NC" "")
  else m.lookup target input

def screen (m : Matrix) (target : String) (inputs : List String) : Verdict :=
  inputs.foldr (fun i => combine (m.check target i)) compatible

theorem commonTarget (m : Matrix) (t : String) (xs : List String) :
    screen m t xs = compatible ↔ ∀ i ∈ xs, m.check t i = compatible := by
  induction xs with
  | nil => simp [screen]
  | cons i is ih =>
    change combine (m.check t i) (screen m t is) = compatible ↔ _
    rw [allRequired, ih, List.forall_mem_cons]

#print axioms commonTarget
#print axioms noHiddenConflict

def run (args : List String) : IO UInt32 := do
  let m ← load
  unless m.check "GPL-3.0-only" "MIT" == compatible && m.check "MIT" "GPL-3.0-only" == conflict &&
      m.check "GPL-2.0-only" "Apache-2.0" == conflict && m.check "GPL-3.0-only" "Apache-2.0" == compatible do
    throw <| IO.userError "OSADL direction or reference cases changed"
  unless screen m "GPL-3.0-NC-only" ["MIT-NC", "Apache-2.0-NC"] == compatible &&
      m.check "MIT-NC" "GPL-3.0-NC-only" == conflict &&
      m.check "GPL-3.0-NC-only" "AGPL-3.0-NC-only" == conditional &&
      m.check "GPL-3.0-NC-only" "MPL-2.0-NC-no-copyleft-exception" == conflict &&
      m.check "GPL-3.0-only" "MIT-NC" == unknown &&
      m.check "GPL-3.0-NC-only" "CC-BY-NC-4.0" == unknown do
    throw <| IO.userError "NC compatibility cases changed"
  let mut ids := m.drafts.toArray
  for e in ← System.FilePath.readDir "licenses" do
    if ← e.path.isDir then ids := ids.push e.fileName
  if args.isEmpty then
    let mut yes := 0
    let mut no := 0
    let mut depends := 0
    let mut missing := 0
    for t in ids do
      for i in ids do
        if t == i then continue
        match m.check t i with
        | .compatible => yes := yes + 1
        | .conflict => no := no + 1
        | .conditional => depends := depends + 1
        | .unknown => missing := missing + 1
    IO.println s!"OSADL draft + NC estimates: {yes + no + depends + missing} directed pairs: {yes} yes, {no} no, {depends} conditional, {missing} unknown"
    return 0
  let mode :: names := args | throw <| IO.userError "Missing mode"
  for id in names do
    unless ids.contains id do
      throw <| IO.userError s!"Not in catalog: {id}"
  if mode == "--common" then
    if names.length < 2 then throw <| IO.userError "Expected at least two inputs"
    let candidates := ids.toList.mergeSort.map fun t => (t, screen m t names)
    let accepted := candidates.filter (fun p => p.2 == compatible)
    let unresolved := candidates.filter (fun p => p.2 == unknown || p.2 == conditional)
    IO.println s!"Pairwise candidates including NC estimates ({accepted.length}): {String.intercalate " " (accepted.map Prod.fst)}"
    IO.println s!"Unresolved targets: {unresolved.length}"
    return if !accepted.isEmpty then 0 else if unresolved.isEmpty then 2 else 3
  let target :: inputs := names | throw <| IO.userError "Missing target"
  if mode != "--compat" || inputs.isEmpty then throw <| IO.userError "Expected --compat TARGET INPUT..."
  for input in inputs do
    let note := if m.drafts.contains target && m.drafts.contains input then " (NC base estimate)" else ""
    IO.println s!"{input} -> {target}: {m.check target input}{note}"
  let result := screen m target inputs
  IO.println s!"Pairwise screen only: {result}"
  return match result with
    | .compatible => 0
    | .conflict => 2
    | _ => 3

end Compatibility

def main := Compatibility.run