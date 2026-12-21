#!/bin/sh
# Buduje COSMIC (superprojekt cosmic-epoch) i instaluje do katalogu stagingowego
# w układzie, którego oczekuje info.hk:  <stage>/bin/..., <stage>/share/...
#
#   sh scripts/build-cosmic.sh [KATALOG_STAGINGOWY]      (domyślnie ./_install)
#
# Zmienne: COSMIC_TAG (domyślnie epoch-1.0.15), COSMIC_SRC (katalog klonu, _src).
set -eu

TAG="${COSMIC_TAG:-epoch-1.0.15}"
SRC="${COSMIC_SRC:-_src}"
STAGE="${1:-_install}"

# ścieżki bezwzględne (just wywołuje podprojekty z innych katalogów)
mkdir -p "$STAGE"
STAGE=$(cd "$STAGE" && pwd)

for tool in git just cargo; do
  command -v "$tool" >/dev/null 2>&1 || { echo "build-cosmic: brak '$tool' w PATH" >&2; exit 1; }
done

# cargo przez git CLI: respektuje proxy i credential helpery, a submoduły
# Cargo.toml z git-depsami potrafią inaczej zawisnąć.
export CARGO_NET_GIT_FETCH_WITH_CLI=true

if [ ! -d "$SRC/.git" ]; then
  rm -rf "$SRC"
  git clone --recurse-submodules --shallow-submodules --depth 1 --branch "$TAG" \
    https://github.com/pop-os/cosmic-epoch.git "$SRC"
fi

cd "$SRC"
# Recepta upstreamu: `install rootdir="" prefix="/usr/local": build` - argumenty
# POZYCYJNE (nie `just rootdir=... install`, bo rootdir to parametr recepty, a nie
# zmienna justfile). `install` zależy od `build`, więc osobne `just build` zbędne.
just install "$STAGE" /usr
cd - >/dev/null

# prefix=/usr daje <stage>/usr/{bin,share,lib}; hpm oczekuje bin/ i share/ w korzeniu.
if [ -d "$STAGE/usr" ]; then
  cp -a "$STAGE/usr/." "$STAGE/"
  rm -rf "$STAGE/usr"
fi

[ -x "$STAGE/bin/cosmic-session" ] || { echo "build-cosmic: brak $STAGE/bin/cosmic-session po instalacji" >&2; exit 1; }
echo "build-cosmic: gotowe -> $STAGE ($TAG)"
