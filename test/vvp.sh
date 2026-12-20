#!/usr/bin/env bash
set -euo pipefail

SIM_VVP=$(mktemp)
trap 'rm -f "$SIM_VVP"' EXIT

iverilog -o $SIM_VVP \
    src/*.v test/$1.v \
    &> /dev/null

vvp $SIM_VVP
