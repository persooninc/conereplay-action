#!/usr/bin/env bash
# Installers fail clearly on an unsupported OS or architecture and download nothing.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
pass=0
fail=0
ok() { echo "ok $1"; pass=$((pass + 1)); }
bad() { echo "FAIL $1" >&2; fail=$((fail + 1)); }

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT

# Copy the scripts so ROOT has no .tools binary and the early "already installed" exit cannot fire.
mkdir -p "$workdir/repo/scripts" "$workdir/bin"
cp "$ROOT"/scripts/install_*.sh "$workdir/repo/scripts/"

cat > "$workdir/bin/curl" << EOF2
#!/bin/sh
echo "curl \$*" >> "$workdir/curl.log"
exit 1
EOF2
chmod +x "$workdir/bin/curl"

# uname stub: -s prints \$FAKE_OS, -m prints \$FAKE_ARCH.
cat > "$workdir/bin/uname" << 'EOF2'
#!/bin/sh
case "$1" in
  -s) echo "${FAKE_OS:-Linux}" ;;
  -m) echo "${FAKE_ARCH:-x86_64}" ;;
esac
EOF2
chmod +x "$workdir/bin/uname"

for tool in actionlint shellcheck gitleaks; do
  script="$workdir/repo/scripts/install_${tool}.sh"
  for case_ in "Linux:riscv64:unsupported architecture" "Plan9:x86_64:unsupported OS" "Windows_NT:arm64:unsupported OS"; do
    os="${case_%%:*}"; rest="${case_#*:}"; arch="${rest%%:*}"; msg="${rest#*:}"
    : > "$workdir/curl.log"
    set +e
    FAKE_OS="$os" FAKE_ARCH="$arch" PATH="$workdir/bin:/usr/bin:/bin" bash "$script" >"$workdir/out" 2>&1
    rc=$?
    set -e
    if [ "$rc" -ne 0 ] && grep -q "install_${tool}: $msg" "$workdir/out" && [ ! -s "$workdir/curl.log" ] && [ ! -e "$workdir/repo/.tools/$tool" ]; then
      ok "$tool rejects $os/$arch"
    else
      bad "$tool $os/$arch rc=$rc"
      cat "$workdir/out" >&2
    fi
  done
done

echo "install: ${pass} passed, ${fail} failed"
[ "$fail" -eq 0 ]
