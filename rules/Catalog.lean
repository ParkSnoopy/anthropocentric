-- Each row isolates selected terms in a stated scenario, not an entire license.
-- Facts mean the indicated step was completed as specified by that edition.
-- Assume a covered work, no separate permission, and no statutory exception.
namespace Catalog

inductive Fact where
  | notices | copyright | permission | terms | link | attribution | disclaimer
  | changeNotice | date | changeReference | source | sourceDirections | sourceOffer
  | sameTerms | documentation | signedText | coverTexts | libraryNotice | serviceSource
  | substituteText | distributorTerms | originClaim | endorsement | standaloneSale
  | hostedService | productionUse | modification | priorConsent | sourceFee | spokenReference
  deriving BEq
open Fact

structure Rule where
  scenario : String
  anchor : String
  ids : String
  -- Each inner list is a sufficient route for the selected clause only.
  routes : List (List Fact)
  banned : List Fact := []

def Rule.accepts (r : Rule) (facts : List Fact) : Bool :=
  r.routes.any (fun route => route.all facts.contains) && !r.banned.any facts.contains

-- Check a witness for every route, then remove each step and inject each ban.
def Rule.checked (r : Rule) : Bool :=
  !r.routes.isEmpty && r.routes.all fun route =>
    r.accepts route && route.all (fun f => !r.accepts (route.erase f)) &&
    r.banned.all (fun f => !r.accepts (f :: route))

def rule (scenario anchor ids : String) (required : List Fact) (banned : List Fact := []) : Rule :=
  ⟨scenario, anchor, ids, [required], banned⟩

def reference (anchor ids : String) : Rule :=
  ⟨"share original: supply license or permitted reference", anchor, ids, [[terms], [link]], []⟩

