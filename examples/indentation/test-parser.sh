#!/usr/bin/env bash

# Generate, compile, and run one of the indentation parser examples.
#
# Usage:
#   ./test-parser.sh [-d] Example1 'aab'
#   ./test-parser.sh [-d] DanglingElse < input.txt
#
# The parser name may be given with or without the .y suffix.  If no input
# argument is supplied, input is read from stdin.

set -euo pipefail

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

debug=false
if [[ ${1:-} == "-d" ]]; then
    debug=true
    shift
fi

if [[ $# -lt 1 || $# -gt 2 ]]; then
    echo "usage: $0 [-d] PARSER[.y] [INPUT]" >&2
    exit 2
fi

parser_name=$1
parser_name=${parser_name##*/}
parser_name=${parser_name%.y}
grammar="$script_dir/$parser_name.y"

if [[ ! -f "$grammar" ]]; then
    echo "error: no indentation example named '$parser_name'" >&2
    echo "available examples:" >&2
    find "$script_dir" -maxdepth 1 -type f -name '*.y' -printf '  %f\n' \
        | sed 's/\.y$//' >&2
    exit 1
fi

if [[ -n "${HAPPY:-}" ]]; then
    read -r -a happy_cmd <<< "$HAPPY"
else
    # The indentation syntax is provided by this checkout, so prefer its
    # executable over a possibly older happy installed on PATH.
    happy_cmd=(cabal exec happy --)
fi
ghc_cmd=${GHC:-ghc}
work_dir=$(mktemp -d "${TMPDIR:-/tmp}/happy-indentation.XXXXXX")
trap 'rm -rf "$work_dir"' EXIT

happy_args=(-g)
if [[ $debug == true ]]; then
    happy_args+=(-d)
fi

"${happy_cmd[@]}" "${happy_args[@]}" -i"$work_dir/$parser_name.info" \
    -o "$work_dir/Parser.hs" "$grammar"
cp "$script_dir/Runner.hs" "$work_dir/Runner.hs"
"$ghc_cmd" -v0 -O0 -i"$work_dir" -o "$work_dir/parser" "$work_dir/Runner.hs"

cat "$work_dir/$parser_name.info"

if [[ $# -eq 2 ]]; then
    printf '%s\n' "$2" | "$work_dir/parser"
else
    "$work_dir/parser"
fi
