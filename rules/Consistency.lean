-- Finite abstraction of each paragraph. Grants are conditional on complying
-- with the other applicable terms. Disclaimers describe the upstream grant,
-- not warranties a downstream party might offer or mandatory local law.
namespace Consistency

inductive Context where
  | use | copy | source | changedSource | binary | changedBinary | substantial | small | editTerms
  deriving DecidableEq, Repr

def contexts : List Context := [.use, .copy, .source, .changedSource, .binary,
  .changedBinary, .substantial, .small, .editTerms]

inductive Claim where
  | permitted | copyright | permission | terms | conditions | disclaimer | docs
  | changeMark | falseOrigin | unauthorizedPromotion | rename | dedication
  | upstreamWarranty | upstreamLiability | creditRequired | beerRequired
  deriving DecidableEq, Repr

inductive When where
  | always | software | copies | mitScope | source | binary | altered | alteredSource
  | notMachineOnly | editTerms
  deriving DecidableEq

def applies (w : When) (c : Context) : Bool :=
  let binary := c == .binary || c == .changedBinary
  let copies := binary || c == .copy || c == .source || c == .changedSource
  match w with
  | .always => true
  | .software => c != .editTerms
  | .copies => copies
  | .mitScope => copies || c == .substantial
  | .source => c == .source || c == .changedSource
  | .binary => binary
  | .altered => c == .changedSource || c == .changedBinary
  | .alteredSource => c == .changedSource
  | .notMachineOnly => c != .use && c != .editTerms && !binary
  | .editTerms => c == .editTerms

structure Term where
  guard : When
  claim : Claim
  value : Bool

def yes (w : When) (a : Claim) : Term := ⟨w, a, true⟩
def no (w : When) (a : Claim) : Term := ⟨w, a, false⟩

-- One entry per blank-line-delimited paragraph. None is informational only.
abbrev Paragraph := Option (List Term)
def grant := yes .software .permitted
def noWarranty := no .software .upstreamWarranty
def asIs : Paragraph := some [noWarranty, no .software .upstreamLiability]
def copyGrant : Paragraph := some [grant, yes .copies .copyright, yes .copies .permission]
def bsdSource : Paragraph := some [yes .source .copyright, yes .source .conditions, yes .source .disclaimer]
def bsdBinary : Paragraph := some [yes .binary .copyright, yes .binary .conditions,
  yes .binary .disclaimer, yes .binary .docs]

structure Model where
  id : String
  digest : String
  paragraphs : List Paragraph

def models : List Model := [
  ⟨"MIT", "b05785f9f18e6716bab63424b11454513b9943a222595b70411009202fc592b5",
    [none, none, some [grant], some [yes .mitScope .copyright, yes .mitScope .permission], asIs]⟩,
  ⟨"MIT-0", "59746d6285ffa44bfc7ecada352aa5d6a20dc8eab418a60ce091cc739012c135",
    [none, none, some [grant], asIs]⟩,
  ⟨"0BSD", "e3f18c71e10d673590eb9856c1d79dd3b4b0d65404efb5e8584dbede7edd608b",
    [none, some [grant], asIs]⟩,
  ⟨"ISC", "521c6f0ed8e64736684f89843d16a4df6b4b7449acbcfc6ca6630a3037ca8c53",
    [none, none, copyGrant, asIs]⟩,
  ⟨"curl", "272d1239bdcef73bb98bac206168ca1040bd4a31296755fadfb7515bcea18df3",
    [none, none, copyGrant, asIs, some [no .software .unauthorizedPromotion]]⟩,
  ⟨"BSD-1-Clause", "244e17b6f02493de568a8ddfd7f4349996a6c332c0585d304ceaf5394becea52",
    [none, some [grant], bsdSource, asIs]⟩,
  ⟨"BSD-2-Clause", "f32fb3b417a194167cfad068223fc975ba96c5960513a10f66a3c28720aec1df",
    [none, some [grant], bsdSource, bsdBinary, asIs]⟩,
  ⟨"BSD-3-Clause", "5a93d5831e1297ab10fe643e1a631e83be392896da14ee2951285a79012df69d",
    [none, some [grant], bsdSource, bsdBinary, some [no .software .unauthorizedPromotion], asIs]⟩,
  ⟨"Zlib", "bfb1112d49db5b1daecdfef24bd7e2f3ea0bafb33aa67aa0ab51e2bf8407c03d",
    [none, asIs, some [grant], some [no .software .falseOrigin, no .software .creditRequired],
     some [yes .alteredSource .changeMark, no .alteredSource .falseOrigin], some [yes .source .terms]]⟩,
  ⟨"Unlicense", "0bdebfeda07d45dada625ae1317c6f833186e798b171d0db640bcf32e92a8240",
    [some [yes .software .dedication], some [grant], some [yes .software .dedication], asIs, none]⟩,
  ⟨"WTFPL", "13d8825a59e5e546d41e8711405d0f335a9934362a47c04a3b4280fa7932dc4a",
    [none, none, some [yes .editTerms .permitted, yes .editTerms .rename], none, some [grant]]⟩,
  ⟨"Beerware", "991d8a58e0b4be84a174a9bd333a8ca33807a0c1ce6d23a2e25a21f7ece482d0",
    [some [grant, yes .software .terms, no .software .beerRequired]]⟩,
  ⟨"FSFAP", "99cb91dacd5714a701749ec47239015726beec5fc86a5c94a4873778824b16d7",
    [some [yes .copies .permitted, yes .copies .copyright, yes .copies .terms, noWarranty]]⟩,
  ⟨"Jam", "5239625d8bf548b9c3cc0934b7f60ca781780db7165596f8b28e38e2701dddc6",
    [some [grant, yes .software .copyright, yes .altered .changeMark], some [noWarranty]]⟩,
  ⟨"Fair", "59954017f5a14cb3589a7123d56f96905ccb3d6ad58019432fdd0d91b3c2b541",
    [none, none, some [grant, yes .software .terms], some [noWarranty]]⟩,
  ⟨"BSL-1.0", "84c6ef3ea9e3254a54d0acf5d3e0c61ae011b8fef7dd6940591cf060e6380a8f",
    [none, some [grant], some [yes .notMachineOnly .copyright, yes .notMachineOnly .terms], asIs]⟩
]