def software : List Rule := [
  rule "redistribute complete copies" "permission notice shall be included"
    "MIT X11 Xnet Imlib2 JSON Bitstream-Vera" [copyright, permission],
  rule "redistribute copies" "permission notice appear in all copies" "ISC curl ICU" [copyright, permission],
  rule "redistribute copies" "above copyright notice" "HPND gnuplot NTP SMLNJ" [copyright],
  rule "source redistribution" "must retain the above copyright notice"
    "Apache-1.0 Apache-1.1 BSD-1-Clause BSD-2-Clause BSD-2-Clause-Patent BSD-3-Clause BSD-3-Clause-Clear BSD-3-Clause-LBNL BSD-3-Clause-Open-MPI BSD-4-Clause Entessa Intel NCSA Naumen OpenSSL OpenSSL-standalone PHP-3.0 PHP-3.01 Sleepycat VSL-1.0 XFree86-1.1 ZPL-2.0 Zend-2.0 bzip2-1.0.6"
    [copyright, notices, disclaimer],
  rule "source redistribution" "must retain copyright statements" "OLDAP-2.3 OLDAP-2.7 OLDAP-2.8" [copyright, notices],
  rule "source redistribution" "must prominently display" "AAL" [signedText],
  rule "promote derived products without permission" "used to endorse" "BSD-ask-to-endorse" [] [endorsement],
  rule "distribute modified files" "give any other recipients" "Apache-2.0 ECL-2.0" [terms, changeNotice],
  rule "create derivative source" "you have modified"
    "AFL-1.2 AFL-2.0 AFL-2.1 AFL-3.0 NPOSL-3.0 OSL-1.1 OSL-2.0 OSL-2.1 OSL-3.0 UCL-1.0" [changeNotice],
  rule "redistribute original" "reproduce all copyright notices" "AFL-1.1" [copyright],
  rule "public distribution" "shall be licensed under" "OSL-1.0" [sameTerms],
  rule "distribute covered source" "copy of this license with every copy"
    "CDDL-1.0 CDDL-1.1 CPAL-1.0 CUA-OPL-1.0 MPL-1.0 MPL-1.1 NOSL NPL-1.0 NPL-1.1 Nokia RSCPL SISSL SPL-1.0" [terms],
  rule "distribute covered executable" "must also be made available in source code"
    "MPL-2.0 MPL-2.0-no-copyleft-exception OSET-PL-2.1" [source, sourceDirections],
  rule "distribute modified program or library files" "you changed the files"
    "AGPL-1.0-only AGPL-1.0-or-later GPL-1.0-only GPL-1.0-or-later GPL-2.0-only GPL-2.0-or-later LGPL-2.0-only LGPL-2.0-or-later LGPL-2.1-only LGPL-2.1-or-later NGPL" [changeNotice, date],
  rule "convey modified source under section 5" "you modified it, and giving a relevant date"
    "GPL-3.0-only GPL-3.0-or-later" [changeNotice, date, sameTerms],
  rule "modified network program with remote users" "interacting with it remotely"
    "AGPL-3.0-only AGPL-3.0-or-later" [sourceOffer] [sourceFee],
  rule "provide program as a service" "service source code available" "SSPL-1.0" [serviceSource, sameTerms] [sourceFee],
  rule "convey combined work under section 4" "prominent notice with each copy of the combined work"
    "LGPL-3.0-only LGPL-3.0-or-later" [libraryNotice, terms],
  rule "redistribute altered source" "plainly marked" "Libpng Zlib libpng-1.6.35 libpng-2.0 zlib-acknowledgement"
    [changeNotice, notices] [originClaim],
  rule "copy original code" "retain and reproduce" "APSL-1.0 APSL-1.1 APSL-1.2 APSL-2.0 Watcom-1.0" [copyright, notices],
  rule "distribute verbatim source" "copyright notices and associated disclaimers"
    "Artistic-1.0 Artistic-1.0-Perl Artistic-1.0-cl8 Artistic-2.0 ClArtistic Ruby OGTSL" [copyright, disclaimer],
  rule "distribute program source" "agreement must be included" "CPL-1.0 EPL-1.0 EPL-2.0 IPL-1.0 NASA-1.3" [terms],
  rule "distribute original" "copy of the licence" "EUPL-1.0 EUPL-1.1 EUPL-1.2" [terms, notices],
  rule "distribute unmodified software" "a copy of the agreement" "CECILL-2.0 CECILL-2.1 CECILL-B CECILL-C" [terms],
  rule "make derivative available to others" "summary of the changes" "CNRI-Python-GPL-Compatible PSF-2.0 Python-2.0 Python-2.0.1" [changeNotice],
  ⟨"copy Python 1.6b1", "in lieu of cnris license agreement", "CNRI-Python", [[terms], [substituteText]], []⟩,
  rule "distribute original source" "must include a complete copy" "YPL-1.1 Zimbra-1.3" [terms],
  rule "distribute software" "must retain all copyright" "MS-PL MS-RL OLFL-1.3" [notices],
  rule "distribute modifications" "source code of your modifications available" "BitTorrent-1.1 Motosoto" [source],
  rule "deploy extensions" "you must make available, under the terms" "RPL-1.1 RPL-1.5" [source, sameTerms],
  rule "redistribute source with existing notices" "must retain all licensing" "CAL-1.0 CAL-1.0-Combined-Work-Exception" [notices],
  rule "distribute a copy" "copy of this license and retain copyright" "MulanPSL-1.0 MulanPSL-2.0" [terms, notices],
  rule "distribute modified software" "exemplaire de cette licence" "LiLiQ-P-1.1 LiLiQ-R-1.1 LiLiQ-Rplus-1.1" [terms, changeNotice],
  rule "distribute changed package" "copyright notices are retained unchanged" "EFL-1.0 EFL-2.0" [copyright],
  rule "distribute a copy" "full text of this notice" "W3C W3C-19980720 W3C-20150513" [notices],
  rule "distribute software" "must ensure that everyone" "Hippocratic-2.1 Hippocratic-3.0-core" [terms, copyright],
  ⟨"tangible program distribution", "agreement or distributor's own license agreement", "LPL-1.0 LPL-1.02", [[terms], [distributorTerms]], []⟩,
  ⟨"distribute derived component", "prominent notices detailing", "LPPL-1.3a LPPL-1.3c", [[changeNotice], [changeReference]], []⟩,
  rule "file explicitly forbids changes" "may not modify in any way" "LPPL-1.2" [] [modification]
]

