#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p refs/R-library refs/tmp
export R_LIBS_USER="$PWD/refs/R-library"
export TMPDIR="$PWD/refs/tmp"
system_root="$PWD/refs/system"
export PKG_CONFIG_PATH="$system_root/usr/lib/x86_64-linux-gnu/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
export PKG_CONFIG_SYSROOT_DIR="$system_root"
export LD_LIBRARY_PATH="$system_root/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export OPENBLAS_NUM_THREADS=1
export OMP_NUM_THREADS=1
script="$1"
shift
Rscript --vanilla "01_code/${script}.R" "$@" 2>&1 | tee -a "08_logs/${script}.log"
