#!/usr/bin/env bash
set -eu

lean=${LEAN:-lean}
if [[ -z ${LEAN:-} && -n ${TMPDIR:-} ]] && ! command -v lean >/dev/null; then
    lean="$TMPDIR/lean-portable/lean-4.37.1-linux/bin/lean"
fi
if ! lean=$(command -v "$lean"); then
    echo 'Lean 4 not found. Set LEAN to the Lean executable.' >&2
    exit 127
fi
[[ $lean = /* ]] || lean="$PWD/$lean"

cd -- "$(dirname -- "$0")"
shopt -s globstar nullglob
rules=(rules/**/*.lean)
for required in rules/Catalog.lean rules/LicenseChecks.lean rules/Compatibility.lean rules/Consistency.lean rules/NC.lean; do
    if [[ ! -s $required ]]; then
        printf 'Missing required rule: %s\n' "$required" >&2
        exit 1
    fi
done

case ${1:-} in
    --compat|--common) (( $# >= 3 )) || { echo 'Expected at least two license IDs.' >&2; exit 1; } ;;
    --full) ;;
    '') ;;
    *) echo 'Usage: ./verify.sh [--full [ID...] | --compat TARGET INPUT... | --common INPUT INPUT...]' >&2; exit 1 ;;
esac

for rule in "${rules[@]}"; do
    [[ $rule == rules/Compatibility.lean || $rule == rules/Consistency.lean ]] && continue
    printf 'Checking %s\n' "$rule"
    "$lean" -DwarningAsError=true "$rule"
done

if [[ ${1:-} != --full ]]; then
    sha256sum --quiet -c <<< '3ab41f2823bc6a13280f28bbee13625898787b144658035c8468d25dc4021df2  data/osadl.csv'
    "$lean" -DwarningAsError=true --run rules/Compatibility.lean "$@"
fi
if [[ $# == 0 || $1 == --full ]]; then
    "$lean" -DwarningAsError=true --run rules/Consistency.lean "$@"
fi