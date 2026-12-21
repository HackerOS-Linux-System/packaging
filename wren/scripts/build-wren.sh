#!/bin/sh
# Buduje wren-console (https://github.com/joshgoebel/wren-console) z PRZYPIĘTEGO
# commita i instaluje jako `wren` (+ `wrenc`). Następca tools/wren/install-wren.sh
# z repozytorium HackerOS - ten sam commit, ta sama procedura, bez żadnych łatek.
#
# wren-console zamiast oficjalnego wren-cli, bo ma Process.exec/exit/chdir oraz
# rozwiązuje moduły z katalogu wren_modules/ (na tym stoi Dirt i bibliotek std).
#
# Użycie:
#   sh scripts/build-wren.sh [KATALOG]        # tryb hpm: <KATALOG>/bin/{wren,wrenc}  (domyślnie ./_install)
#   sh scripts/build-wren.sh --prefix /usr/local   # instalacja systemowa (sudo, gdy trzeba)
#
# Wymaga: git, make, gcc (+ dostęp do github.com).
set -eu

CONSOLE_COMMIT="${WREN_CONSOLE_COMMIT:-86264afa}"   # wren-console v0.3.1 + 6 commitów (2024-07-08)
ESSENTIALS_TAG="${WREN_ESSENTIALS_TAG:-v0.2.1}"     # wymagane przez ten commit (plik WREN_ESSENTIALS)
MAKE_CONFIG="${WREN_MAKE_CONFIG:-release_64bit}"

mode=stage
dest=_install
if [ "${1:-}" = "--prefix" ]; then
  mode=prefix
  dest="${2:-/usr/local}"
elif [ -n "${1:-}" ]; then
  dest="$1"
fi

for tool in git make gcc; do
  command -v "$tool" >/dev/null 2>&1 || { echo "build-wren: brak '$tool' w PATH" >&2; exit 1; }
done


# sudo tylko, gdy KTÓRYKOLWIEK katalog docelowy nie jest zapisywalny (na runnerach GitHub
# /usr/local/bin jest zapisywalny, a /usr/local/lib nie - sprawdzenie samego bin/ nie wystarcza).
need_sudo() {
  for target in "$@"; do
    probe="$target"
    while [ ! -e "$probe" ] && [ "$probe" != "/" ]; do probe=$(dirname "$probe"); done
    [ -w "$probe" ] || return 0
  done
  return 1
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git -c advice.detachedHead=false clone -q https://github.com/joshgoebel/wren-console.git "$tmp/wren-console"
cd "$tmp/wren-console"
git checkout -q "$CONSOLE_COMMIT"
git clone -q https://github.com/joshgoebel/wren-essentials.git deps/wren-essentials
git -C deps/wren-essentials checkout -q "$ESSENTIALS_TAG"

jobs=$(nproc 2>/dev/null || echo 2)
make -C projects/make -j"$jobs" config="$MAKE_CONFIG" >/dev/null

bin="$tmp/wren-console/bin/wrenc"
[ -x "$bin" ] || { echo "build-wren: kompilacja nie wyprodukowała $bin" >&2; exit 1; }
out=$("$bin" -e 'System.print("ok")') || true
[ "$out" = "ok" ] || { echo "build-wren: zbudowany interpreter nie przeszedł testu uruchomienia" >&2; exit 1; }

cd - >/dev/null
if [ "$mode" = stage ]; then
  mkdir -p "$dest/bin"
  install -m 755 "$bin" "$dest/bin/wren"
  install -m 755 "$bin" "$dest/bin/wrenc"
  echo "build-wren: zainstalowano w $dest/bin ($("$dest/bin/wren" -v))"
else
  if need_sudo "$dest/bin"; then
    command -v sudo >/dev/null 2>&1 || { echo "build-wren: brak uprawnień do $dest, a 'sudo' nie jest dostępne" >&2; exit 1; }
    SUDO="sudo"
  else
    SUDO=""
  fi
  $SUDO install -Dm755 "$bin" "$dest/bin/wren"
  $SUDO install -Dm755 "$bin" "$dest/bin/wrenc"
  echo "Zainstalowano: $dest/bin/wren ($("$dest/bin/wren" -v))"
fi
