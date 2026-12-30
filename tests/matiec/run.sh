#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
matiec="${1:?Pass the matiec installation directory}"
matiec="$(cd "$matiec" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Append the contents of a POU (Program Organisation Unit) file to the test suite,
# stripping out CODESYS static-analysis attributes and adding a specified suffix.
append_pou() {
    # Strip CODESYS static-analysis attributes, not executable code.
    sed "/^[[:blank:]]*{attribute 'analysis' := '[^']*'}[[:space:]]*$/d" \
        "$root/st/cannyiec/$1"
    printf '\n%s\n' "$2"
}

# Generate the combined test suite file by appending all relevant POUs and test files.
# The resulting file is written to "$work/tests.st".
{
    for block in dif-DIF firstcycle-FirstCycle lowpass_s32-LowPass_s32; do
        append_pou "function_blocks/$block.st" END_FUNCTION_BLOCK
    done
    append_pou functions/isignbit-ISIGNBIT.st END_FUNCTION
    for test_file in "$root"/tests/matiec/test_*.st; do
        cat "$test_file"
        printf '\n'
    done
    cat "$root/tests/matiec/suite.st"
} > "$work/tests.st"

# Compile and run the generated test suite.
# "$matiec/bin/iec2c" compiles the test suite to C code,
# and "cc" compiles the resulting C code into an executable.
"$matiec/bin/iec2c" -T "$work" "$work/tests.st"
cc -std=c99 -I"$work" -I"$matiec/share/matiec/lib/C" \
    "$root/tests/matiec/runner.c" -o "$work/tests" -lm
"$work/tests"
