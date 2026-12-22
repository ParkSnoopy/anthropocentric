namespace NC

-- NC.1: voting interests in basis points; management power can be indirect.
def control (votes : Fin 10001) (managementPower : Bool) := votes.val > 5000 || managementPower

inductive Party where
  | principalOrSuccessorOrAssign
  | relatedEntity (controls controlledBy commonControl : Bool)
  | personnel (actingForGroup : Bool)
  | system (linked : Bool)
  | independent

def excluded : Party → Bool
  | .principalOrSuccessorOrAssign => true
  | .relatedEntity a b c => a || b || c
  | .personnel acting => acting
  | .system linked => linked
  | .independent => false

theorem boundaries :
    excluded (.relatedEntity false (control ⟨5000, by decide⟩ false) false) = false ∧
    excluded (.relatedEntity false (control ⟨5001, by decide⟩ false) false) = true ∧
    control ⟨5000, by decide⟩ true = true ∧
    excluded (.personnel false) = false ∧ excluded (.personnel true) = true ∧
    excluded (.system false) = false ∧ excluded (.system true) = true := by decide

-- NC.5. Substantiality is a fact, not a percentage in the text.
-- A derivative includes covered weights, datasets and benchmarks.
def notices (copyOrSubstantial copyright permission sectionNC : Bool) :=
  !copyOrSubstantial || (copyright && permission && sectionNC)

def flow (redistribution sublicense derivative preservesExclusion : Bool) :=
  !(redistribution || sublicense || derivative) || preservesExclusion

-- Project assumption only: 60% for partial reuse. Never narrows NC.3.
def noticeScope (copy : Bool) (share : Fin 10001) := copy || share.val ≥ 6000

theorem noticeBoundary : noticeScope false ⟨5999, by decide⟩ = false ∧
    noticeScope false ⟨6000, by decide⟩ = true ∧ noticeScope true ⟨1, by decide⟩ = true := by decide

theorem derivativeEvenIfSmall : notices false false false false = true ∧
    flow false false true false = false ∧ flow false false true true = true ∧
    notices true true true false = false := by decide

-- NC.6: none denotes a cure before written notice.
def restored (intentional : Bool) (elapsed : Option Nat) (writtenConsent : Bool) :=
  writtenConsent || (!intentional && decide (elapsed.getD 0 ≤ 30))

inductive Status where
  | compliant | terminated | cured (intentional : Bool) (daysAfterNotice : Option Nat) (writtenConsent : Bool)

def active : Status → Bool
  | .compliant => true
  | .cured intentional elapsed consent => restored intentional elapsed consent
  | .terminated => false

-- NC.1 classifies the actor for this activity, not every future use.
structure Actor where
  party : Party := .independent
  indirectControl : Bool := false
  coveredVenture : Bool := false
  actingForBenefit : Bool := false
  groupProduct : Bool := false
  commissioned : Bool := false
  handlesGroupModels : Bool := false
  suppliesForBenefit : Bool := false

def restricted (a : Actor) :=
  excluded a.party || a.indirectControl || a.coveredVenture || a.actingForBenefit ||
  a.groupProduct || a.commissioned || a.handlesGroupModels || a.suppliesForBenefit

-- NC.3: a chain lists actual processing hops, even without retention.
inductive Hop where
  | unrelated | claude (retainsData : Bool) | otherGroupModelOrService

def groupHop : Hop → Bool
  | .unrelated => false
  | _ => true

inductive Delivery where
  | none | publicOnly | transfer | bundle | sublicense | sale | provide (knowing : Bool)

structure Use where
  actor : Actor := {}
  path : List Hop := []
  delivery : Delivery := .none
  -- Includes indirect recipients, not incidental readers of a public post.
  recipients : List Actor := []
  knowingProxy : Bool := false
  resultsBenefitExcluded : Bool := false
  derivedArtifact : Bool := false
  keepsExclusion : Bool := true

def passThrough (u : Use) := u.recipients.any restricted && (match u.delivery with
  | .none | .publicOnly => false
  | .provide knowing => knowing
  | _ => true)

def permitted (u : Use) (s : Status) :=
  active s && !restricted u.actor && !u.path.any groupHop && !passThrough u &&
  !(u.knowingProxy && u.resultsBenefitExcluded) &&
  flow false false u.derivedArtifact u.keepsExclusion

-- All inputs here already concern the Work or a covered artifact. NC.5 notice
-- compliance and ordinary redistribution conditions are assumed in this screen.
theorem anyHop (u : Use) (s : Status) (h : Hop) (member : h ∈ u.path) (group : groupHop h = true) :
    permitted u s = false := by
  have hit : u.path.any groupHop = true := List.any_eq_true.mpr ⟨h, member, group⟩
  simp [permitted, hit]

theorem noProxy (u : Use) (s : Status) (k : u.knowingProxy = true) (b : u.resultsBenefitExcluded = true) :
    permitted u s = false := by simp [permitted, k, b]

theorem noActorOverride (u : Use) (s : Status) (h : restricted u.actor = true) :
    permitted u s = false := by simp [permitted, h]

