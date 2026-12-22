# No Claude drafts

These independent source-available drafts are for works you have authority
to license. NC means **No Claude**, not noncommercial. These are not the
original licenses, OSI open source, or approved by the upstream authors.
They do not withdraw existing grants or add restrictions to third-party code.
Review enforceability, contributor rights and dependency terms before use.

Each `LICENSE` stands alone. Use its `LicenseRef-…` and include the full
document; the directory is a lookup key, not a standard SPDX identifier.
Supply the work's copyright notice and complete any holder placeholders.

## What changed from the base licenses

All 16 drafts add the same [NC section](./WTFPL-NC/LICENSE#L4-L42) to the [base licenses](../licenses/).  
The drafts prohibit processing covered material through Claude, even for private work.  

| Clause | Practical effect |
| --- | --- |
| NC.1 | Anthropic, its control group and covered ventures receive no grant. Contractors and other intermediaries are excluded for the specified activities. |
| NC.2 | NC follows covered fragments and derived artifacts such as weights and embeddings. It does not expand source-disclosure duties or cover independent code merely because it uses an interface. |
| NC.3 | The processing ban includes indirect routing, local use and zero retention. Disabling training does not create an exception. |
| NC.4 | Knowingly arranging evaluations for an excluded party can breach NC even if only metrics reach it. Public posting alone is not targeted delivery. |
| NC.5 | Keep NC and the required notices, pass NC on to derivatives and artifacts, and include the full license when redistributing. |
| NC.6 | Only the violator loses rights. Eligible parties can cure an unintentional breach before written notice or within 30 days of receipt. Otherwise, reinstatement requires written consent. |

The shorter revision replaces lists of tools, intermediaries and processing methods with broader categories.  
For example, NC.3 now covers an IDE that routes a request to Claude through the words “even indirectly” rather than naming IDEs and API routers.  
The family-specific text is unchanged from the previous draft.  

## Differences by family

| Directory | Base under `licenses/` and changes |
| --- | --- |
| `MIT-NC` | "**US**" added the shared NC section to the MIT grant and kept the original notice condition and disclaimer. |
| `GPL-3.0-NC-*` | GPL v3 terms, renamed Reciprocal NC. NC is intrinsic, not removable under §7. |
| `AGPL-3.0-NC-*` | AGPL v3 style; modified network services must offer source to eligible users. |
| `LGPL-3.0-NC-*` | LGPL v3 file's embedded core with newly written library permissions L1–L5. |
| `Apache-2.0-NC` | Differs from Apache License 2.0. The new title is Contribution and Patent NC 2.0; use `LicenseRef-Contribution-Patent-2.0-NC`. |
| `BSD-3-Clause-NC*` | Three-clause, Clear, LBNL and Open MPI variants. The LBNL template does not claim the Regents own your work. The base text credits the Regents of the University of California through Lawrence Berkeley National Laboratory, 2003. |
| `MPL-2.0-NC*` | File-level editions. Only the regular edition permits the specified NC secondary licenses, subject to §3.3 and Exhibit B. |
| `WTFPL-NC`, `WTFNMFPL-NC` | Renamed informal grants, both subject to NC; the latter retains the liability condition. |

The reciprocal drafts omit the upstream preambles and application instructions.
`only` fixes the edition; `or-later` requires written designation by the
original licensing rights holders and an unchanged, effective NC section.
It never selects a later upstream license. These grants are not add-ons for
existing GPL works. The source files under `licenses/` remain unmodified.

`./verify.sh` checks the shared text and selected model properties. It does
not establish full legal consistency or compatibility with other licenses.