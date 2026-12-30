#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
work=$(mktemp -d "${TMPDIR:-/tmp}/q88-test.XXXXXXXX")
echo "Private build: $work"
cd "$work"
iverilog -g2012 -s tb_divider -o sim "$root/rtl/divide_q8_8_seq_rtl.v" "$root/tb/tb_divider.sv"
vvp ./sim "$@" | tee run.log
grep -qx 'TB_RESULT: PASS' run.log