def works : List Rule := [
  reference "uniform resource identifier"
    "CC-BY-1.0 CC-BY-2.0 CC-BY-2.5 CC-BY-2.5-AU CC-BY-3.0 CC-BY-3.0-AU CC-BY-3.0-IGO CC-BY-3.0-NL CC-BY-3.0-US CC-BY-NC-1.0 CC-BY-NC-2.0 CC-BY-NC-2.5 CC-BY-NC-3.0 CC-BY-NC-3.0-IGO CC-BY-NC-ND-1.0 CC-BY-NC-ND-2.0 CC-BY-NC-ND-2.5 CC-BY-NC-ND-3.0 CC-BY-NC-ND-3.0-IGO CC-BY-NC-SA-1.0 CC-BY-NC-SA-2.0 CC-BY-NC-SA-2.5 CC-BY-NC-SA-3.0 CC-BY-NC-SA-3.0-IGO CC-BY-ND-1.0 CC-BY-ND-2.0 CC-BY-ND-2.5 CC-BY-ND-3.0 CC-BY-SA-1.0 CC-BY-SA-2.0 CC-BY-SA-2.1-JP CC-BY-SA-2.5 CC-BY-SA-3.0 CC-BY-SA-3.0-IGO CC-SA-1.0",
  reference "uri or hyperlink to, this public license"
    "CC-BY-4.0 CC-BY-NC-4.0 CC-BY-NC-ND-4.0 CC-BY-NC-SA-4.0 CC-BY-ND-4.0 CC-BY-SA-4.0",
  reference "uniform-resource-identifier"
    "CC-BY-3.0-AT CC-BY-3.0-DE CC-BY-NC-3.0-DE CC-BY-NC-ND-3.0-DE CC-BY-NC-SA-2.0-DE CC-BY-NC-SA-3.0-DE CC-BY-ND-3.0-DE CC-BY-SA-3.0-AT CC-BY-SA-3.0-DE",
  reference "une copie ou l'adresse internet" "CC-BY-NC-SA-2.0-FR",
  ⟨"refer to license in an appropriate medium", "spoken word", "CC-BY-SA-2.0-UK CC-BY-NC-SA-2.0-UK",
    [[terms], [link], [spokenReference]], []⟩,
  rule "print over 100 copies with required cover texts" "more than 100"
    "GFDL-1.1-only GFDL-1.1-or-later GFDL-1.2-only GFDL-1.2-or-later GFDL-1.3-only GFDL-1.3-or-later" [coverTexts],
  rule "redistribute font software, not a document" "under any other license"
    "OFL-1.0 OFL-1.0-RFN OFL-1.0-no-RFN OFL-1.1 OFL-1.1-RFN OFL-1.1-no-RFN" [sameTerms] [standaloneSale],
  rule "redistribute font" "must contain the above copyright" "Ubuntu-font-1.0" [copyright, terms],
  rule "redistribute licensed program" "must attach a copy" "IPA" [terms],
  rule "copy unchanged data files" "notice appear in associated documentation" "Unicode-DFS-2015" [notices, documentation],
  ⟨"copy data files: include notices with files or in docs", "or (b) this copyright and permission notice",
    "Unicode-DFS-2016 Unicode-3.0", [[notices], [documentation]], []⟩,
  rule "copy the terms document itself" "document must be verbatim" "Unicode-TOU" [] [modification],
  rule "publish received data with attribution" "must preserve all credit" "CDLA-Permissive-1.0 CDLA-Sharing-1.0" [attribution],
  rule "share data, not results" "text of this agreement with the shared data" "CDLA-Permissive-2.0" [terms],
  rule "publicly use a produced work" "notice associated with the produced work" "ODbL-1.0 ODC-By-1.0" [attribution],
  rule "reuse public sector information" "acknowledge the source" "OGL-UK-1.0 OGL-UK-2.0 OGL-UK-3.0" [attribution],
  rule "copy documentation" "shall keep intact" "CERN-OHL-1.1 CERN-OHL-1.2" [notices],
  rule "convey verbatim covered source" "retain all notices" "CERN-OHL-P-2.0 CERN-OHL-S-2.0 CERN-OHL-W-2.0" [notices],
  rule "redistribute model materials" "you shall retain in your distribution" "OpenMDW-1.0" [terms, copyright],
  rule "redistribute manual" "retain the above copyright notice" "ALGLIB-Documentation" [copyright, notices, disclaimer]
]

