#!/bin/sh
# Składa pakiet `dirt`: pobiera wren-package z PRZYPIĘTEGO tagu i dodaje launcher.
#
#   sh scripts/build-dirt.sh [KATALOG]            tryb hpm: <KATALOG>/bin/dirt + <KATALOG>/lib/dirt/...
#   sh scripts/build-dirt.sh --prefix /usr/local  instalacja systemowa (sudo, gdy trzeba)
#
# Zmienne: WREN_PACKAGE_TAG (domyślnie v0.2.0), WREN_PACKAGE_URL (np. lokalny klon do testów).
set -eu

TAG="${WREN_PACKAGE_TAG:-v0.2.0}"
URL="${WREN_PACKAGE_URL:-https://github.com/joshgoebel/wren-package.git}"
here=$(cd "$(dirname "$0")/.." && pwd)

mode=stage
dest=_install
if [ "${1:-}" = "--prefix" ]; then
  mode=prefix
  dest="${2:-/usr/local}"
elif [ -n "${1:-}" ]; then
  dest="$1"
fi

command -v git >/dev/null 2>&1 || { echo "build-dirt: brak 'git' w PATH" >&2; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git clone -q --depth 1 --branch "$TAG" "$URL" "$tmp/wren-package"
sha=$(git -C "$tmp/wren-package" rev-parse --short HEAD)
[ -f "$tmp/wren-package/wren-package.wren" ] || { echo "build-dirt: brak wren-package.wren w $TAG" >&2; exit 1; }

# drzewo do zainstalowania: lib/dirt/wren-package/{wren-package.wren,LICENSE,...} + bin/dirt
out="$tmp/out"
mkdir -p "$out/bin" "$out/lib/dirt/wren-package"
for f in wren-package.wren LICENSE README.md CHANGELOG.md; do
  [ -f "$tmp/wren-package/$f" ] && cp "$tmp/wren-package/$f" "$out/lib/dirt/wren-package/$f"
done
printf '%s\n' "${TAG#v}" > "$out/lib/dirt/wren-package/VERSION"
cat "$here/VERSION" > "$out/lib/dirt/VERSION"
install -m 755 "$here/launcher/dirt" "$out/bin/dirt"

if [ "$mode" = stage ]; then
  mkdir -p "$dest"
  cp -R "$out/." "$dest/"
  echo "build-dirt: wren-package $TAG ($sha) -> $dest"
else
  probe="$dest/bin"
  while [ ! -e "$probe" ] && [ "$probe" != "/" ]; do probe=$(dirname "$probe"); done
  if [ -w "$probe" ]; then SUDO=""; else SUDO="sudo"; fi
  $SUDO mkdir -p "$dest/bin" "$dest/lib"
  $SUDO rm -rf "$dest/lib/dirt"
  $SUDO cp -R "$out/lib/dirt" "$dest/lib/dirt"
  $SUDO install -m 755 "$out/bin/dirt" "$dest/bin/dirt"
  echo "Zainstalowano: $dest/bin/dirt (wren-package $TAG)"
fi
