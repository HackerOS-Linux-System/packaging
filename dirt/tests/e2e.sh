#!/bin/bash
# Test end-to-end pakietu dirt: składa go build-dirt.sh i uruchamia prawdziwy wren-package.
#   tests/e2e.sh
# Wymaga: wren, git. Domyślnie pobiera wren-package z GitHuba; dla testu offline:
#   WREN_PACKAGE_URL=/ścieżka/do/lokalnego/klonu tests/e2e.sh
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
export DIRT_WREN="${DIRT_WREN:-$(command -v wren)}"
G="git -c user.email=t@t -c user.name=t"
fail=0
ok()  { echo "  ok   $1"; }
bad() { echo "  FAIL $1"; fail=$((fail+1)); }
check() { local d="$1"; shift; if "$@" >"$tmp/out" 2>&1; then ok "$d"; else bad "$d"; sed 's/^/       /' "$tmp/out"; fi; }
expect_fail() { local d="$1"; shift; if "$@" >"$tmp/out" 2>&1; then bad "$d (powinno się nie udać)"; else ok "$d"; fi; }

check "build-dirt.sh --prefix (składanie pakietu)" sh "$here/scripts/build-dirt.sh" --prefix "$tmp/prefix"
DIRT="$tmp/prefix/bin/dirt"
[ -f "$tmp/prefix/lib/dirt/wren-package/wren-package.wren" ] && ok "wren-package.wren zainstalowany" || bad "brak wren-package.wren"
check "stage-mode (jak w hpm)" sh "$here/scripts/build-dirt.sh" "$tmp/stage"
[ -x "$tmp/stage/bin/dirt" ] && ok "stage: bin/dirt wykonywalny" || bad "stage: bin/dirt"

# lokalne repo zależności z tagami
mkdir -p "$tmp/repos/std"
( cd "$tmp/repos/std" && git init -q && echo 'class Std { static v { "1.0" } }' > std.wren && echo 'class Util { static hi { "util" } }' > util.wren
  $G add -A && $G commit -qm one && git tag v1.0.0
  echo 'class Std { static v { "2.0" } }' > std.wren && $G commit -qam two && git tag v2.0.0 )

mkdir "$tmp/proj" && cd "$tmp/proj" || exit 1
out=$("$DIRT" version 2>&1); echo "$out" | grep -q "^dirt 1.0.0" && ok "version: $out" || bad "version: $out"
expect_fail "install bez package.wren" "$DIRT" install
check "init" "$DIRT" init demo
grep -qx 'wren_modules/' .gitignore && ok ".gitignore ma wren_modules/" || bad ".gitignore"
# podmień zależność na lokalne repo przypięte do tagu v1.0.0
python3 - "$tmp/repos/std" <<'PY'
import re,sys
s=open('package.wren').read()
s=re.sub(r'Dependency\.new\("std", "HEAD", "[^"]*"\)', 'Dependency.new("std", "v1.0.0", "%s")' % sys.argv[1], s)
open('package.wren','w').write(s)
PY
check "list" "$DIRT" list
check "install (tag v1.0.0)" "$DIRT" install
[ -L wren_modules/wren-package ] && ok "wren-package podpięty symlinkiem" || bad "symlink wren-package"
echo 'import "std" for Std
import "std/util" for Util
System.print(Std.v + " " + Util.hi)' > t.wren
[ "$("$DIRT_WREN" t.wren 2>&1)" = "1.0 util" ] && ok "import std i std/util z wren_modules (wersja 1.0)" || bad "import z wren_modules"
out=$("$DIRT" install 2>&1); echo "$out" | grep -q "already installed" && ok "ponowny install pomija zainstalowane" || bad "ponowny install"
sed -i 's/"v1.0.0"/"v2.0.0"/' package.wren; rm -rf wren_modules/std
check "install po zmianie tagu (v2.0.0)" "$DIRT" install
[ "$("$DIRT_WREN" t.wren 2>&1)" = "2.0 util" ] && ok "wersja 2.0 po reinstalacji" || bad "wersja 2.0"
sed -i 's/"v2.0.0"/"v9.9.9"/' package.wren; rm -rf wren_modules/std
expect_fail "zły tag kończy się błędem" "$DIRT" install

# konwencja install.wren: pakiet z src/ + install.wren, który układa moduły płasko
mkdir -p "$tmp/repos/layered/src" "$tmp/proj2" && ( cd "$tmp/repos/layered" && git init -q
  echo 'class Layered { static hi { "layered-ok" } }' > src/layered.wren
  cat > install.wren <<'WREN'
import "io" for File
import "os" for Process
var here = Process.allArguments[1][0...(Process.allArguments[1].count - "install.wren".count)]
File.create(here + "layered.wren") {|f| f.writeBytes(File.read(here + "src/layered.wren")) }
WREN
  $G add -A && $G commit -qm layered && git tag v1.0.0 )
cd "$tmp/proj2" || exit 1
cat > package.wren <<PKG
import "wren-package" for WrenPackage, Dependency
class Package is WrenPackage {
  construct new() {}
  name { "proj2" }
  dependencies { [Dependency.new("layered", "v1.0.0", "$tmp/repos/layered")] }
}
Package.new().default()
PKG
echo 'import "layered/layered" for Layered
System.print(Layered.hi)' > t.wren
check "install uruchamia install.wren zależności" "$DIRT" install
grep -q "\[hook\]" "$tmp/out" && ok "launcher zgłosił uruchomienie hooka" || bad "brak komunikatu o hooku"
[ "$("$DIRT_WREN" t.wren 2>&1)" = "layered-ok" ] && ok "import po hooku działa (układ src/ -> płasko)" || bad "import po hooku"
expect_fail "nieznane polecenie" "$DIRT" frobnicate

echo; [ "$fail" -eq 0 ] && echo "dirt e2e: OK" || { echo "dirt e2e: $fail błędów"; exit 1; }