def other : List Rule := [
  rule "redistribute source" "must retain the accompanying copyright" "ZPL-2.1" [copyright, notices, disclaimer],
  rule "redistribute with exhibit and supplement" "must include a copy of this license" "APL-1.0" [terms],
  rule "source copies, not machine-only output" "must be included in all copies" "BSL-1.0" [copyright, terms],
  rule "before changeover without additional use grant" "non-production use" "BUSL-1.1" [] [productionUse],
  rule "reuse the file" "retain this notice" "Beerware" [notices],
  reference "text of this license or a link" "BlueOak-1.0.0",
  reference "copy of these terms or the url" "PolyForm-Noncommercial-1.0.0 PolyForm-Small-Business-1.0.0",
  rule "object code with related documentation" "prominent notice must be included" "CATOSL-1.1" [notices, documentation],
  rule "redistribute software" "must reproduce this condor public license" "Condor-1.1" [terms],
  rule "copy original work" "full text of the educational community license" "ECL-1.0" [terms],
  rule "redistribute software" "must reproduce the above copyright" "EUDatagrid" [copyright, terms],
  rule "third parties access substantial functionality" "as a hosted or managed service" "Elastic-2.0" [] [hostedService],
  rule "copy file" "this notice are preserved" "FSFAP" [copyright, notices],
  rule "redistribute changed source" "retain this license file" "FTL" [terms, changeNotice],
  rule "use work" "instrument is retained" "Fair" [terms],
  rule "redistribution with existing credits" "include all other copyright notices" "Frameworx-1.0" [copyright, attribution, disclaimer],
  rule "distribute modified source" "readme file must be included" "IJG" [notices, changeNotice],
  rule "modify and redistribute" "modifications are clearly marked" "Jam" [copyright, changeNotice],
  rule "copy software" "following two paragraphs appear" "MIT-Modern-Variant PostgreSQL" [copyright, notices],
  rule "redistribute software" "retained or reproduced" "MirOS" [notices, disclaimer, copyright],
  rule "copy programs" "historical background appear" "Multics" [copyright, notices],
  ⟨"object code: include source or supply on request", "source code to the recipient upon request", "OCLC-2.0", [[source], [sourceOffer]], []⟩,
  rule "copy software" "dieser genehmigungshinweis" "OSC-1.0" [copyright, permission],
  rule "redistribute unmodified package" "entire package" "QPL-1.0" [copyright, notices, disclaimer],
  rule "compatible licensed code used with covered code" "readily available in source code" "RPSL-1.0" [source],
  ⟨"copy software with dates and permission or reference", "either this permission notice", "SGI-B-2.0", [[copyright, permission], [copyright, link]], []⟩,
  ⟨"copy software with permission or reference", "a reference to the upl", "UPL-1.0", [[copyright, permission], [copyright, link]], []⟩,
  rule "redistribute changed work" "date of any changes" "SimPL-2.0" [date, notices],
  rule "redistribute unmodified Vim" "must include this license text" "Vim" [terms],
  rule "copy database" "same appear on all copies" "WordNet" [notices, disclaimer],
  rule "redistribute product" "must accompany any such distribution" "iMatix" [terms],
  rule "redistribute original files" "is not removed from files" "xinetd" [copyright]
]

