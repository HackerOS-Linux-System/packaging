#!/bin/sh
# Uruchamia hook pakietu z atrapą `hpm` (patrz hpm/hpm.wren):
#
#   tests/hook-harness/run-hook.sh <katalog-pakietu> <post-install|pre-remove|...> [store]
#
# Zmienne: HOOK_PKG_VERSION, HOOK_PKG_NAME, HOOK_OLD_VERSION, WREN (interpreter),
# WREN_STD (katalog klonu wren-std; atrapa `hpm` korzysta z std/sys, std/fs, std/path;
# domyślnie szukany jako sąsiedni katalog ../wren-std obok repozytorium packaging).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
pkg=$(cd "$1" && pwd)
hook=$2
store="${3:-$(mktemp -d /tmp/hook-store.XXXXXX)}"
std="${WREN_STD:-$here/../../../wren-std}"
[ -f "$std/sys.wren" ] || [ -f "$std/install.wren" ] || { echo "brak wren-std w $std (ustaw WREN_STD=/ścieżka/do/wren-std)" >&2; exit 1; }
[ -f "$pkg/hooks/$hook.wren" ] || { echo "brak hooka $pkg/hooks/$hook.wren" >&2; exit 1; }

mkdir -p "$store"
export HOOK_STORE="$store" HOOK_TYPE="$hook"
export HOOK_PKG_NAME="${HOOK_PKG_NAME:-$(basename "$pkg")}"

# Tymczasowy katalog: hooks/*.wren + wren_modules/{hpm,std} (wren-console szuka
# wren_modules obok skryptu, więc `import "hpm"` trafia w atrapę).
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/wren_modules/hpm"
cp "$pkg"/hooks/*.wren "$tmp"/
cp "$here/hpm/hpm.wren" "$tmp/wren_modules/hpm/hpm.wren"
if [ -f "$std/src/sys.wren" ] && [ -f "$std/install.wren" ]; then
  # wren-std z modułami w src/: układ płaski robi jego własny install.wren
  "${WREN:-wren}" "$std/install.wren" --target "$tmp/wren_modules/std" -q
else
  ln -s "$(cd "$std" && pwd)" "$tmp/wren_modules/std"
fi
echo "# store: $store"
"${WREN:-wren}" "$tmp/$hook.wren"
