#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p refs/system-debs refs/system
(cd refs/system-debs && apt-get download libnlopt-dev libnlopt0 libuv1-dev libuv1t64)
for archive in refs/system-debs/*.deb; do dpkg-deb -x "$archive" refs/system; done
sed -i 's|libdir=${exec_prefix}/lib$|libdir=${exec_prefix}/lib/x86_64-linux-gnu|' \
  refs/system/usr/lib/x86_64-linux-gnu/pkgconfig/nlopt.pc
