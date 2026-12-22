-- Scope: one redistribution, not a legal classification of the inputs.
-- https://spdx.org/licenses/MIT.html (copy or substantial portion)
-- Experimental threshold, not MIT text. Share of original in 0.01% units.
def mit (isCopy : Bool) (share : Fin 10001) (copyrightNotice permissionNotice : Bool) : Bool :=
  !(isCopy || decide (share.val ≥ 6000)) || (copyrightNotice && permissionNotice)

theorem mitBoundary :
    mit false ⟨5999, by decide⟩ false false = true ∧
    mit false ⟨6000, by decide⟩ false false = false ∧
    mit false ⟨6000, by decide⟩ true true = true ∧
    mit false ⟨6001, by decide⟩ true false = false ∧
    mit true ⟨5999, by decide⟩ false false = false := by decide

#print axioms mitBoundary

-- https://www.apache.org/licenses/LICENSE-2.0.txt §4(a–d)
-- Each notice flag covers all relevant notices in the indicated location.
structure Distribution where
  licenseCopy : Bool
  modifiedFiles : Bool
  changesMarked : Bool
  derivative : Bool
  sourceIncluded : Bool
  sourceNoticesKept : Bool
  applicableNotice : Bool
  noticeFile : Bool
  bundledSourceOrDocs : Bool
  customaryDisplay : Bool

def apache (d : Distribution) : Bool :=
  d.licenseCopy &&
  (!d.modifiedFiles || d.changesMarked) &&
  (!(d.derivative && d.sourceIncluded) || d.sourceNoticesKept) &&
  (!(d.derivative && d.applicableNotice) ||
    d.noticeFile || d.bundledSourceOrDocs || d.customaryDisplay)

-- §3: otherwise covered claim; filing means qualifying litigation for this Work.
def patentActive (date : Nat) (filing : Option Nat) : Bool :=
  match filing with
  | none => true
  | some filed => decide (date < filed)

theorem patentEnds (filed date : Nat) (h : filed ≤ date) :
    patentActive date (some filed) = false := by
  exact decide_eq_false (Nat.not_lt.mpr h)

def sourceRelease : Distribution where
  licenseCopy := true
  modifiedFiles := true
  changesMarked := true
  derivative := true
  sourceIncluded := true
  sourceNoticesKept := true
  applicableNotice := true
  noticeFile := true
  bundledSourceOrDocs := false
  customaryDisplay := false

-- Separate MIT and Apache components in one release, not a dual-license choice.
def whole : Fin 10001 := ⟨10000, by decide⟩

theorem jointRelease : mit true whole true true = true ∧ apache sourceRelease = true := by decide

theorem omissions :
    mit true whole false true = false ∧ mit true whole true false = false ∧
    apache { sourceRelease with licenseCopy := false } = false ∧
    apache { sourceRelease with changesMarked := false } = false ∧
    apache { sourceRelease with sourceNoticesKept := false } = false ∧
    apache { sourceRelease with noticeFile := false } = false := by decide

def noFile := { sourceRelease with noticeFile := false }

theorem alternatives :
    apache { noFile with bundledSourceOrDocs := true } = true ∧
    apache { noFile with customaryDisplay := true } = true ∧
    apache { noFile with applicableNotice := false } = true ∧
    apache { noFile with derivative := false, modifiedFiles := false,
                         changesMarked := false, sourceNoticesKept := false } = true ∧
    apache { sourceRelease with sourceIncluded := false, sourceNoticesKept := false } = true ∧
    apache { noFile with sourceIncluded := false } = false := by decide

theorem patentBoundary :
    patentActive 9 none = true ∧ patentActive 9 (some 10) = true ∧
    patentActive 10 (some 10) = false := by decide

#print axioms jointRelease
#print axioms omissions
#print axioms alternatives
#print axioms patentBoundary
#print axioms patentEnds