def Model.active (m : Model) (c : Context) : List Term :=
  (m.paragraphs.filterMap (fun p => p)).flatten.filter (fun t => applies t.guard c)

def witness (ts : List Term) (a : Claim) : Bool := ts.any fun t => t.claim == a && t.value

def check (ts : List Term) : Bool := ts.all fun t => witness ts t.claim == t.value

-- Sound and complete for conjunctions of signed claims in a fixed context.
theorem exactCheck (ts : List Term) : check ts = true ↔
    ∃ assignment : Claim → Bool, ∀ t ∈ ts, assignment t.claim = t.value := by
  constructor
  · intro h
    exact ⟨witness ts, fun t ht => eq_of_beq (List.all_eq_true.mp h t ht)⟩
  · rintro ⟨f, hf⟩
    apply List.all_eq_true.mpr
    intro t ht
    apply beq_iff_eq.mpr
    apply Bool.eq_iff_iff.mpr
    constructor
    · intro h
      obtain ⟨u, hu, both⟩ := List.any_eq_true.mp h
      obtain ⟨same, positive⟩ := Bool.and_eq_true_iff.mp both
      rw [← hf t ht, ← eq_of_beq same, hf u hu, positive]
    · intro h
      exact List.any_eq_true.mpr ⟨t, ht, by simp [h]⟩

def Model.consistent (m : Model) : Bool := contexts.all fun c => check (m.active c)

theorem allContexts (m : Model) : m.consistent = true ↔
    ∀ c : Context, ∃ f : Claim → Bool, ∀ t ∈ m.active c, f t.claim = t.value := by
  constructor
  · intro h c
    exact (exactCheck _).mp (List.all_eq_true.mp h c (by cases c <;> decide))
  · intro h
    exact List.all_eq_true.mpr fun c _ => (exactCheck _).mpr (h c)

example : check [yes .always .terms, no .always .terms] = false := by decide
example : (Model.mk "" "" [some [yes .source .terms], some [no .binary .terms]]).consistent = true := by decide
example : (Model.mk "" "" [some [yes .source .terms], some [no .alteredSource .terms]]).consistent = false := by decide

#print axioms exactCheck
#print axioms allContexts

def validate (m : Model) : IO Unit := do
  let path := s!"licenses/{m.id}/LICENSE"
  let hash ← IO.Process.output { cmd := "sha256sum", args := #[path] }
  unless hash.exitCode == 0 && hash.stdout.startsWith (m.digest ++ "  ") do
    throw <| IO.userError s!"{m.id}: text changed, review paragraph mapping"
  let text ← IO.FS.readFile path
  let paragraphs := text.trimAscii.toString.splitOn "\n\n"
  unless paragraphs.length == m.paragraphs.length && m.paragraphs.any Option.isSome &&
      !m.paragraphs.any (fun p => p.any List.isEmpty) do
    throw <| IO.userError s!"{m.id}: incomplete paragraph mapping ({paragraphs.length} paragraphs)"

def run (args : List String) : IO UInt32 := do
  let mut ids := #[]
  for root in ["licenses", "non-anthrophic"] do
    for e in ← System.FilePath.readDir root do
      if ← e.path.isDir then ids := ids.push e.fileName
  let names := models.map Model.id
  unless names.eraseDups == names && names.all ids.contains do throw <| IO.userError "Invalid model IDs"

  let selected := if args.tail.isEmpty then ids.toList.mergeSort else args.tail.eraseDups
  let mut unknown := 0
  let mut conflicts := 0
  for name in selected do
    unless ids.contains name do throw <| IO.userError s!"Not in catalog: {name}"

    let some m := models.find? (·.id == name) | do
      unknown := unknown + 1
      unless args.isEmpty do IO.println s!"{name}: UNKNOWN (no complete paragraph mapping)"
      continue
    validate m
    if m.consistent then
      unless args.isEmpty do IO.println s!"{name}: CONSISTENT in model ({m.paragraphs.length} paragraphs)"
    else
      conflicts := conflicts + 1
      for c in contexts do
        let ts := m.active c
        for t in ts do
          if witness ts t.claim != t.value then IO.println s!"{name}: CONFLICT {repr c} {repr t.claim}"
  IO.println s!"Paragraph models: {selected.length - unknown - conflicts} consistent, {conflicts} conflicts, {unknown} unknown"
  return if conflicts > 0 then 2 else if !args.isEmpty && unknown > 0 then 3 else 0

end Consistency

def main := Consistency.run