# Anthropocentric

Licenses for an anthropocentric community.  

Compare [license texts](./licenses/) with the [No Claude drafts](./non-anthrophic/README.md) and use [Lean 4 rules](./rules/) to check selected obligations for conflicts.  
The drafts are independent source-available licenses, not official versions of the originals.  

## Run the checks

From the repository root, run the following commands with Bash 4+, `sha256sum` and Lean 4 (tested with 4.37.1).  
If `lean` is not on your `PATH`, set `LEAN` to the executable path.  

```bash
./verify.sh                                      # Summarize all checks
./verify.sh --full MIT Zlib                      # Check each paragraph model separately
./verify.sh --compat GPL-3.0-only MIT Apache-2.0 # Check both inputs against the first license
./verify.sh --common MIT Apache-2.0              # Find candidate distribution licenses
```

`--compat` and `--common` use the [OSADL draft matrix](./data/OSADL.md) for a single combined work.  
`UNKNOWN` means the model or compatibility data is insufficient, not that a license failed.  
Lean checks the formal rules, not whether they capture every legal interpretation.  

## No Claude compatibility matrix

"**US**" created [MIT-NC](./non-anthrophic/MIT-NC/LICENSE) by editing the [MIT license](./licenses/MIT/LICENSE).  
[MITNC](https://github.com/the-shop/mitnc) is a separate project and is not included here.  
Read **from the input row to the target column** using the same numbers on both axes.  
The blank diagonal omits same-license comparisons.
For example, **1 → 9** (`MIT-NC` → `GPL-3.0-NC-only`) is **○**; **9 → 1** is **✕**.  
Keep the MIT-NC license and notices with the combined work.  

**○** Compatible · **△** Conditional · **✕** Conflict · **—** Unknown  

| Input ↓ / Target → | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
| --- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 1. `MIT-NC` |   | ○ | ○ | — | — | ○ | ○ | — | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| 2. `Apache-2.0-NC` | ○ |   | ○ | — | — | ○ | ○ | — | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| 3. `BSD-3-Clause-NC` | ○ | ○ |   | — | — | ○ | ○ | — | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| 4. `BSD-3-Clause-NC-Clear` | — | — | — |   | — | — | — | — | — | — | — | — | — | — | — | — |
| 5. `BSD-3-Clause-NC-LBNL` | — | — | — | — |   | — | — | — | — | — | — | — | — | — | — | — |
| 6. `BSD-3-Clause-NC-Open-MPI` | ○ | ○ | ○ | — | — |   | ○ | — | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| 7. `WTFPL-NC` | ○ | ○ | ○ | — | — | ○ |   | — | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| 8. `WTFNMFPL-NC` | — | — | — | — | — | — | — |   | — | — | — | — | — | — | — | — |
| 9. `GPL-3.0-NC-only` | ✕ | ✕ | ✕ | — | — | ✕ | ✕ | — |   | ✕ | △ | △ | ✕ | ✕ | ✕ | ✕ |
| 10. `GPL-3.0-NC-or-later` | ✕ | ✕ | ✕ | — | — | ✕ | ✕ | — | ○ |   | △ | △ | ✕ | ✕ | ✕ | ✕ |
| 11. `AGPL-3.0-NC-only` | ✕ | ✕ | ✕ | — | — | ✕ | ✕ | — | △ | △ |   | ✕ | △ | △ | ✕ | ✕ |
| 12. `AGPL-3.0-NC-or-later` | ✕ | ✕ | ✕ | — | — | ✕ | ✕ | — | △ | △ | ○ |   | △ | △ | ✕ | ✕ |
| 13. `LGPL-3.0-NC-only` | ✕ | ✕ | ✕ | — | — | ✕ | ✕ | — | ○ | ✕ | △ | △ |   | ✕ | ✕ | ✕ |
| 14. `LGPL-3.0-NC-or-later` | ✕ | ✕ | ✕ | — | — | ✕ | ✕ | — | ○ | ○ | △ | △ | ○ |   | ✕ | ✕ |
| 15. `MPL-2.0-NC` | ✕ | ✕ | ✕ | — | — | ✕ | ✕ | — | ○ | ○ | ○ | ○ | ○ | ○ |   | ○ |
| 16. `MPL-2.0-NC-no-copyleft-exception` | ✕ | ✕ | ✕ | — | — | ✕ | ✕ | — | ✕ | ✕ | ✕ | ✕ | ✕ | ✕ | ✕ |   |

These are project estimates, not OSADL ratings of the NC drafts.  
For distinct drafts with the same NC section, the checker uses the exact base IDs, including version and exception suffixes.  
It assumes all applicable obligations are met, including [MPL-NC §3.3](./non-anthrophic/MPL-2.0-NC/LICENSE) and the absence of an Exhibit B restriction when using a secondary license.  
Mixed NC/upstream pairs do not inherit these results.  

## Project license

Anthropocentric’s original code and documentation are licensed under [WTFNMFPL-NC](./LICENSE) (`LicenseRef-WTFNMFPL-NC`).
The collected license texts and [OSADL data](./data/OSADL.md) retain their own terms.  