-- For grants check that neither asking first nor attaching a notice is a prerequisite.
-- For dedications assume an effective waiver of the relevant rights. PDM is a mark.
def grants : List Rule := [
  rule "copy for any purpose" "for any purpose with or without fee" "0BSD" [],
  rule "copy software" "permission is hereby granted" "MIT-0" [],
  rule "copy or modify" "you just do what" "WTFPL WTFNMFPL" [],
  rule "copy software" "anyone is free to copy" "Unlicense" [],
  rule "copy after waiver" "waives, abandons" "CC0-1.0" [],
  rule "copy after waiver" "waives any rights and claims" "PDDL-1.0" [],
  rule "copy after dedication" "dedicates whatever copyright" "CC-PDDC" [],
  rule "copy identified public domain work" "without asking permission" "CC-PDM-1.0" []
]

def catalog := software ++ works ++ other ++ grants

theorem routeChecks : catalog.all Rule.checked = true := by decide

theorem satisfiable (r : Rule) (h : r ∈ catalog) : ∃ facts, r.accepts facts = true := by
  have checks := List.all_eq_true.mp routeChecks r h
  obtain ⟨nonempty, routes⟩ := Bool.and_eq_true_iff.mp checks
  cases e : r.routes with
  | nil => rw [e] at nonempty; contradiction
  | cons first rest =>
    rw [e] at routes
    have valid := List.all_eq_true.mp routes first (List.Mem.head _)
    exact ⟨first, (Bool.and_eq_true_iff.mp (Bool.and_eq_true_iff.mp valid).1).1⟩

theorem freeCopies : grants.all (fun r => r.accepts [] && r.accepts [notices, priorConsent]) = true := by decide
#print axioms routeChecks
#print axioms satisfiable
#print axioms freeCopies

-- Independently chosen cases check the ID-to-model assignment, not just the evaluator.
def examples : List (String × List Fact × Bool) := [
  ("MPL-2.0", [source, sourceDirections], true),
  ("MPL-2.0", [source], false),
  ("MPL-2.0", [sourceDirections], false),
  ("GPL-3.0-only", [changeNotice, date, sameTerms], true),
  ("GPL-3.0-only", [changeNotice, date], false),
  ("GPL-3.0-or-later", [changeNotice, sameTerms], false),
  ("AGPL-3.0-only", [sourceOffer, sourceFee], false),
  ("Unicode-DFS-2015", [documentation], false),
  ("Unicode-DFS-2015", [documentation, notices], true),
  ("Unicode-DFS-2016", [documentation], true),
  ("Unicode-3.0", [notices], true),
  ("Unicode-3.0", [], false),
  ("Zlib", [changeNotice, notices], true),
  ("Zlib", [changeNotice, notices, originClaim], false),
  ("Zlib", [notices], false),
  ("MIT", [], false),
  ("MIT-0", [], true)]

def verify : IO Unit := do
  let mut seen := #[]
  for r in catalog do
    for id in r.ids.splitOn " " do
      if id.isEmpty || seen.contains id then throw <| IO.userError s!"Invalid or duplicate ID: {id}"
      let text ← IO.FS.readFile s!"licenses/{id}/LICENSE"
      let words := (text.toLower.splitToList Char.isWhitespace).filter (!·.isEmpty)
      unless !r.anchor.isEmpty && (String.intercalate " " words).contains r.anchor do
        throw <| IO.userError s!"{id}: missing clause: {r.anchor}"
      seen := seen.push id
  for entry in ← System.FilePath.readDir "licenses" do
    if (← entry.path.isDir) && !seen.contains entry.fileName then
      throw <| IO.userError s!"Unmodeled license: {entry.fileName}"
  for (id, facts, expected) in examples do
    let some r := catalog.find? (fun r => (r.ids.splitOn " ").contains id)
      | throw <| IO.userError s!"Missing example rule: {id}"
    unless r.accepts facts == expected do
      throw <| IO.userError s!"{id}: unexpected result for {r.scenario}"
  IO.println s!"{seen.size} text anchors matched; {catalog.length} clause models; {examples.length} independent cases passed"

#eval verify
end Catalog