theorem noIndirectTransfer (u : Use) (s : Status) (a : Actor) (member : a ∈ u.recipients)
    (h : restricted a = true) (targeted : u.delivery ≠ .none) (notPublic : u.delivery ≠ .publicOnly)
    (knowing : u.delivery ≠ .provide false) : permitted u s = false := by
  have hit : u.recipients.any restricted = true := List.any_eq_true.mpr ⟨a, member, h⟩
  have barredDelivery : passThrough u = true := by
    unfold passThrough
    rw [hit]
    cases e : u.delivery <;> simp_all
  simp [permitted, barredDelivery]

theorem artifactFlow (u : Use) (s : Status) (a : u.derivedArtifact = true) (f : u.keepsExclusion = false) :
    permitted u s = false := by simp [permitted, flow, a, f]

def group : Actor := { party := .principalOrSuccessorOrAssign }

theorem strictCases :
    permitted { path := [.claude true] } .compliant = false ∧
    permitted { path := [.unrelated, .claude false, .unrelated] } .compliant = false ∧
    permitted { path := [.otherGroupModelOrService] } (.cured false (some 1) false) = false ∧
    permitted { actor := { party := .system true } } .compliant = false ∧
    permitted { actor := { commissioned := true }, path := [.unrelated] } .compliant = false ∧
    permitted { actor := { indirectControl := true } } .compliant = false ∧
    permitted { delivery := .bundle, recipients := [{}, group], derivedArtifact := true } .compliant = false ∧
    permitted { knowingProxy := true, resultsBenefitExcluded := true } .compliant = false ∧
    permitted { delivery := .publicOnly } .compliant = true ∧
    permitted { path := [.unrelated], delivery := .sale, recipients := [{}] } .compliant = true ∧
    permitted { path := [.unrelated] } .terminated = false := by decide

#print axioms anyHop
#print axioms noProxy
#print axioms noActorOverride
#print axioms noIndirectTransfer
#print axioms artifactFlow
#print axioms strictCases
def selectable (later designated preservesNC : Bool) := later && designated && preservesNC

theorem noWeakerEdition (later designated : Bool) : selectable later designated false = false := by
  cases later <;> cases designated <;> decide

theorem selectionAndCure : selectable false true true = false ∧ selectable true false true = false ∧
    selectable true true true = true ∧ restored false none false = true ∧
    restored false (some 30) false = true ∧ restored false (some 31) false = false ∧
    restored true none false = false ∧ restored true none true = true := by decide

def anchors : List (String × String) := [
  ("MIT-NC", "subject to Section NC"),
  ("AGPL-3.0-NC-only", "13. Remote network interaction."),
  ("AGPL-3.0-NC-or-later", "13. Remote network interaction."),
  ("LGPL-3.0-NC-only", "L4. You may convey a Combined Work"),
  ("LGPL-3.0-NC-or-later", "L4. You may convey a Combined Work"),
  ("GPL-3.0-NC-only", "13. Combination with network works."),
  ("GPL-3.0-NC-or-later", "13. Combination with network works."),
  ("Apache-2.0-NC", "3. Grant of Patent License."),
  ("BSD-3-Clause-NC", "Neither the name of the copyright holder"),
  ("BSD-3-Clause-NC-Clear", "NO EXPRESS OR IMPLIED LICENSES"),
  ("BSD-3-Clause-NC-LBNL", "grant eligible recipients the following license"),
  ("BSD-3-Clause-NC-Open-MPI", "provide no reassurances"),
  ("MPL-2.0-NC", "You may additionally distribute"),
  ("MPL-2.0-NC-no-copyleft-exception", "You may not relicense Covered Software"),
  ("WTFPL-NC", "You just DO WHAT THE FUCK YOU WANT TO."),
  ("WTFNMFPL-NC", "Do not hold the author(s)")]

def verify : IO Unit := do
  let mut common := ""
  for e in ← System.FilePath.readDir "non-anthrophic" do
    if (← e.path.isDir) && !anchors.any (·.1 == e.fileName) then
      throw <| IO.userError s!"Unverified NC draft: {e.fileName}"
  for (name, anchor) in anchors do
    let text ← IO.FS.readFile s!"non-anthrophic/{name}/LICENSE"
    let ref := if name == "Apache-2.0-NC" then "Contribution-Patent-2.0-NC" else name
    let [header, rest] := text.splitOn "NC. No Claude." | throw <| IO.userError name
    let [terms, body] := rest.splitOn "remaining enforceable terms are unaffected." | throw <| IO.userError name
    if name == "WTFPL-NC" || name == "WTFNMFPL-NC" then
      let base ← IO.FS.readFile s!"licenses/{name.replace "-NC" ""}/LICENSE"
      let title := (base.splitOn "\n").headD ""
      let expected := (base.replace title (title ++ " NC")).replace "Version " "Base: Version "
      unless header.startsWith (title ++ " NC\n") && expected == title ++ " NC" ++ (body.drop 1).toString do
        throw <| IO.userError s!"{name}: title or base wording changed"
    if common.isEmpty then common := terms
    unless header.contains s!"\nSPDX-License-Identifier: LicenseRef-{ref}\n" && terms == common &&
        terms.contains "even indirectly, locally" && terms.contains "within 30 days" &&
        body.contains anchor && (body.contains "Only this edition applies.") == name.endsWith "-only" &&
        (body.contains "a later numbered edition") == name.endsWith "-or-later" do
      throw <| IO.userError s!"{name}: check identifier, common exclusion, version or family terms"
  IO.println s!"{anchors.length} NC drafts: common text, identifiers and family markers checked"

#eval verify
end NC