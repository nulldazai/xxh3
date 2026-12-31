#!/usr/bin/env bash
set -euo pipefail

SIM_VVP=$(mktemp)
trap 'rm -f "$SIM_VVP"' EXIT

iverilog -g2012 -o $SIM_VVP \
    src/*.v test/$1.v \
    1>&2

vvp $SIM_VVP "${@:2}"
