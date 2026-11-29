#!/usr/bin/env bash
# Documentation guards: org name, license, contributing, security, outputs, example command.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
pass=0
fail=0
ok() { echo "ok $1"; pass=$((pass + 1)); }
bad() { echo "FAIL $1" >&2; fail=$((fail + 1)); }
check() { if "${@:2}"; then ok "$1"; else bad "$1"; fi; }

cd "$ROOT"

no_old_org() { ! grep -q 'gitdhillonai/conereplay-action' README.md examples/workflow.yml; }
check "README and example workflow use persooninc" no_old_org

runbooks_current() {
  ! grep -q 'gitdhillonai/conereplay-action@v1' docs/issues/4-marketplace-publish.md docs/issues/5-pilot-customer-run.md \
    && grep -q 'persooninc/conereplay-action@v1' docs/issues/4-marketplace-publish.md docs/issues/5-pilot-customer-run.md
}
check "runbooks name persooninc as the install path" runbooks_current

org_note() { grep -q 'historical evidence' FEATURE-COMPLETE.md && grep -q 'persooninc/conereplay-action' FEATURE-COMPLETE.md; }
check "FEATURE-COMPLETE labels old URLs historical" org_note

license_stated() { [ -f LICENSE ] || grep -q 'License: not yet chosen by the owner' README.md; }
check "license file or explicit notice" license_stated

contrib() { grep -q 'tests/run_all.sh' CONTRIBUTING.md; }
check "CONTRIBUTING mentions tests/run_all.sh" contrib

security() { [ -f SECURITY.md ] && grep -q '@' SECURITY.md && ! grep -qi 'TODO\|TBD\|placeholder' SECURITY.md; }
check "SECURITY.md has a contact and no placeholder" security

outputs() {
  local name
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    grep -q "\`$name\`" README.md || { echo "README missing output $name" >&2; return 1; }
  done < <(awk '/^outputs:/{f=1;next} f&&/^[a-z]/{f=0} f&&/^  [a-z-]+:/{gsub(/[: ]/,"");print}' action.yml)
}
check "README names every action output" outputs

example_doc() { grep -q 'conereplay corpus --traces example/traces --modify example/modify.json' example/README.md && grep -q 'fail-on: never' example/README.md; }
check "example README documents the replay command" example_doc

# The documented example command still works, when the real package is installed.
if command -v conereplay >/dev/null 2>&1; then
  tmp="$(mktemp -d)"
  if conereplay corpus --traces example/traces --modify example/modify.json --report "$tmp/report.md" --format markdown >/dev/null 2>&1 && [ -s "$tmp/report.md" ]; then
    ok "documented example command exits 0"
  else
    bad "documented example command"
  fi
  rm -rf "$tmp"
else
  echo "skip documented example command (conereplay not installed)"
fi

echo "docs: ${pass} passed, ${fail} failed"
[ "$fail" -eq 0 ]
